import 'package:alnetto/features/profile/infrastructure/cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/firestore_mappers.dart';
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

    // 2. Sync budgets
    await _syncBudgets(userDoc: userDoc, now: now, lastSyncedAt: lastSyncedAt, batch: batch);

    // 3. Sync income overrides
    await _syncIncomeOverrides(
      userDoc: userDoc,
      now: now,
      lastSyncedAt: lastSyncedAt,
      batch: batch,
    );

    // 4. Sync expenses
    await _syncExpenses(userDoc: userDoc, now: now, lastSyncedAt: lastSyncedAt, batch: batch);

    // 5. Reconcile and update user profile root document
    var effectiveProfile = profile;
    final remoteUserDoc = await userDoc.get();
    if (remoteUserDoc.exists) {
      final remoteData = remoteUserDoc.data()!;
      final remoteUpdatedAt = _parseTimestamp(remoteData['updated_at']);

      if (_isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
        final remoteBaseIncomeMinor = remoteData['base_monthly_income_minor_units'] as int?;
        final remoteCurrencyCode =
            remoteData['base_monthly_income_currency_code'] as String? ?? 'EUR';
        final remoteDisplayModeStr = remoteData['dashboard_display_mode'] as String?;

        final remoteBaseIncome = remoteBaseIncomeMinor != null
            ? Money.fromCents(remoteBaseIncomeMinor, Currency.fromCode(remoteCurrencyCode))
            : null;
        final remoteDisplayMode = remoteDisplayModeStr == 'cashFlow'
            ? DashboardDisplayMode.cashFlow
            : DashboardDisplayMode.accrual;

        if (remoteBaseIncome != effectiveProfile.baseMonthlyIncome) {
          await dataStore.incomes.setBaseIncome(remoteBaseIncome);
          effectiveProfile = effectiveProfile.copyWith(
            baseMonthlyIncome: remoteBaseIncome,
            clearBaseMonthlyIncome: remoteBaseIncome == null,
          );
        }

        if (remoteDisplayMode != effectiveProfile.dashboardDisplayMode) {
          final localProfile = await dataStore.userProfiles.getProfile();
          if (localProfile != null) {
            await dataStore.userProfiles.saveProfile(
              localProfile.copyWith(dashboardDisplayMode: remoteDisplayMode, updatedAt: now),
            );
          }
          effectiveProfile = effectiveProfile.copyWith(dashboardDisplayMode: remoteDisplayMode);
        }
      }
    }

    batch.set(userDoc, {
      'email': effectiveProfile.email,
      'display_name': effectiveProfile.displayName,
      'photo_url': effectiveProfile.photoUrl,
      'tier': effectiveProfile.tier.name,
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

    // Commit all cloud changes in an atomic batch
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
        final remoteDeletedAt = _parseTimestamp(data['deleted_at']);
        final remoteUpdatedAt = _parseTimestamp(data['updated_at']);

        if (remoteDeletedAt != null) {
          if (_isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
            await dataStore.categories.deleteCategory(cat.id);
          } else {
            batch.set(remoteDoc.reference, FirestoreCategoryMapper.toFirestore(cat, now: now));
          }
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
          final remoteUpdatedAt = _parseTimestamp(data['updated_at']);
          if (_isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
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

      final remoteDeletedAt = _parseTimestamp(data['deleted_at']);
      final remoteUpdatedAt = _parseTimestamp(data['updated_at']);

      if (remoteDeletedAt != null) continue;

      if (_isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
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

  Future<void> _syncBudgets({
    required DocumentReference<Map<String, dynamic>> userDoc,
    required DateTime now,
    required DateTime? lastSyncedAt,
    required WriteBatch batch,
  }) async {
    final currentBudget = await dataStore.budgets.getCurrentBudget();
    final remoteSnapshot = await userDoc.collection('budgets').get();
    final remoteMap = {for (final doc in remoteSnapshot.docs) doc.id: doc};

    if (currentBudget != null) {
      final remoteDoc = remoteMap[currentBudget.id.value];
      if (remoteDoc == null) {
        final ref = userDoc.collection('budgets').doc(currentBudget.id.value);
        batch.set(ref, FirestoreBudgetMapper.toFirestore(currentBudget, now: now));
      } else {
        final data = remoteDoc.data();
        final remoteDeletedAt = _parseTimestamp(data['deleted_at']);
        final remoteUpdatedAt = _parseTimestamp(data['updated_at']);

        if (remoteDeletedAt != null) {
          if (_isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
            await dataStore.budgets.deleteBudget(currentBudget.id);
          } else {
            batch.set(
              remoteDoc.reference,
              FirestoreBudgetMapper.toFirestore(currentBudget, now: now),
            );
          }
        }
      }
    }

    for (final doc in remoteSnapshot.docs) {
      if (currentBudget != null && currentBudget.id.value == doc.id) continue;

      final data = doc.data();
      final remoteDeletedAt = _parseTimestamp(data['deleted_at']);
      final remoteUpdatedAt = _parseTimestamp(data['updated_at']);

      if (remoteDeletedAt != null) continue;

      if (_isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
        final remoteBudget = FirestoreBudgetMapper.fromFirestore(data);
        await dataStore.budgets.setBudget(remoteBudget);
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
        final remoteDeletedAt = _parseTimestamp(data['deleted_at']);
        final remoteUpdatedAt = _parseTimestamp(data['updated_at']);

        if (remoteDeletedAt != null) {
          if (_isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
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
      final remoteDeletedAt = _parseTimestamp(data['deleted_at']);
      final remoteUpdatedAt = _parseTimestamp(data['updated_at']);

      if (remoteDeletedAt != null) continue;

      if (_isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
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
        final remoteDeletedAt = _parseTimestamp(data['deleted_at']);
        final remoteUpdatedAt = _parseTimestamp(data['updated_at']);

        if (remoteDeletedAt != null) {
          if (_isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
            await dataStore.expenses.deleteExpense(expense.id);
          } else {
            batch.set(remoteDoc.reference, FirestoreExpenseMapper.toFirestore(expense, now: now));
          }
        } else if (remoteUpdatedAt != null &&
            lastSyncedAt != null &&
            remoteUpdatedAt.isAfter(lastSyncedAt)) {
          final updatedExpense = FirestoreExpenseMapper.fromFirestore(data);
          await dataStore.expenses.saveExpense(updatedExpense);
        }
      }
    }

    for (final doc in remoteSnapshot.docs) {
      if (localMap.containsKey(doc.id)) continue;

      final data = doc.data();
      final remoteDeletedAt = _parseTimestamp(data['deleted_at']);
      final remoteUpdatedAt = _parseTimestamp(data['updated_at']);

      if (remoteDeletedAt != null) continue;

      if (_isRemoteNewer(remoteUpdatedAt, lastSyncedAt)) {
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

  static bool _isRemoteNewer(DateTime? remoteUpdatedAt, DateTime? lastSyncedAt) =>
      lastSyncedAt == null || (remoteUpdatedAt != null && remoteUpdatedAt.isAfter(lastSyncedAt));

  static DateTime? _parseTimestamp(dynamic raw) {
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }
}
