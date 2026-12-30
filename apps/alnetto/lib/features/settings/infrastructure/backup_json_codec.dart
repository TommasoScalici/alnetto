import 'package:alnetto/features/settings/infrastructure/backup_json_parsing_helpers.dart';
import 'package:alnetto_domain/alnetto_domain.dart';

/// Pure codec for serializing and deserializing domain entities to/from JSON maps
/// used in backup exports and restores.
abstract final class BackupJsonCodec {
  /// Encodes a domain [Category] to a JSON-compatible map.
  static Map<String, Object?> encodeCategory(Category c) => {
    'id': c.id.value,
    'name': c.name,
    'iconKey': c.iconKey,
    'colorKey': c.colorKey,
    'isHidden': c.isHidden,
  };

  /// Decodes a domain [Category] from a JSON map.
  static Category decodeCategory(Object? item) {
    final map = BackupJsonParsingHelpers.requireMap(item, 'Category');
    final id = BackupJsonParsingHelpers.requireNonEmptyString(
      map,
      'id',
      'Category is missing a valid id',
    );
    final name = BackupJsonParsingHelpers.requireNonEmptyString(
      map,
      'name',
      'Category is missing a valid name',
    );
    final iconKey = BackupJsonParsingHelpers.optString(map, 'iconKey');
    final colorKey = BackupJsonParsingHelpers.optString(map, 'colorKey');
    final isHidden = BackupJsonParsingHelpers.optBool(map, 'isHidden', fallback: false);

    return Category(
      id: CategoryId(id),
      name: name,
      iconKey: iconKey ?? 'category',
      colorKey: colorKey ?? 'slate',
      isHidden: isHidden,
    );
  }

  /// Encodes a domain [UserProfile] to a JSON-compatible map.
  static Map<String, Object?> encodeUserProfile(UserProfile p) => {
    'id': p.id.value,
    'email': p.email,
    'displayName': p.displayName,
    'photoUrl': p.photoUrl,
    'isGuest': p.isGuest,
    'tier': p.tier.name,
    'themeMode': p.themeMode.name,
    'dashboardDisplayMode': p.dashboardDisplayMode.name,
    'upcomingWindowDays': p.upcomingWindowDays,
    'baseMonthlyIncome': p.baseMonthlyIncome != null
        ? {
            'minorUnits': p.baseMonthlyIncome!.minorUnits,
            'currency': p.baseMonthlyIncome!.currency.code,
          }
        : null,
    'cloudSyncEnabled': p.cloudSyncEnabled,
    'notificationsEnabled': p.notificationsEnabled,
    'reminderDaysBefore': p.reminderDaysBefore,
    'reminderHour': p.reminderHour,
    'reminderMinute': p.reminderMinute,
    'analyticsConsent': p.analyticsConsent,
    'crashlyticsConsent': p.crashlyticsConsent,
    'createdAt': p.createdAt.toIso8601String(),
    'updatedAt': p.updatedAt.toIso8601String(),
    if (p.lastSyncedAt != null) 'lastSyncedAt': p.lastSyncedAt!.toIso8601String(),
  };

  /// Decodes a domain [UserProfile] from a JSON map.
  static UserProfile decodeUserProfile(Object? item, {Clock clock = const SystemClock()}) {
    final map = BackupJsonParsingHelpers.requireMap(item, 'UserProfile');
    final id = BackupJsonParsingHelpers.optString(map, 'id') ?? 'usr_restored';
    final email = BackupJsonParsingHelpers.optString(map, 'email');
    final displayName = BackupJsonParsingHelpers.optString(map, 'displayName');
    final photoUrl = BackupJsonParsingHelpers.optString(map, 'photoUrl');
    final isGuest = BackupJsonParsingHelpers.optBool(map, 'isGuest', fallback: true);
    final tierName = BackupJsonParsingHelpers.optString(map, 'tier');
    final tier = SubscriptionTier.values.firstWhere(
      (t) => t.name == tierName,
      orElse: () => SubscriptionTier.free,
    );
    final themeName = BackupJsonParsingHelpers.optString(map, 'themeMode') ?? 'system';
    final themeMode = ProfileThemeMode.values.firstWhere(
      (t) => t.name == themeName,
      orElse: () => ProfileThemeMode.system,
    );
    final modeName = BackupJsonParsingHelpers.optString(map, 'dashboardDisplayMode');
    final mode = DashboardDisplayMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => DashboardDisplayMode.accrual,
    );
    final upcomingWindowDays = BackupJsonParsingHelpers.optIntInRange(
      map,
      'upcomingWindowDays',
      UserProfile.minUpcomingWindowDays,
      UserProfile.maxUpcomingWindowDays,
      UserProfile.defaultUpcomingWindowDays,
    );

