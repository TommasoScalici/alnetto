import 'package:alnetto_domain/alnetto_domain.dart';

/// Pure codec for serializing and deserializing domain entities to/from JSON maps
/// used in backup exports and restores.
abstract final class BackupJsonCodec {
  /// Encodes a domain [Category] to a JSON-compatible map.
  static Map<String, dynamic> encodeCategory(Category c) => {
    'id': c.id.value,
    'name': c.name,
    'iconKey': c.iconKey,
    'colorKey': c.colorKey,
    'isHidden': c.isHidden,
  };

  /// Decodes a domain [Category] from a JSON map.
  static Category decodeCategory(dynamic item) {
    if (item is! Map<String, dynamic>) {
      throw const FormatException('Category entry must be a JSON object');
    }
    final id = item['id'] as String?;
    final name = item['name'] as String?;
    final iconKey = item['iconKey'] as String?;
    final colorKey = item['colorKey'] as String?;
    final isHidden = item['isHidden'] as bool? ?? false;

    if (id == null || id.trim().isEmpty) {
      throw const FormatException('Category is missing a valid id');
    }
    if (name == null || name.trim().isEmpty) {
      throw const FormatException('Category is missing a valid name');
    }

    return Category(
      id: CategoryId(id),
      name: name,
      iconKey: iconKey ?? 'category',
      colorKey: colorKey ?? 'slate',
      isHidden: isHidden,
    );
  }

  /// Encodes a domain [UserProfile] to a JSON-compatible map.
  static Map<String, dynamic> encodeUserProfile(UserProfile p) => {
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
    'createdAt': p.createdAt.toIso8601String(),
    'updatedAt': p.updatedAt.toIso8601String(),
    if (p.lastSyncedAt != null) 'lastSyncedAt': p.lastSyncedAt!.toIso8601String(),
  };

  /// Decodes a domain [UserProfile] from a JSON map.
  static UserProfile decodeUserProfile(dynamic item) {
    if (item is! Map<String, dynamic>) {
      throw const FormatException('UserProfile entry must be a JSON object');
    }
    final id = item['id'] as String? ?? 'usr_restored';
    final email = item['email'] as String?;
    final displayName = item['displayName'] as String?;
    final photoUrl = item['photoUrl'] as String?;
    final isGuest = item['isGuest'] as bool? ?? true;
    final tierName = item['tier'] as String?;
    final tier = SubscriptionTier.values.firstWhere(
      (t) => t.name == tierName,
      orElse: () => SubscriptionTier.free,
    );
    final themeName = item['themeMode'] as String? ?? 'system';
    final themeMode = ProfileThemeMode.values.firstWhere(
      (t) => t.name == themeName,
      orElse: () => ProfileThemeMode.system,
    );
    final modeName = item['dashboardDisplayMode'] as String?;
    final mode = DashboardDisplayMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => DashboardDisplayMode.accrual,
    );

    final createdAt = DateTime.tryParse(item['createdAt'] as String? ?? '') ?? DateTime.now();
    final updatedAt = DateTime.tryParse(item['updatedAt'] as String? ?? '') ?? createdAt;
    final lastSyncedAt = DateTime.tryParse(item['lastSyncedAt'] as String? ?? '');

