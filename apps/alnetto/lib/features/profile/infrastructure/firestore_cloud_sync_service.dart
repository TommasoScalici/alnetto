import 'package:alnetto/features/profile/infrastructure/cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_mappers.dart';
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

  static const int _maxBatchDeletes = 400;

  @override
  Future<void> deleteCloudData({required String userId}) async {
    final userDoc = _firestore.collection('users').doc(userId);
    final waitlistDoc = _firestore.collection('pro_waitlist').doc(userId);

    final snapshots = await Future.wait([
      userDoc.collection('expenses').get(),
      userDoc.collection('categories').get(),
      userDoc.collection('income_overrides').get(),
    ]);

    final refsToDelete = <DocumentReference<Map<String, dynamic>>>[
      for (final snap in snapshots)
        for (final doc in snap.docs) doc.reference,
      userDoc,
      waitlistDoc,
    ];

    for (var i = 0; i < refsToDelete.length; i += _maxBatchDeletes) {
      final end = (i + _maxBatchDeletes < refsToDelete.length)
          ? i + _maxBatchDeletes
          : refsToDelete.length;
      final batch = _firestore.batch();
      for (var j = i; j < end; j++) {
        batch.delete(refsToDelete[j]);
      }
      await batch.commit();
    }
  }

  @override
  Future<DateTime> sync({required UserProfile profile}) async {
    // Guest profiles operate exclusively offline in SQLite.
    if (profile.isGuest) return clock.now();

    final now = clock.now();
    final uid = profile.id.value;
    final userDoc = _firestore.collection('users').doc(uid);
    final batch = _firestore.batch();
    final lastSyncedAt = profile.lastSyncedAt;

    // 1. Sync custom categories first (foreign key prerequisites)
    await _syncCategories(userDoc: userDoc, now: now, lastSyncedAt: lastSyncedAt, batch: batch);

    // 2. Sync income overrides
    await _syncIncomeOverrides(
      userDoc: userDoc,
      now: now,
      lastSyncedAt: lastSyncedAt,
      batch: batch,
    );

    // 3. Sync expenses
    await _syncExpenses(userDoc: userDoc, now: now, lastSyncedAt: lastSyncedAt, batch: batch);

    // 4. Reconcile and update user profile root document (keeping tier server-authoritative).
    var effectiveProfile = profile;
    final remoteUserDoc = await userDoc.get();
    var authoritativeTier = SubscriptionTier.free;
    if (remoteUserDoc.exists) {
      final remoteData = remoteUserDoc.data()!;
      authoritativeTier = FirestoreProfileReconciler.parseTier(remoteData['tier']);
      effectiveProfile = await FirestoreProfileReconciler.reconcileRemoteProfile(
        dataStore: dataStore,
        effectiveProfile: effectiveProfile,
        remoteData: remoteData,
        remoteTier: authoritativeTier,
        lastSyncedAt: lastSyncedAt,
        now: now,
      );
    }

    batch.set(userDoc, {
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
      'last_synced_at': now.toUtc().toIso8601String(),
      'updated_at': effectiveProfile.updatedAt.toUtc().toIso8601String(),
      'schema_version': 4,
    }, SetOptions(merge: true));

    await batch.commit();

    return now;
  }

  Future<void> _syncCategories({
    required DocumentReference<Map<String, dynamic>> userDoc,
    required DateTime now,
    required DateTime? lastSyncedAt,
    required WriteBatch batch,
  }) async {
    final allCats = await dataStore.categories.getCategories();
    final localCustomCats = allCats.where((c) => !c.isSystem).toList();
    final localSystemCats = allCats.where((c) => c.isSystem).toList();
    final localMap = {for (final c in allCats) c.id.value: c};

    final remoteSnapshot = await userDoc.collection('categories').get();
    final remoteMap = {for (final doc in remoteSnapshot.docs) doc.id: doc};

    for (final cat in localCustomCats) {
      final remoteDoc = remoteMap[cat.id.value];
      if (remoteDoc == null) {
        final ref = userDoc.collection('categories').doc(cat.id.value);
        batch.set(ref, FirestoreCategoryMapper.toFirestore(cat, now: now));
      } else {
        final data = remoteDoc.data();
        final remoteDeletedAt = FirestoreProfileReconciler.parseTimestamp(data['deleted_at']);
        final remoteUpdatedAt = FirestoreProfileReconciler.parseTimestamp(data['updated_at']);

        if (remoteDeletedAt != null) {
          if (FirestoreProfileReconciler.isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
            await dataStore.categories.deleteCategory(cat.id);
          } else {
            batch.set(remoteDoc.reference, FirestoreCategoryMapper.toFirestore(cat, now: now));
          }
        } else if (remoteUpdatedAt != null &&
            lastSyncedAt != null &&
            remoteUpdatedAt.isAfter(lastSyncedAt)) {
          await dataStore.categories.saveCategory(FirestoreCategoryMapper.fromFirestore(data));
        } else {
          batch.set(remoteDoc.reference, FirestoreCategoryMapper.toFirestore(cat, now: now));
        }
      }
    }

    for (final cat in localSystemCats) {
      final remoteDoc = remoteMap[cat.id.value];
      if (cat.isHidden || remoteDoc != null) {
        if (remoteDoc == null) {
          final ref = userDoc.collection('categories').doc(cat.id.value);
          batch.set(ref, FirestoreCategoryMapper.toFirestore(cat, now: now));
        } else {
          final data = remoteDoc.data();
          final remoteUpdatedAt = FirestoreProfileReconciler.parseTimestamp(data['updated_at']);
          if (FirestoreProfileReconciler.isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
            final remoteHidden = data['is_hidden'] as bool? ?? false;
            if (remoteHidden && !cat.isHidden) {
              try {
                await dataStore.categories.hideCategory(cat.id);
              } on Object {
                // Category with active expenses cannot be hidden.
              }
            } else if (!remoteHidden && cat.isHidden) {
              await dataStore.categories.unhideCategory(cat.id);
            }
          } else {
            batch.set(remoteDoc.reference, FirestoreCategoryMapper.toFirestore(cat, now: now));
          }
        }
      }
    }

    for (final doc in remoteSnapshot.docs) {
      final data = doc.data();
      final isSystem = data['is_system'] as bool? ?? SystemCategories.isSystem(CategoryId(doc.id));
      if (isSystem) continue;

      if (localMap.containsKey(doc.id)) continue;

      final remoteDeletedAt = FirestoreProfileReconciler.parseTimestamp(data['deleted_at']);
      final remoteUpdatedAt = FirestoreProfileReconciler.parseTimestamp(data['updated_at']);

      if (remoteDeletedAt != null) continue;

      if (FirestoreProfileReconciler.isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
        final remoteCategory = FirestoreCategoryMapper.fromFirestore(data);
        await dataStore.categories.saveCategory(remoteCategory);
        if (remoteCategory.isHidden) {
          try {
            await dataStore.categories.hideCategory(remoteCategory.id);
          } on Object {
            // Category with active expenses cannot be hidden.
          }
        }
      } else {
        batch.update(doc.reference, _tombstone(now));
      }
    }
  }

  Future<void> _syncIncomeOverrides({
    required DocumentReference<Map<String, dynamic>> userDoc,
    required DateTime now,
    required DateTime? lastSyncedAt,
    required WriteBatch batch,
  }) async {
    final localOverrides = await dataStore.incomes.getOverrides();
    final localMap = {for (final o in localOverrides) o.id.value: o};

    final remoteSnapshot = await userDoc.collection('income_overrides').get();
    final remoteMap = {for (final doc in remoteSnapshot.docs) doc.id: doc};

    for (final override in localOverrides) {
      final remoteDoc = remoteMap[override.id.value];
      if (remoteDoc == null) {
        final ref = userDoc.collection('income_overrides').doc(override.id.value);
        batch.set(ref, FirestoreIncomeOverrideMapper.toFirestore(override, now: now));
      } else {
        final data = remoteDoc.data();
        final remoteDeletedAt = FirestoreProfileReconciler.parseTimestamp(data['deleted_at']);
        final remoteUpdatedAt = FirestoreProfileReconciler.parseTimestamp(data['updated_at']);

        if (remoteDeletedAt != null) {
          if (FirestoreProfileReconciler.isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
            await dataStore.incomes.deleteOverride(override.yearMonth);
          } else {
            batch.set(
              remoteDoc.reference,
              FirestoreIncomeOverrideMapper.toFirestore(override, now: now),
            );
          }
        } else if (remoteUpdatedAt != null &&
            lastSyncedAt != null &&
            remoteUpdatedAt.isAfter(lastSyncedAt)) {
          final updatedOverride = FirestoreIncomeOverrideMapper.fromFirestore(data);
          await dataStore.incomes.setOverride(updatedOverride);
        } else {
          batch.set(
            remoteDoc.reference,
            FirestoreIncomeOverrideMapper.toFirestore(override, now: now),
          );
        }
      }
    }

    for (final doc in remoteSnapshot.docs) {
      if (localMap.containsKey(doc.id)) continue;

      final data = doc.data();
      final remoteDeletedAt = FirestoreProfileReconciler.parseTimestamp(data['deleted_at']);
      final remoteUpdatedAt = FirestoreProfileReconciler.parseTimestamp(data['updated_at']);

      if (remoteDeletedAt != null) continue;

      if (FirestoreProfileReconciler.isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
        final remoteOverride = FirestoreIncomeOverrideMapper.fromFirestore(data);
        await dataStore.incomes.setOverride(remoteOverride);
      } else {
        batch.update(doc.reference, _tombstone(now));
      }
    }
  }

  Future<void> _syncExpenses({
    required DocumentReference<Map<String, dynamic>> userDoc,
    required DateTime now,
    required DateTime? lastSyncedAt,
    required WriteBatch batch,
  }) async {
    final localExpenses = await dataStore.expenses.getExpenses();
    final localMap = {for (final e in localExpenses) e.id.value: e};

    final remoteSnapshot = await userDoc.collection('expenses').get();
    final remoteMap = {for (final doc in remoteSnapshot.docs) doc.id: doc};

    for (final expense in localExpenses) {
      final remoteDoc = remoteMap[expense.id.value];
      if (remoteDoc == null) {
        final ref = userDoc.collection('expenses').doc(expense.id.value);
        batch.set(ref, FirestoreExpenseMapper.toFirestore(expense, now: now));
      } else {
        final data = remoteDoc.data();
        final remoteDeletedAt = FirestoreProfileReconciler.parseTimestamp(data['deleted_at']);
        final remoteUpdatedAt = FirestoreProfileReconciler.parseTimestamp(data['updated_at']);

        if (remoteDeletedAt != null) {
          if (FirestoreProfileReconciler.isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
            await dataStore.expenses.deleteExpense(expense.id);
          } else {
            batch.set(remoteDoc.reference, FirestoreExpenseMapper.toFirestore(expense, now: now));
          }
        } else if (remoteUpdatedAt != null &&
            lastSyncedAt != null &&
            remoteUpdatedAt.isAfter(lastSyncedAt)) {
          final updatedExpense = FirestoreExpenseMapper.fromFirestore(data);
          await dataStore.expenses.saveExpense(updatedExpense);
        } else {
          batch.set(remoteDoc.reference, FirestoreExpenseMapper.toFirestore(expense, now: now));
        }
      }
    }

    for (final doc in remoteSnapshot.docs) {
      if (localMap.containsKey(doc.id)) continue;

      final data = doc.data();
      final remoteDeletedAt = FirestoreProfileReconciler.parseTimestamp(data['deleted_at']);
      final remoteUpdatedAt = FirestoreProfileReconciler.parseTimestamp(data['updated_at']);

      if (remoteDeletedAt != null) continue;

      if (FirestoreProfileReconciler.isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
        final remoteExpense = FirestoreExpenseMapper.fromFirestore(data);
        await dataStore.expenses.saveExpense(remoteExpense);
      } else {
        batch.update(doc.reference, _tombstone(now));
      }
    }
  }

  static Map<String, dynamic> _tombstone(DateTime now) {
    final nowIso = now.toUtc().toIso8601String();
    return {'deleted_at': nowIso, 'updated_at': nowIso};
  }
}
