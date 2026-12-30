import 'package:alnetto/features/profile/infrastructure/cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_batch_queue.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_category_sync_helper.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_expense_sync_helper.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_income_override_sync_helper.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_profile_reconciler.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Production [CloudSyncService] orchestrating two-way LWW sync with Google Cloud Firestore.
class FirestoreCloudSyncService implements CloudSyncService {
  /// Creates a [FirestoreCloudSyncService].
  FirestoreCloudSyncService({
    required this.dataStore,
    FirebaseFirestore? firestore,
    this.clock = const SystemClock(),
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Central persistence store for local SQLite data.
  final AlNettoDataStore dataStore;
  final FirebaseFirestore _firestore;

  /// Monotonic clock for deterministic timestamp generation.
  final Clock clock;

  @override
  Future<RemoteAccountInfo?> fetchRemoteAccountInfo({required String userId}) async {
    final userDoc = _firestore.collection('users').doc(userId);
    final results = await Future.wait([
      userDoc.get(),
      userDoc.collection('expenses').limit(1).get(),
      userDoc.collection('categories').limit(1).get(),
      userDoc.collection('income_overrides').limit(1).get(),
    ]);

    final docSnap = results[0] as DocumentSnapshot<Map<String, dynamic>>;
    final expensesSnap = results[1] as QuerySnapshot<Map<String, dynamic>>;
    final categoriesSnap = results[2] as QuerySnapshot<Map<String, dynamic>>;
    final overridesSnap = results[3] as QuerySnapshot<Map<String, dynamic>>;

    final docData = docSnap.data();
    final hasBaseIncome = docData?['base_monthly_income_minor_units'] != null;
    final hasCloudData =
        hasBaseIncome ||
        expensesSnap.docs.isNotEmpty ||
        categoriesSnap.docs.isNotEmpty ||
        overridesSnap.docs.isNotEmpty;

    if (!docSnap.exists && !hasCloudData) {
      return null;
    }

    final remoteTier = FirestoreProfileReconciler.parseTier(docData?['tier']);

    return RemoteAccountInfo(
      tier: remoteTier,
      hasCloudData: hasCloudData,
      email: docData?['email'] as String?,
    );
  }

  @override
  Future<void> deleteCloudData({required String userId}) async {
    final userDoc = _firestore.collection('users').doc(userId);
    final waitlistDoc = _firestore.collection('pro_waitlist').doc(userId);

    final snapshots = await Future.wait([
      userDoc.collection('expenses').get(),
      userDoc.collection('categories').get(),
      userDoc.collection('income_overrides').get(),
    ]);

    final queue = FirestoreBatchQueue();
    for (final snap in snapshots) {
      for (final doc in snap.docs) {
        queue.delete(doc.reference);
      }
    }
    queue
      ..delete(userDoc)
      ..delete(waitlistDoc);

    await queue.commitChunked(_firestore);
  }

  @override
  Future<DateTime> sync({required UserProfile profile}) async {
    // Guest profiles operate exclusively offline in SQLite.
    if (profile.isGuest) return clock.now();

    final now = clock.now();
    final uid = profile.id.value;
    final userDoc = _firestore.collection('users').doc(uid);
    final lastSyncedAt = profile.lastSyncedAt;

    final remoteResults = await Future.wait([
      userDoc.collection('categories').get(),
      userDoc.collection('income_overrides').get(),
      userDoc.collection('expenses').get(),
      userDoc.get(),
    ]);

    final categoriesSnap = remoteResults[0] as QuerySnapshot<Map<String, dynamic>>;
    final overridesSnap = remoteResults[1] as QuerySnapshot<Map<String, dynamic>>;
    final expensesSnap = remoteResults[2] as QuerySnapshot<Map<String, dynamic>>;
    final remoteUserDoc = remoteResults[3] as DocumentSnapshot<Map<String, dynamic>>;

    final batchQueue = FirestoreBatchQueue();

    // 1. Plan categories, income overrides, and expenses without mutating SQLite yet.
    final categoryPlan = await FirestoreCategorySyncHelper.planSync(
      dataStore: dataStore,
      userDoc: userDoc,
      remoteSnapshot: categoriesSnap,
      now: now,
      batchQueue: batchQueue,
    );

    final overridePlan = await FirestoreIncomeOverrideSyncHelper.planSync(
      dataStore: dataStore,
      userDoc: userDoc,
      remoteSnapshot: overridesSnap,
      now: now,
      batchQueue: batchQueue,
    );

    final expensePlan = await FirestoreExpenseSyncHelper.planSync(
      dataStore: dataStore,
      userDoc: userDoc,
      remoteSnapshot: expensesSnap,
      now: now,
      batchQueue: batchQueue,
    );

    // 2. Plan user profile root reconciliation (keeping tier server-authoritative).
    var authoritativeTier = SubscriptionTier.free;
    ({UserProfile profile, bool shouldSaveProfile, bool shouldUpdateBaseIncome})? profilePlan;
    var effectiveProfile = profile;

    if (remoteUserDoc.exists) {
      final remoteData = remoteUserDoc.data()!;
      authoritativeTier = FirestoreProfileReconciler.parseTier(remoteData['tier']);
      profilePlan = FirestoreProfileReconciler.reconcileInMemory(
        effectiveProfile: profile,
        remoteData: remoteData,
        remoteTier: authoritativeTier,
        lastSyncedAt: lastSyncedAt,
      );
      effectiveProfile = profilePlan.profile;
    }

    batchQueue.set(userDoc, {
      'email': effectiveProfile.email,
      'display_name': effectiveProfile.displayName,
      'photo_url': effectiveProfile.photoUrl,
      'tier': authoritativeTier.name,
      'notifications_enabled': effectiveProfile.notificationsEnabled,
      'reminder_days_before': effectiveProfile.reminderDaysBefore,
      'reminder_hour': effectiveProfile.reminderHour,
      'reminder_minute': effectiveProfile.reminderMinute,
      'base_monthly_income_minor_units': effectiveProfile.baseMonthlyIncome?.minorUnits,
      'base_monthly_income_currency_code': effectiveProfile.baseMonthlyIncome?.currency.code,
      'dashboard_display_mode': effectiveProfile.dashboardDisplayMode.name,
      'upcoming_window_days': effectiveProfile.upcomingWindowDays,
      'last_synced_at': now.toUtc().toIso8601String(),
      'updated_at': effectiveProfile.updatedAt.toUtc().toIso8601String(),
      'schema_version': 4,
    }, SetOptions(merge: true));

    // 3. Commit outbound Firestore batches in <= 400-op chunks before mutating SQLite.
    await batchQueue.commitChunked(_firestore);

    // 4. Apply all inbound SQLite mutations atomically in a single transaction.
    // Upsert categories first so new expenses have valid FKs; delete categories last
    // so removed expenses no longer trigger ON DELETE RESTRICT / CategoryInUseFailure.
    await dataStore.runInTransaction(() async {
      final activeLocalProfile = await dataStore.userProfiles.getProfile();
      if (activeLocalProfile != null &&
          (activeLocalProfile.isGuest || activeLocalProfile.id != profile.id)) {
        return;
      }
      await FirestoreCategorySyncHelper.applyInboundUpserts(dataStore, categoryPlan);
      await FirestoreIncomeOverrideSyncHelper.applyInboundPlan(dataStore, overridePlan);
      await FirestoreExpenseSyncHelper.applyInboundPlan(dataStore, expensePlan);
      await FirestoreCategorySyncHelper.applyInboundDeletes(dataStore, categoryPlan);
      if (profilePlan != null) {
        await FirestoreProfileReconciler.applyReconciledProfile(
          dataStore: dataStore,
          plan: profilePlan,
          now: now,
        );
      }
    });

    return now;
  }
}