    final createdAt =
        DateTime.tryParse(BackupJsonParsingHelpers.optString(map, 'createdAt') ?? '') ??
        clock.now();
    final updatedAt =
        DateTime.tryParse(BackupJsonParsingHelpers.optString(map, 'updatedAt') ?? '') ?? createdAt;
    final lastSyncedAt = DateTime.tryParse(
      BackupJsonParsingHelpers.optString(map, 'lastSyncedAt') ?? '',
    );

    final rawBaseIncome = map['baseMonthlyIncome'];
    final baseIncome = rawBaseIncome != null
        ? BackupJsonParsingHelpers.parseMoney(
            rawBaseIncome,
            label: 'UserProfile baseMonthlyIncome',
            requirePositive: false,
          )
        : null;

    final reminderDaysBefore = BackupJsonParsingHelpers.optIntInRange(
      map,
      'reminderDaysBefore',
      0,
      30,
      1,
    );
    final reminderHour = BackupJsonParsingHelpers.optIntInRange(map, 'reminderHour', 0, 23, 9);
    final reminderMinute = BackupJsonParsingHelpers.optIntInRange(map, 'reminderMinute', 0, 59, 0);
    final crashlyticsConsent = BackupJsonParsingHelpers.opt<bool>(
      map,
      'crashlyticsConsent',
      'boolean',
    );
    final rawAnalyticsConsent = BackupJsonParsingHelpers.opt<bool>(
      map,
      'analyticsConsent',
      'boolean',
    );
    final analyticsConsent = rawAnalyticsConsent == true && crashlyticsConsent != true
        ? false
        : rawAnalyticsConsent;

