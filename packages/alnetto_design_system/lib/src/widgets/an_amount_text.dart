import 'package:alnetto_design_system/src/formatters/currency_formatter.dart';
import 'package:alnetto_design_system/src/theme/app_theme_extensions.dart';
import 'package:alnetto_design_system/src/tokens/app_typography.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Standardized Material 3 presentation widget for monetary amounts.
///
/// Features:
/// - Enforces [FontFeature.tabularFigures] on all numeric amounts.
/// - Supports standard inline presentation or hero card emphasis
///   ([emphasizeIntegerPart]).
/// - Encapsulates full WCAG AA screen-reader semantics via [Semantics].
/// - Pure leaf widget receiving data through parameters.
class AnAmountText extends StatelessWidget {
  /// Creates an [AnAmountText] from a domain [Money] value.
  const new({
    required this.amount,
    super.key,
    this.style,
    this.color,
    this.emphasizeIntegerPart = false,
    this.suffixLabel,
    this.semanticsLabel,
    this.locale,
    this.includeSymbol = true,
    this.compact = false,
    this.textAlign,
    this.overflow,
    this.maxLines,
  });

  /// Creates an [AnAmountText] directly from integer minor units (cents).
  new cents(
    int minorUnits, {
    super.key,
    Currency currency = Currency.eur,
    this.style,
    this.color,
    this.emphasizeIntegerPart = false,
    this.suffixLabel,
    this.semanticsLabel,
    this.locale,
    this.includeSymbol = true,
    this.compact = false,
    this.textAlign,
    this.overflow,
    this.maxLines,
  }) : amount = Money.fromCents(minorUnits, currency);

  /// The monetary amount to display.
  final Money amount;

  /// Optional base text style.
  ///
  /// Defaults to [TextTheme.headlineMedium] when [emphasizeIntegerPart] is `true`,
  /// or [TextTheme.bodyLarge] otherwise.
  final TextStyle? style;

  /// Optional text color overriding the style's color.
  final Color? color;

  /// Whether to visually distinguish integer and fractional parts
  /// (e.g. hero card style: prominent bold integer part with smaller,
  /// dimmed decimal fraction).
  final bool emphasizeIntegerPart;

  /// Optional trailing label (e.g. '/ mese' or '/ anno').
  final String? suffixLabel;

  /// Explicit accessibility label for screen readers.
  ///
  /// Defaults to a localized, natural language description
  /// (e.g. '1.485,50 euro al mese').
  final String? semanticsLabel;

  /// Optional locale tag (e.g. 'it' or 'en_US').
  final String? locale;

  /// Whether to include the currency symbol.
  final bool includeSymbol;

  /// Whether to use compact abbreviation for large amounts.
  final bool compact;

  /// How the text should be aligned horizontally.
  final TextAlign? textAlign;

  /// How visual overflow should be handled.
  final TextOverflow? overflow;

  /// An optional maximum number of lines for the text to span.
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final textTheme = context.text;
    final defaultStyle = emphasizeIntegerPart ? textTheme.headlineMedium : textTheme.bodyLarge;
    final baseStyle = (style ?? defaultStyle)?.copyWith(
      color: color ?? style?.color ?? context.colors.onSurface,
    );
    final effectiveLocale = locale ?? Localizations.maybeLocaleOf(context)?.toLanguageTag();

    final effectiveSemantics =
        semanticsLabel ??
        CurrencyFormatter.formatSemantics(amount, locale: effectiveLocale, unitSuffix: suffixLabel);

    final content = emphasizeIntegerPart
        ? _EmphasizedAmountText(
            parent: this,
            baseStyle: baseStyle,
            effectiveLocale: effectiveLocale,
          )
        : _StandardAmountText(parent: this, baseStyle: baseStyle, effectiveLocale: effectiveLocale);

    return Semantics(label: effectiveSemantics, excludeSemantics: true, child: content);
  }
}

class _StandardAmountText extends StatelessWidget {
  const new({required this.parent, required this.baseStyle, required this.effectiveLocale});

  final AnAmountText parent;
  final TextStyle? baseStyle;
  final String? effectiveLocale;

  @override
  Widget build(BuildContext context) {
    final formatted = CurrencyFormatter.format(
      parent.amount,
      locale: effectiveLocale,
      includeSymbol: parent.includeSymbol,
      compact: parent.compact,
    );
    final effectiveStyle = baseStyle?.tabular;

    if (parent.suffixLabel == null || parent.suffixLabel!.trim().isEmpty) {
      return Text(
        formatted,
        style: effectiveStyle,
        textAlign: parent.textAlign,
        overflow: parent.overflow,
        maxLines: parent.maxLines,
      );
    }

    final suffixStyle = baseStyle?.copyWith(color: context.colors.onSurfaceVariant);

    return Text.rich(
      TextSpan(
        style: effectiveStyle,
        children: [
          TextSpan(text: formatted),
          TextSpan(text: ' ${parent.suffixLabel}', style: suffixStyle),
        ],
      ),
      textAlign: parent.textAlign,
      overflow: parent.overflow,
      maxLines: parent.maxLines,
    );
  }
}

class _EmphasizedAmountText extends StatelessWidget {
  const new({required this.parent, required this.baseStyle, required this.effectiveLocale});

  final AnAmountText parent;
  final TextStyle? baseStyle;
  final String? effectiveLocale;

  @override
  Widget build(BuildContext context) {
    final parts = CurrencyFormatter.splitParts(
      parent.amount,
      locale: effectiveLocale,
      includeSymbol: parent.includeSymbol,
    );

    final integerStyle = baseStyle?.copyWith(fontWeight: FontWeight.w700).tabular;
    final baseFontSize = baseStyle?.fontSize ?? AppTypography.headlineMedium.fontSize!;
    final decimalFontSize = baseFontSize * AppTypography.emphasizedDecimalScale;

    final decimalStyle = baseStyle
        ?.copyWith(
          fontSize: decimalFontSize,
          fontWeight: FontWeight.w500,
          color: parent.color ?? context.colors.onSurfaceVariant,
        )
        .tabular;

    final spans = <InlineSpan>[
      if (parts.prefix.isNotEmpty) TextSpan(text: parts.prefix, style: integerStyle),
      TextSpan(text: parts.integerPart, style: integerStyle),
      if (parts.decimalPart != null) TextSpan(text: parts.decimalPart, style: decimalStyle),
      if (parts.suffix.isNotEmpty) TextSpan(text: parts.suffix, style: integerStyle),
      if (parent.suffixLabel != null && parent.suffixLabel!.trim().isNotEmpty)
        TextSpan(
          text: ' ${parent.suffixLabel}',
          style: baseStyle?.copyWith(
            fontSize: decimalFontSize,
            fontWeight: FontWeight.w400,
            color: context.colors.onSurfaceVariant,
          ),
        ),
    ];

    return Text.rich(
      TextSpan(children: spans),
      textAlign: parent.textAlign,
      overflow: parent.overflow,
      maxLines: parent.maxLines,
    );
  }
}
