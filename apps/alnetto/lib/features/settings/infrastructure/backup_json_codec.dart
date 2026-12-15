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
    final map = _requireMap(item, 'Category');
    final id = _requireNonEmptyString(map, 'id', 'Category is missing a valid id');
    final name = _requireNonEmptyString(map, 'name', 'Category is missing a valid name');
    final iconKey = _optString(map, 'iconKey');
    final colorKey = _optString(map, 'colorKey');
    final isHidden = _optBool(map, 'isHidden', fallback: false);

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
    final map = _requireMap(item, 'UserProfile');
    final id = _optString(map, 'id') ?? 'usr_restored';
    final email = _optString(map, 'email');
    final displayName = _optString(map, 'displayName');
    final photoUrl = _optString(map, 'photoUrl');
    final isGuest = _optBool(map, 'isGuest', fallback: true);
    final tierName = _optString(map, 'tier');
    final tier = SubscriptionTier.values.firstWhere(
      (t) => t.name == tierName,
      orElse: () => SubscriptionTier.free,
    );
    final themeName = _optString(map, 'themeMode') ?? 'system';
    final themeMode = ProfileThemeMode.values.firstWhere(
      (t) => t.name == themeName,
      orElse: () => ProfileThemeMode.system,
    );
    final modeName = _optString(map, 'dashboardDisplayMode');
    final mode = DashboardDisplayMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => DashboardDisplayMode.accrual,
    );

    final createdAt = DateTime.tryParse(_optString(map, 'createdAt') ?? '') ?? clock.now();
    final updatedAt = DateTime.tryParse(_optString(map, 'updatedAt') ?? '') ?? createdAt;
    final lastSyncedAt = DateTime.tryParse(_optString(map, 'lastSyncedAt') ?? '');

    final rawBaseIncome = map['baseMonthlyIncome'];
    final baseIncome = rawBaseIncome != null
        ? _parseMoney(rawBaseIncome, label: 'UserProfile baseMonthlyIncome', requirePositive: false)
        : null;

    final reminderDaysBefore = _optIntInRange(map, 'reminderDaysBefore', 0, 30, 1);
    final reminderHour = _optIntInRange(map, 'reminderHour', 0, 23, 9);
    final reminderMinute = _optIntInRange(map, 'reminderMinute', 0, 59, 0);
    final crashlyticsConsent = _opt<bool>(map, 'crashlyticsConsent', 'boolean');
    final rawAnalyticsConsent = _opt<bool>(map, 'analyticsConsent', 'boolean');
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
      baseMonthlyIncome: baseIncome,
      cloudSyncEnabled: _optBool(map, 'cloudSyncEnabled', fallback: false),
      notificationsEnabled: _optBool(map, 'notificationsEnabled', fallback: false),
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
    final map = _requireMap(item, 'IncomeOverride');
    final id = _optString(map, 'id');
    final yearMonthStr = _optString(map, 'yearMonth');
    final notes = _optString(map, 'notes') ?? _optString(map, 'note');
    final createdAtStr = _optString(map, 'createdAt');
    final updatedAtStr = _optString(map, 'updatedAt');

    if (id == null || id.trim().isEmpty) {
      throw const FormatException('IncomeOverride is missing a valid id');
    }
    if (yearMonthStr == null || yearMonthStr.trim().isEmpty) {
      throw const FormatException('IncomeOverride is missing yearMonth');
    }

    final amount = _parseMoney(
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
    final map = _requireMap(item, 'Expense');
    final id = _requireNonEmptyString(map, 'id', 'Expense is missing a valid id');
    final title = _requireNonEmptyString(map, 'title', 'Expense is missing a title');
    final startDateStr = _optString(map, 'startDate');
    final endDateStr = _optString(map, 'endDate');
    final notes = _optString(map, 'notes');
    final isPaused = _optBool(map, 'isPaused', fallback: false);
    final reminderEnabled = _optBool(map, 'reminderEnabled', fallback: true);
    final isVariableAmount = _optBool(map, 'isVariableAmount', fallback: false);

    final amount = _parseMoney(map['amount'], label: 'Expense amount', requirePositive: true);
    final rawLastBilled = map['lastBilledAmount'];
    final lastBilledAmount = rawLastBilled != null
        ? _parseMoney(rawLastBilled, label: 'Expense lastBilledAmount', requirePositive: false)
        : null;
    final lastBilledDateStr = _optString(map, 'lastBilledDate');
    final lastBilledDate = lastBilledDateStr != null ? DateTime.tryParse(lastBilledDateStr) : null;
    final prevId = _optString(map, 'previousExpenseId');
    final previousExpenseId = prevId != null && prevId.trim().isNotEmpty ? ExpenseId(prevId) : null;
    final pauseIntervals = _decodePauseIntervals(map['pauseIntervals'], id);

    final recurrenceMap = _requireMap(map['recurrence'], 'Expense recurrence');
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
    final type = _optString(map, 'type');
    return switch (type) {
      'weekly' => Weekly(_optIntInRange(map, 'weekday', 1, 7, 1)),
      'monthly' => Monthly(_optIntInRange(map, 'dayOfMonth', 1, 31, 1)),
      'everyNMonths' => EveryNMonths(
        intervalMonths: _optIntInRange(map, 'intervalMonths', 2, 120, 2),
        dayOfMonth: _optIntInRange(map, 'dayOfMonth', 1, 31, 1),
      ),
      'yearly' => Yearly(
        month: _optIntInRange(map, 'month', 1, 12, 1),
        dayOfMonth: _optIntInRange(map, 'dayOfMonth', 1, 31, 1),
      ),
      _ => throw FormatException('Unsupported recurrence type: $type'),
    };
  }

  static List<ExpensePauseInterval> _decodePauseIntervals(Object? rawList, String expenseId) {
    if (rawList == null) return const [];
    if (rawList is! List<Object?>) {
      throw const FormatException('Expense pauseIntervals must be a JSON array');
    }
    return [
      for (final raw in rawList)
        if (raw is Map<String, Object?> && raw['id'] is String && raw['pausedFrom'] is String)
          if (DateTime.tryParse(raw['pausedFrom']! as String) case final fromDate?)
            ExpensePauseInterval(
              id: ExpensePauseIntervalId(raw['id']! as String),
              expenseId: ExpenseId(expenseId),
              pausedFrom: fromDate,
              pausedUntil: _parseOptionalEndDate(raw['pausedUntil'], fromDate),
              createdAt: raw['createdAt'] is String
                  ? DateTime.tryParse(raw['createdAt']! as String) ?? fromDate
                  : fromDate,
            ),
    ];
  }

  static DateTime? _parseOptionalEndDate(Object? rawUntil, DateTime fromDate) {
    if (rawUntil is! String) return null;
    final untilDate = DateTime.tryParse(rawUntil);
    if (untilDate != null && untilDate.isBefore(fromDate)) {
      throw const FormatException('Expense pauseInterval pausedUntil cannot be before pausedFrom');
    }
    return untilDate;
  }

  static Map<String, Object?> _requireMap(Object? raw, String label) {
    if (raw is! Map<String, Object?>) {
      throw FormatException('$label entry must be a JSON object');
    }
    return raw;
  }

  static T? _opt<T extends Object>(Map<String, Object?> map, String key, String typeName) {
    final value = map[key];
    if (value == null) return null;
    if (value is T) return value;
    throw FormatException('Expected $typeName for "$key"');
  }

  static String _requireNonEmptyString(Map<String, Object?> map, String key, String errorMessage) {
    final value = _optString(map, key);
    if (value == null || value.trim().isEmpty) {
      throw FormatException(errorMessage);
    }
    return value;
  }

  static String? _optString(Map<String, Object?> map, String key) =>
      _opt<String>(map, key, 'string');
  static int? _optInt(Map<String, Object?> map, String key) => _opt<int>(map, key, 'integer');
  static bool _optBool(Map<String, Object?> map, String key, {required bool fallback}) =>
      _opt<bool>(map, key, 'boolean') ?? fallback;

  static int _optIntInRange(Map<String, Object?> map, String key, int min, int max, int fallback) {
    final value = _optInt(map, key) ?? fallback;
    if (value < min || value > max) {
      throw FormatException('Expected "$key" between $min and $max');
    }
    return value;
  }

  static Money _parseMoney(Object? raw, {required String label, required bool requirePositive}) {
    final map = _requireMap(raw, label);
    final minorUnits = _optInt(map, 'minorUnits');
    if (minorUnits == null || (requirePositive ? minorUnits <= 0 : minorUnits < 0)) {
      throw FormatException(
        requirePositive ? '$label must be positive' : '$label must be non-negative',
      );
    }
    if (minorUnits > Money.maxAllowedMinorUnits) {
      throw FormatException('$label exceeds maximum allowed amount');
    }
    final currencyCode = _optString(map, 'currency') ?? 'EUR';
    return Money.fromCents(minorUnits, Currency.tryFromCode(currencyCode) ?? Currency.eur);
  }
}