    Money? baseIncome;
    if (item['baseMonthlyIncome'] is Map<String, dynamic>) {
      final map = item['baseMonthlyIncome'] as Map<String, dynamic>;
      final minorUnits = map['minorUnits'] as int?;
      final code = map['currency'] as String? ?? 'EUR';
      if (minorUnits != null && minorUnits >= 0) {
        baseIncome = Money.fromCents(minorUnits, Currency.tryFromCode(code) ?? Currency.eur);
      }
    }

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
      cloudSyncEnabled: item['cloudSyncEnabled'] as bool? ?? false,
      notificationsEnabled: item['notificationsEnabled'] as bool? ?? true,
      reminderDaysBefore: item['reminderDaysBefore'] as int? ?? 1,
      reminderHour: item['reminderHour'] as int? ?? 9,
      reminderMinute: item['reminderMinute'] as int? ?? 0,
      createdAt: createdAt,
      updatedAt: updatedAt,
      lastSyncedAt: lastSyncedAt,
    );
  }

  /// Encodes a domain [MonthlyIncomeOverride] to a JSON-compatible map.
  static Map<String, dynamic> encodeIncomeOverride(MonthlyIncomeOverride o) => {
    'id': o.id.value,
    'yearMonth': o.yearMonth.toString(),
    'amount': {'minorUnits': o.amount.minorUnits, 'currency': o.amount.currency.code},
    'notes': o.notes,
    'createdAt': o.createdAt.toIso8601String(),
    'updatedAt': o.updatedAt.toIso8601String(),
  };

  /// Decodes a domain [MonthlyIncomeOverride] from a JSON map.
  static MonthlyIncomeOverride decodeIncomeOverride(dynamic item) {
    if (item is! Map<String, dynamic>) {
      throw const FormatException('IncomeOverride entry must be a JSON object');
    }
    final id = item['id'] as String?;
    final yearMonthStr = item['yearMonth'] as String?;
    final amountMap = item['amount'] as Map<String, dynamic>?;
    final notes = item['notes'] as String? ?? item['note'] as String?;
    final createdAtStr = item['createdAt'] as String?;
    final updatedAtStr = item['updatedAt'] as String?;

    if (id == null || id.trim().isEmpty) {
      throw const FormatException('IncomeOverride is missing a valid id');
    }
    if (yearMonthStr == null || yearMonthStr.trim().isEmpty) {
      throw const FormatException('IncomeOverride is missing yearMonth');
    }
    if (amountMap == null) {
      throw const FormatException('IncomeOverride is missing amount');
    }

    final minorUnits = amountMap['minorUnits'] as int?;
    final currencyCode = amountMap['currency'] as String? ?? 'EUR';
    if (minorUnits == null || minorUnits < 0) {
      throw const FormatException('IncomeOverride amount must be non-negative');
    }

    final yearMonth = YearMonth.parse(yearMonthStr);
    final amount = Money.fromCents(minorUnits, Currency.tryFromCode(currencyCode) ?? Currency.eur);
    final createdAt = DateTime.tryParse(createdAtStr ?? '') ?? DateTime.now();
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

  /// Encodes a domain [Budget] to a JSON-compatible map.
  static Map<String, dynamic> encodeBudget(Budget b) => {
    'id': b.id.value,
    'monthlyLimit': {
      'minorUnits': b.monthlyLimit.minorUnits,
      'currency': b.monthlyLimit.currency.code,
    },
    'effectiveFrom': b.effectiveFrom.toIso8601String(),
    'effectiveTo': b.effectiveTo?.toIso8601String(),
  };

  /// Decodes a domain [Budget] from a JSON map.
  static Budget decodeBudget(dynamic item) {
    if (item is! Map<String, dynamic>) {
      throw const FormatException('Budget entry must be a JSON object');
    }
    final id = item['id'] as String?;
    final limitMap = item['monthlyLimit'] as Map<String, dynamic>?;
    final effectiveFromStr = item['effectiveFrom'] as String?;
    final effectiveToStr = item['effectiveTo'] as String?;

    if (id == null || id.trim().isEmpty) {
      throw const FormatException('Budget is missing a valid id');
    }
    if (limitMap == null) {
      throw const FormatException('Budget is missing monthlyLimit map');
    }
    final minorUnits = limitMap['minorUnits'] as int?;
    final currencyCode = limitMap['currency'] as String? ?? 'EUR';
    if (minorUnits == null || minorUnits <= 0) {
      throw const FormatException('Budget monthlyLimit must be positive');
    }

    final effectiveFrom = DateTime.tryParse(effectiveFromStr ?? '');
    if (effectiveFrom == null) {
      throw const FormatException('Budget has invalid effectiveFrom date');
    }

    return Budget(
      id: BudgetId(id),
      monthlyLimit: Money.fromCents(minorUnits, Currency.tryFromCode(currencyCode) ?? Currency.eur),
      effectiveFrom: effectiveFrom,
      effectiveTo: effectiveToStr != null ? DateTime.tryParse(effectiveToStr) : null,
    );
  }

  /// Encodes a domain [Expense] to a JSON-compatible map.
  static Map<String, dynamic> encodeExpense(Expense e) => {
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
  static Expense decodeExpense(dynamic item) {
    if (item is! Map<String, dynamic>) {
      throw const FormatException('Expense entry must be a JSON object');
    }
    final id = item['id'] as String?;
    final title = item['title'] as String?;
    final amountMap = item['amount'] as Map<String, dynamic>?;
    final recurrenceMap = item['recurrence'] as Map<String, dynamic>?;
    final categoryIdsRaw = item['categoryIds'] as List<dynamic>?;
    final startDateStr = item['startDate'] as String?;
    final endDateStr = item['endDate'] as String?;
    final notes = item['notes'] as String?;
    final isPaused = item['isPaused'] as bool? ?? false;
    final reminderEnabled = item['reminderEnabled'] as bool? ?? true;
    final isVariableAmount = item['isVariableAmount'] as bool? ?? false;

    Money? lastBilledAmount;
    if (item['lastBilledAmount'] is Map<String, dynamic>) {
      final map = item['lastBilledAmount'] as Map<String, dynamic>;
      final minorUnits = map['minorUnits'] as int?;
      final code = map['currency'] as String? ?? 'EUR';
      if (minorUnits != null && minorUnits >= 0) {
        lastBilledAmount = Money.fromCents(minorUnits, Currency.tryFromCode(code) ?? Currency.eur);
      }
    }
    final lastBilledDateStr = item['lastBilledDate'] as String?;
    final lastBilledDate = lastBilledDateStr != null ? DateTime.tryParse(lastBilledDateStr) : null;
    final prevId = item['previousExpenseId'] as String?;
    final previousExpenseId = prevId != null && prevId.trim().isNotEmpty ? ExpenseId(prevId) : null;
    final pauseIntervals = _decodePauseIntervals(item['pauseIntervals'], id);

    if (id == null || id.trim().isEmpty) {
      throw const FormatException('Expense is missing a valid id');
    }
    if (title == null || title.trim().isEmpty) {
      throw const FormatException('Expense is missing a title');
    }
    if (amountMap == null) {
      throw const FormatException('Expense is missing amount');
    }
    final minorUnits = amountMap['minorUnits'] as int?;
    final currencyCode = amountMap['currency'] as String? ?? 'EUR';
    if (minorUnits == null || minorUnits <= 0) {
      throw const FormatException('Expense amount must be positive');
    }

    if (recurrenceMap == null) {
      throw const FormatException('Expense is missing recurrence');
    }
    final recurrence = decodeRecurrence(recurrenceMap);

    if (categoryIdsRaw == null || categoryIdsRaw.isEmpty) {
      throw const FormatException('Expense must have at least one categoryId');
    }
    final categoryIds = categoryIdsRaw.map((c) => CategoryId(c.toString())).toList(growable: false);

    final startDate = DateTime.tryParse(startDateStr ?? '');
    if (startDate == null) {
      throw const FormatException('Expense has invalid startDate');
    }

    return Expense(
      id: ExpenseId(id),
      title: title,
      amount: Money.fromCents(minorUnits, Currency.tryFromCode(currencyCode) ?? Currency.eur),
      recurrence: recurrence,
      categoryIds: categoryIds,
      startDate: startDate,
      endDate: endDateStr != null ? DateTime.tryParse(endDateStr) : null,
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
  static Map<String, dynamic> encodeRecurrence(Recurrence r) {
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
  static Recurrence decodeRecurrence(Map<String, dynamic> map) {
    final type = map['type'] as String?;
    return switch (type) {
      'weekly' => Weekly(map['weekday'] as int? ?? 1),
      'monthly' => Monthly(map['dayOfMonth'] as int? ?? 1),
      'everyNMonths' => EveryNMonths(
        intervalMonths: map['intervalMonths'] as int? ?? 2,
        dayOfMonth: map['dayOfMonth'] as int? ?? 1,
      ),
      'yearly' => Yearly(
        month: map['month'] as int? ?? 1,
        dayOfMonth: map['dayOfMonth'] as int? ?? 1,
      ),
      _ => throw FormatException('Unsupported recurrence type: $type'),
    };
  }

  static List<ExpensePauseInterval> _decodePauseIntervals(dynamic rawList, String? expenseId) {
    if (rawList is! List<dynamic> || expenseId == null) return const [];
    return [
      for (final raw in rawList)
        if (raw is Map<String, dynamic> && raw['id'] is String && raw['pausedFrom'] is String)
          if (DateTime.tryParse(raw['pausedFrom'] as String) case final fromDate?)
            ExpensePauseInterval(
              id: ExpensePauseIntervalId(raw['id'] as String),
              expenseId: ExpenseId(expenseId),
              pausedFrom: fromDate,
              pausedUntil: raw['pausedUntil'] is String
                  ? DateTime.tryParse(raw['pausedUntil'] as String)
                  : null,
              createdAt: raw['createdAt'] is String
                  ? DateTime.tryParse(raw['createdAt'] as String) ?? fromDate
                  : fromDate,
            ),
    ];
  }
}
