import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Formats a [YearMonth] into a localized Month and Year string.
String formatYearMonthLabel(YearMonth ym, String locale) {
  const monthsIt = [
    'Gennaio',
    'Febbraio',
    'Marzo',
    'Aprile',
    'Maggio',
    'Giugno',
    'Luglio',
    'Agosto',
    'Settembre',
    'Ottobre',
    'Novembre',
    'Dicembre',
  ];
  const monthsEn = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  final list = locale.startsWith('it') ? monthsIt : monthsEn;
  return '${list[ym.month - 1]} ${ym.year}';
}

/// Information badge indicating the user's current baseline salary.
class BaseSalaryInfoBadge extends StatelessWidget {
  /// Creates a [BaseSalaryInfoBadge].
  const BaseSalaryInfoBadge({required this.baseIncome, required this.locale, super.key});

  /// Base monthly salary or null if unconfigured.
  final Money? baseIncome;

  /// Current locale code.
  final String locale;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    final infoText = baseIncome != null
        ? l10n.incomeOverrideBaseInfo(CurrencyFormatter.format(baseIncome!, locale: locale))
        : l10n.incomeOverrideNoBaseInfo;

    return Container(
      padding: AppSpacing.insetsSm,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: AppOpacity.cardBorder),
        borderRadius: const BorderRadius.all(AppRadii.radiusMd),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: AppSpacing.iconSm, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              infoText,
              style: textTheme.labelMedium?.tabular.copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// Validation status for monthly income override input.
enum AmountValidationStatus { empty, valid, invalid, tooHigh }

/// Evaluates raw monthly income override inputs into validation state and savability.
({bool isValid, AmountValidationStatus status}) evaluateMonthlyIncomeOverrideAmount({
  required String rawAmount,
  required String rawNotes,
  required Currency activeCurrency,
  required String locale,
  required Money? baseIncome,
  required MonthlyIncomeOverride? currentOverride,
}) {
  final trimmed = rawAmount.trim();
  if (trimmed.isEmpty) {
    return (isValid: false, status: AmountValidationStatus.empty);
  }

  final parsed = CurrencyFormatter.tryParse(trimmed, currency: activeCurrency, locale: locale);
  if (parsed == null || parsed.isNegative) {
    return (isValid: false, status: AmountValidationStatus.invalid);
  }
  if (parsed.minorUnits > Money.maxAllowedMinorUnits) {
    return (isValid: false, status: AmountValidationStatus.tooHigh);
  }

  final trimmedNotes = rawNotes.trim();
  final effectiveNotes = trimmedNotes.isNotEmpty ? trimmedNotes : null;
  final equalsBaseIncome = baseIncome != null && parsed == baseIncome;
  final unchangedOverride =
      currentOverride != null &&
      parsed == currentOverride.amount &&
      effectiveNotes == currentOverride.notes;

  return (isValid: !equalsBaseIncome && !unchangedOverride, status: AmountValidationStatus.valid);
}

/// Bottom action buttons for the monthly income override sheet.
class MonthlyIncomeOverrideActions extends StatelessWidget {
  /// Creates a [MonthlyIncomeOverrideActions].
  const MonthlyIncomeOverrideActions({
    required this.isValid,
    required this.hasCurrentOverride,
    required this.onSubmit,
    required this.onResetToBase,
    super.key,
  });

  /// Whether the current input is valid and savable.
  final bool isValid;

  /// Whether an existing override is present for the month.
  final bool hasCurrentOverride;

  /// Callback when submitting the override.
  final VoidCallback onSubmit;

  /// Callback when resetting to base salary.
  final VoidCallback? onResetToBase;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: isValid ? onSubmit : null,
          child: Text(l10n.incomeOverrideSaveAction),
        ),
        if (hasCurrentOverride && onResetToBase != null) ...[
          const SizedBox(height: AppSpacing.xs),
          OutlinedButton(
            onPressed: () {
              onResetToBase!();
              Navigator.of(context).pop();
            },
            child: Text(l10n.incomeOverrideResetAction),
          ),
        ],
        const SizedBox(height: AppSpacing.xxs),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
      ],
    );
  }
}
