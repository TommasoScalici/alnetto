import 'package:alnetto_domain/alnetto_domain.dart';

/// Bidirectional serialization between [Expense] domain entities and Firestore document maps.
abstract final class FirestoreExpenseMapper {
  /// Converts [expense] into a Firestore JSON document map.
  static Map<String, Object?> toFirestore(
    Expense expense, {
    required DateTime now,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    final recurrenceMap = _recurrenceToMap(expense.recurrence);
    final createdIso = (createdAt ?? now).toUtc().toIso8601String();
    final updatedIso = (updatedAt ?? now).toUtc().toIso8601String();

    return {
      'id': expense.id.value,
      'title': expense.title,
      'amount_minor_units': expense.amount.minorUnits,
      'currency_code': expense.amount.currency.code,
      'recurrence_kind': recurrenceMap['kind'],
      'recurrence_weekday': recurrenceMap['weekday'],
      'recurrence_day_of_month': recurrenceMap['day_of_month'],
      'recurrence_interval_months': recurrenceMap['interval_months'],
      'recurrence_month': recurrenceMap['month'],
      'category_ids': [for (final c in expense.categoryIds) c.value],
      'start_date': CalendarUtils.formatIsoDate(expense.startDate),
      'end_date': expense.endDate != null ? CalendarUtils.formatIsoDate(expense.endDate!) : null,
      'is_paused': expense.isPaused,
      'reminder_enabled': expense.reminderEnabled,
      'is_variable_amount': expense.isVariableAmount,
      'last_billed_amount_minor_units': expense.lastBilledAmount?.minorUnits,
      'last_billed_date': expense.lastBilledDate != null
          ? CalendarUtils.formatIsoDate(expense.lastBilledDate!)
          : null,
      'notes': expense.notes,
      'icon_key': expense.iconKey,
      'previous_expense_id': expense.previousExpenseId?.value,
      'pause_intervals': [
        for (final p in expense.pauseIntervals)
          {
            'id': p.id.value,
            'paused_from': CalendarUtils.formatIsoDate(p.pausedFrom),
            'paused_until': p.pausedUntil != null
                ? CalendarUtils.formatIsoDate(p.pausedUntil!)
                : null,
            'created_at': p.createdAt.toUtc().toIso8601String(),
          },
      ],
      'created_at': createdIso,
      'updated_at': updatedIso,
      'deleted_at': deletedAt?.toUtc().toIso8601String(),
    };
  }

  /// Reconstitutes a domain [Expense] from a Firestore document [data] map.
  static Expense fromFirestore(Map<String, Object?> data) {
    final rawTitle = data['title'] as String?;
    if (rawTitle == null || rawTitle.trim().isEmpty) {
      throw const FormatException('Expense title is missing or empty.');
    }

    final rawAmount = data['amount_minor_units'];
    if (rawAmount is! int || rawAmount <= 0) {
      throw const FormatException('Expense amount_minor_units must be a positive integer.');
    }

    final currency = Currency.fromCode(data['currency_code'] as String? ?? 'EUR');
    final amount = Money.fromCents(rawAmount, currency);

    final rawCategoryIds = [
      for (final item in data['category_ids'] as List<Object?>? ?? const <Object?>[])
        if (item is String && item.trim().isNotEmpty) item,
    ];
    final categoryIds = rawCategoryIds.map(CategoryId.new).toList();
    final effectiveCategories = categoryIds.isEmpty
        ? [SystemCategories.subscriptionsId]
        : categoryIds;

    final startDate = DateTime.parse('${data['start_date']}T00:00:00.000Z');
    final rawEndDate = data['end_date'] as String?;
    final endDate = rawEndDate != null ? DateTime.parse('${rawEndDate}T00:00:00.000Z') : null;

    final rawLastBilledAmount = data['last_billed_amount_minor_units'] as int?;
    final lastBilledAmount = rawLastBilledAmount != null
        ? Money.fromCents(rawLastBilledAmount, currency)
        : null;
    final rawLastBilledDate = data['last_billed_date'] as String?;
    final lastBilledDate = rawLastBilledDate != null
        ? DateTime.parse('${rawLastBilledDate}T00:00:00.000Z')
        : null;

    final prevId = data['previous_expense_id'] as String?;
    final previousExpenseId = prevId != null && prevId.trim().isNotEmpty ? ExpenseId(prevId) : null;

    final rawIntervals = data['pause_intervals'] as List<Object?>?;
    final pauseIntervals = <ExpensePauseInterval>[];
    if (rawIntervals != null) {
      for (final raw in rawIntervals) {
        if (raw is Map<Object?, Object?>) {
          final pId = raw['id'];
          final pFrom = raw['paused_from'];
          final pUntil = raw['paused_until'];
          final pCreated = raw['created_at'];
          if (pId is String && pFrom is String) {
            pauseIntervals.add(
              ExpensePauseInterval(
                id: ExpensePauseIntervalId(pId),
                expenseId: ExpenseId(data['id']! as String),
                pausedFrom: DateTime.parse('${pFrom}T00:00:00.000Z'),
                pausedUntil: pUntil is String ? DateTime.parse('${pUntil}T00:00:00.000Z') : null,
                createdAt: pCreated is String
                    ? DateTime.parse(pCreated)
                    : DateTime.parse('${pFrom}T00:00:00.000Z'),
              ),
            );
          }
        }
      }
    }

    return Expense(
      id: ExpenseId(data['id']! as String),
      title: rawTitle.trim(),
      amount: amount,
      recurrence: _recurrenceFromMap(data),
      categoryIds: effectiveCategories,
      startDate: startDate,
      endDate: endDate,
      isPaused: data['is_paused'] as bool? ?? false,
      reminderEnabled: data['reminder_enabled'] as bool? ?? true,
      isVariableAmount: data['is_variable_amount'] as bool? ?? false,
      lastBilledAmount: lastBilledAmount,
      lastBilledDate: lastBilledDate,
      notes: data['notes'] as String?,
      iconKey: data['icon_key'] as String?,
      pauseIntervals: pauseIntervals,
      previousExpenseId: previousExpenseId,
    );
  }

  static Map<String, Object?> _recurrenceToMap(Recurrence recurrence) {
    return switch (recurrence) {
      Weekly(:final weekday) => {
        'kind': 'weekly',
        'weekday': weekday,
        'day_of_month': null,
        'interval_months': null,
        'month': null,
      },
      Monthly(:final dayOfMonth) => {
        'kind': 'monthly',
        'weekday': null,
        'day_of_month': dayOfMonth,
        'interval_months': null,
        'month': null,
      },
      EveryNMonths(:final intervalMonths, :final dayOfMonth) => {
        'kind': 'everyNMonths',
        'weekday': null,
        'day_of_month': dayOfMonth,
        'interval_months': intervalMonths,
        'month': null,
      },
      Yearly(:final month, :final dayOfMonth) => {
        'kind': 'yearly',
        'weekday': null,
        'day_of_month': dayOfMonth,
        'interval_months': null,
        'month': month,
      },
    };
  }

  static Recurrence _recurrenceFromMap(Map<String, Object?> data) {
    final kind = data['recurrence_kind'] as String?;
    return switch (kind) {
      'weekly' => Weekly(data['recurrence_weekday'] as int? ?? DateTime.monday),
      'monthly' => Monthly(data['recurrence_day_of_month'] as int? ?? 1),
      'everyNMonths' || 'every_n_months' => EveryNMonths(
        intervalMonths: data['recurrence_interval_months'] as int? ?? 2,
        dayOfMonth: data['recurrence_day_of_month'] as int? ?? 1,
      ),
      'yearly' => Yearly(
        month: data['recurrence_month'] as int? ?? 1,
        dayOfMonth: data['recurrence_day_of_month'] as int? ?? 1,
      ),
      _ => throw FormatException('Unsupported recurrence_kind: $kind'),
    };
  }
}

/// Bidirectional serialization between [Category] entities and Firestore documents.
abstract final class FirestoreCategoryMapper {
  /// Converts [category] into a Firestore JSON map.
  static Map<String, Object?> toFirestore(
    Category category, {
    required DateTime now,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    final createdIso = (createdAt ?? now).toUtc().toIso8601String();
    final updatedIso = (updatedAt ?? now).toUtc().toIso8601String();
    return {
      'id': category.id.value,
      'name': category.name,
      'icon_key': category.iconKey,
      'color_key': category.colorKey,
      'is_hidden': category.isHidden,
      'is_system': category.isSystem,
      'created_at': createdIso,
      'updated_at': updatedIso,
      'deleted_at': deletedAt?.toUtc().toIso8601String(),
    };
  }

  /// Reconstitutes a [Category] from a Firestore document [data] map.
  static Category fromFirestore(Map<String, Object?> data) {
    return Category(
      id: CategoryId(data['id']! as String),
      name: data['name']! as String,
      iconKey: data['icon_key']! as String,
      colorKey: data['color_key']! as String,
      isHidden: data['is_hidden'] as bool? ?? false,
    );
  }
}

/// Bidirectional serialization between [MonthlyIncomeOverride] entities and Firestore documents.
abstract final class FirestoreIncomeOverrideMapper {
  /// Converts [override] into a Firestore JSON map.
  static Map<String, Object?> toFirestore(
    MonthlyIncomeOverride override, {
    required DateTime now,
    DateTime? deletedAt,
  }) {
    return {
      'id': override.id.value,
      'year': override.yearMonth.year,
      'month': override.yearMonth.month,
      'amount_minor_units': override.amount.minorUnits,
      'currency_code': override.amount.currency.code,
      'notes': override.notes,
      'created_at': override.createdAt.toUtc().toIso8601String(),
      'updated_at': override.updatedAt.toUtc().toIso8601String(),
      'deleted_at': deletedAt?.toUtc().toIso8601String(),
    };
  }

  /// Reconstitutes a [MonthlyIncomeOverride] from a Firestore document [data] map.
  static MonthlyIncomeOverride fromFirestore(Map<String, Object?> data) {
    final currency = Currency.fromCode(data['currency_code'] as String? ?? 'EUR');
    final amount = Money.fromCents(data['amount_minor_units'] as int? ?? 0, currency);
    final year = data['year']! as int;
    final month = data['month']! as int;

    return MonthlyIncomeOverride.fromTrusted(
      id: IncomeOverrideId(data['id']! as String),
      yearMonth: YearMonth(year, month),
      amount: amount,
      notes: data['notes'] as String?,
      createdAt: DateTime.parse(data['created_at']! as String),
      updatedAt: DateTime.parse(data['updated_at']! as String),
    );
  }
}