    return UserProfile(
      id: UserProfileId(id),
      email: email,
      displayName: displayName,
      photoUrl: photoUrl,
      isGuest: isGuest,
      tier: tier,
      themeMode: themeMode,
      dashboardDisplayMode: mode,
      upcomingWindowDays: upcomingWindowDays,
      baseMonthlyIncome: baseIncome,
      cloudSyncEnabled: BackupJsonParsingHelpers.optBool(map, 'cloudSyncEnabled', fallback: false),
      notificationsEnabled: BackupJsonParsingHelpers.optBool(
        map,
        'notificationsEnabled',
        fallback: false,
      ),
      reminderDaysBefore: reminderDaysBefore,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      analyticsConsent: analyticsConsent,
      crashlyticsConsent: crashlyticsConsent,
      createdAt: createdAt,
      updatedAt: updatedAt,
      lastSyncedAt: lastSyncedAt,
    );
  }

  /// Encodes a domain [MonthlyIncomeOverride] to a JSON-compatible map.
  static Map<String, Object?> encodeIncomeOverride(MonthlyIncomeOverride o) => {
    'id': o.id.value,
    'yearMonth': o.yearMonth.toString(),
    'amount': {'minorUnits': o.amount.minorUnits, 'currency': o.amount.currency.code},
    'notes': o.notes,
    'createdAt': o.createdAt.toIso8601String(),
    'updatedAt': o.updatedAt.toIso8601String(),
  };

  /// Decodes a domain [MonthlyIncomeOverride] from a JSON map.
  static MonthlyIncomeOverride decodeIncomeOverride(
    Object? item, {
    Clock clock = const SystemClock(),
  }) {
    final map = BackupJsonParsingHelpers.requireMap(item, 'IncomeOverride');
    final id = BackupJsonParsingHelpers.optString(map, 'id');
    final yearMonthStr = BackupJsonParsingHelpers.optString(map, 'yearMonth');
    final notes =
        BackupJsonParsingHelpers.optString(map, 'notes') ??
        BackupJsonParsingHelpers.optString(map, 'note');
    final createdAtStr = BackupJsonParsingHelpers.optString(map, 'createdAt');
    final updatedAtStr = BackupJsonParsingHelpers.optString(map, 'updatedAt');

    if (id == null || id.trim().isEmpty) {
      throw const FormatException('IncomeOverride is missing a valid id');
    }
    if (yearMonthStr == null || yearMonthStr.trim().isEmpty) {
      throw const FormatException('IncomeOverride is missing yearMonth');
    }

    final amount = BackupJsonParsingHelpers.parseMoney(
      map['amount'],
      label: 'IncomeOverride amount',
      requirePositive: false,
    );
    if (!RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(yearMonthStr)) {
      throw FormatException('IncomeOverride has invalid yearMonth: $yearMonthStr');
    }
    final yearMonth = YearMonth.parse(yearMonthStr);
    final createdAt = DateTime.tryParse(createdAtStr ?? '') ?? clock.now();
    final updatedAt = DateTime.tryParse(updatedAtStr ?? '') ?? createdAt;

    return MonthlyIncomeOverride(
      id: IncomeOverrideId(id),
      yearMonth: yearMonth,
      amount: amount,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Encodes a domain [Expense] to a JSON-compatible map.
  static Map<String, Object?> encodeExpense(Expense e) => {
    'id': e.id.value,
    'title': e.title,
    'amount': {'minorUnits': e.amount.minorUnits, 'currency': e.amount.currency.code},
    'recurrence': encodeRecurrence(e.recurrence),
    'categoryIds': e.categoryIds.map((c) => c.value).toList(growable: false),
    'startDate': e.startDate.toIso8601String(),
    'endDate': e.endDate?.toIso8601String(),
    'notes': e.notes,
    'iconKey': e.iconKey,
    'isPaused': e.isPaused,
    'reminderEnabled': e.reminderEnabled,
    'isVariableAmount': e.isVariableAmount,
    'lastBilledAmount': e.lastBilledAmount != null
        ? {
            'minorUnits': e.lastBilledAmount!.minorUnits,
            'currency': e.lastBilledAmount!.currency.code,
          }
        : null,
    'lastBilledDate': e.lastBilledDate?.toIso8601String(),
    'previousExpenseId': e.previousExpenseId?.value,
    'pauseIntervals': [
      for (final p in e.pauseIntervals)
        {
          'id': p.id.value,
          'pausedFrom': p.pausedFrom.toIso8601String(),
          'pausedUntil': p.pausedUntil?.toIso8601String(),
          'createdAt': p.createdAt.toIso8601String(),
        },
    ],
  };

  /// Decodes a domain [Expense] from a JSON map.
  static Expense decodeExpense(Object? item) {
    final map = BackupJsonParsingHelpers.requireMap(item, 'Expense');
    final id = BackupJsonParsingHelpers.requireNonEmptyString(
      map,
      'id',
      'Expense is missing a valid id',
    );
    final title = BackupJsonParsingHelpers.requireNonEmptyString(
      map,
      'title',
      'Expense is missing a title',
    );
    final startDateStr = BackupJsonParsingHelpers.optString(map, 'startDate');
    final endDateStr = BackupJsonParsingHelpers.optString(map, 'endDate');
    final notes = BackupJsonParsingHelpers.optString(map, 'notes');
    final iconKey = BackupJsonParsingHelpers.optString(map, 'iconKey');
    final isPaused = BackupJsonParsingHelpers.optBool(map, 'isPaused', fallback: false);
    final reminderEnabled = BackupJsonParsingHelpers.optBool(
      map,
      'reminderEnabled',
      fallback: true,
    );
    final isVariableAmount = BackupJsonParsingHelpers.optBool(
      map,
      'isVariableAmount',
      fallback: false,
    );

    final amount = BackupJsonParsingHelpers.parseMoney(
      map['amount'],
      label: 'Expense amount',
      requirePositive: true,
    );
    final rawLastBilled = map['lastBilledAmount'];
    final lastBilledAmount = rawLastBilled != null
        ? BackupJsonParsingHelpers.parseMoney(
            rawLastBilled,
            label: 'Expense lastBilledAmount',
            requirePositive: false,
          )
        : null;
    final lastBilledDateStr = BackupJsonParsingHelpers.optString(map, 'lastBilledDate');
    final lastBilledDate = lastBilledDateStr != null ? DateTime.tryParse(lastBilledDateStr) : null;
    final prevId = BackupJsonParsingHelpers.optString(map, 'previousExpenseId');
    final previousExpenseId = prevId != null && prevId.trim().isNotEmpty ? ExpenseId(prevId) : null;
    final pauseIntervals = BackupJsonParsingHelpers.decodePauseIntervals(map['pauseIntervals'], id);

    final recurrenceMap = BackupJsonParsingHelpers.requireMap(
      map['recurrence'],
      'Expense recurrence',
    );
    final recurrence = decodeRecurrence(recurrenceMap);

    final categoryIdsRaw = map['categoryIds'];
    if (categoryIdsRaw is! List<Object?> || categoryIdsRaw.isEmpty) {
      throw const FormatException('Expense must have at least one categoryId');
    }
    final categoryIds = [
      for (final c in categoryIdsRaw)
        if (c is String && c.trim().isNotEmpty)
          CategoryId(c)
        else
          throw const FormatException('Expense categoryIds must contain non-empty strings'),
    ];

    if (categoryIds.toSet().length != categoryIds.length) {
      throw const FormatException('Expense categoryIds must not contain duplicates');
    }
    if (lastBilledAmount != null && lastBilledAmount.currency != amount.currency) {
      throw const FormatException('Expense lastBilledAmount currency must match amount');
    }

    final startDate =
        DateTime.tryParse(startDateStr ?? '') ??
        (throw const FormatException('Expense has invalid startDate'));
    final endDate = endDateStr != null ? DateTime.tryParse(endDateStr) : null;
    if (endDate != null && endDate.isBefore(startDate)) {
      throw const FormatException('Expense endDate cannot be before startDate');
    }

    return Expense(
      id: ExpenseId(id),
      title: title,
      amount: amount,
      recurrence: recurrence,
      categoryIds: categoryIds,
      startDate: startDate,
      endDate: endDate,
      notes: notes,
      iconKey: iconKey,
      isPaused: isPaused,
      reminderEnabled: reminderEnabled,
      isVariableAmount: isVariableAmount,
      lastBilledAmount: lastBilledAmount,
      lastBilledDate: lastBilledDate,
      pauseIntervals: pauseIntervals,
      previousExpenseId: previousExpenseId,
    );
  }

  /// Encodes a domain [Recurrence] to a JSON-compatible map.
  static Map<String, Object?> encodeRecurrence(Recurrence r) {
    return switch (r) {
      Weekly(:final weekday) => {'type': 'weekly', 'weekday': weekday},
      Monthly(:final dayOfMonth) => {'type': 'monthly', 'dayOfMonth': dayOfMonth},
      EveryNMonths(:final intervalMonths, :final dayOfMonth) => {
        'type': 'everyNMonths',
        'intervalMonths': intervalMonths,
        'dayOfMonth': dayOfMonth,
      },
      Yearly(:final month, :final dayOfMonth) => {
        'type': 'yearly',
        'month': month,
        'dayOfMonth': dayOfMonth,
      },
    };
  }

  /// Decodes a domain [Recurrence] from a JSON map.
  static Recurrence decodeRecurrence(Map<String, Object?> map) {
    final type = BackupJsonParsingHelpers.optString(map, 'type');
    return switch (type) {
      'weekly' => Weekly(BackupJsonParsingHelpers.optIntInRange(map, 'weekday', 1, 7, 1)),
      'monthly' => Monthly(BackupJsonParsingHelpers.optIntInRange(map, 'dayOfMonth', 1, 31, 1)),
      'everyNMonths' => EveryNMonths(
        intervalMonths: BackupJsonParsingHelpers.optIntInRange(map, 'intervalMonths', 2, 120, 2),
        dayOfMonth: BackupJsonParsingHelpers.optIntInRange(map, 'dayOfMonth', 1, 31, 1),
      ),
      'yearly' => Yearly(
        month: BackupJsonParsingHelpers.optIntInRange(map, 'month', 1, 12, 1),
        dayOfMonth: BackupJsonParsingHelpers.optIntInRange(map, 'dayOfMonth', 1, 31, 1),
      ),
      _ => throw FormatException('Unsupported recurrence type: $type'),
    };
  }
}
