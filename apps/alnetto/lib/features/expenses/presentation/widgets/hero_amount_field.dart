import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 hero input container for the expense monetary amount with quick presets.
class HeroAmountField extends StatelessWidget {
  /// Creates a [HeroAmountField].
  const HeroAmountField({
    required this.controller,
    required this.onChanged,
    required this.onPresetSelected,
    this.currency = Currency.eur,
    this.label,
    this.errorText,
    this.focusNode,
    super.key,
  });

  /// The text editing controller driving the amount string.
  final TextEditingController controller;

  /// The currency associated with this amount input.
  final Currency currency;

  /// Callback when user types in the amount field.
  final ValueChanged<String> onChanged;

  /// Callback when a quick preset chip is tapped.
  final ValueChanged<String> onPresetSelected;

  /// Optional custom label overriding the default label.
  final String? label;

  /// Optional validation error text.
  final String? errorText;

  /// Optional focus node for programmatic validation focus.
  final FocusNode? focusNode;

  static const List<int> _presetMinorUnits = [999, 1999, 2990, 4900, 9900, 14900];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;
    final effectiveLocale = Localizations.maybeLocaleOf(context)?.toLanguageTag();
    final hasError = errorText != null && errorText!.isNotEmpty;
    final effectiveLabel = label ?? l10n.expenseFormAmountLabel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: const BorderRadius.all(AppRadii.radiusXl),
            border: Border.all(
              color: hasError
                  ? colorScheme.error
                  : colorScheme.outlineVariant.withValues(alpha: AppOpacity.cardBorder),
              width: hasError ? AppSpacing.borderThick : AppSpacing.borderThin,
            ),
          ),
          child: Column(
            children: [
              Text(
                effectiveLabel,
                style: textTheme.labelMedium?.copyWith(
                  color: hasError ? colorScheme.error : colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    currency.symbol,
                    style: textTheme.headlineLarge?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: IntrinsicWidth(
                      child: Semantics(
                        label: '$effectiveLabel (${currency.code})',
                        child: TextField(
                          key: const Key('expense_form_amount_text_field'),
                          controller: controller,
                          focusNode: focusNode,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          textAlign: TextAlign.center,
                          maxLength: 10,
                          maxLengthEnforcement: MaxLengthEnforcement.enforced,
                          inputFormatters: [CurrencyFormatter.amountInputFormatter],
                          style: textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedErrorBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            filled: false,
                            isDense: true,
                            counterText: '',
                            hintText: CurrencyFormatter.format(
                              Money.zero(currency),
                              locale: effectiveLocale,
                              includeSymbol: false,
                            ),
                            hintStyle: textTheme.displaySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.bold,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                              vertical: AppSpacing.xs,
                            ),
                          ),
                          onChanged: onChanged,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Semantics(
              liveRegion: true,
              child: Text(
                errorText!,
                style: textTheme.bodySmall?.copyWith(color: colorScheme.error),
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final minorUnits in _presetMinorUnits) ...[
                Builder(
                  builder: (context) {
                    final formattedPreset = CurrencyFormatter.format(
                      Money.fromCents(minorUnits, currency),
                      locale: effectiveLocale,
                      includeSymbol: false,
                    );
                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: ActionChip(
                        label: Text('${currency.symbol} $formattedPreset'),
                        labelStyle: textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                        backgroundColor: theme.brightness == Brightness.dark
                            ? colorScheme.surfaceContainer
                            : colorScheme.surfaceContainerLow,
                        side: BorderSide(
                          color: colorScheme.outlineVariant.withValues(
                            alpha: AppOpacity.cardBorder,
                          ),
                        ),
                        onPressed: () {
                          controller.text = formattedPreset;
                          onPresetSelected(formattedPreset);
                        },
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
