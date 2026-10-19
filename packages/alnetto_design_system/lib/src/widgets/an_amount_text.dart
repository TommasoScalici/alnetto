import 'package:alnetto_design_system/src/formatters/currency_formatter.dart';
import 'package:alnetto_design_system/src/theme/app_theme_extensions.dart';
import 'package:alnetto_design_system/src/tokens/app_typography.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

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

    final effectiveSemantics =
        semanticsLabel ??
        CurrencyFormatter.formatSemantics(amount, locale: locale, unitSuffix: suffixLabel);

    final Widget content;
    if (emphasizeIntegerPart) {
      content = _buildEmphasized(context, baseStyle);
    } else {
      content = _buildStandard(context, baseStyle);
    }

    return Semantics(label: effectiveSemantics, excludeSemantics: true, child: content);
  }

  Widget _buildStandard(BuildContext context, TextStyle? baseStyle) {
    final formatted = CurrencyFormatter.format(
      amount,
      locale: locale,
      includeSymbol: includeSymbol,
      compact: compact,
    );

    final effectiveStyle = baseStyle?.tabular;

    if (suffixLabel == null || suffixLabel!.trim().isEmpty) {
      return Text(
        formatted,
        style: effectiveStyle,
        textAlign: textAlign,
        overflow: overflow,
        maxLines: maxLines,
      );
    }

    final suffixStyle = baseStyle?.copyWith(color: context.colors.onSurfaceVariant);

    return Text.rich(
      TextSpan(
        style: effectiveStyle,
        children: [
          TextSpan(text: formatted),
          TextSpan(text: ' $suffixLabel', style: suffixStyle),
        ],
      ),
      textAlign: textAlign,
      overflow: overflow,
      maxLines: maxLines,
    );
  }

  Widget _buildEmphasized(BuildContext context, TextStyle? baseStyle) {
    final parts = CurrencyFormatter.splitParts(
      amount,
      locale: locale,
      includeSymbol: includeSymbol,
    );

    final integerStyle = baseStyle?.copyWith(fontWeight: FontWeight.w700).tabular;

    final baseFontSize = baseStyle?.fontSize ?? 28;
    final decimalFontSize = baseFontSize * 0.62;

    final decimalStyle = baseStyle
        ?.copyWith(
          fontSize: decimalFontSize,
          fontWeight: FontWeight.w500,
          color: color ?? context.colors.onSurfaceVariant,
        )
        .tabular;

    final spans = <InlineSpan>[];

    if (parts.prefix.isNotEmpty) {
      spans.add(TextSpan(text: parts.prefix, style: integerStyle));
    }

    spans.add(TextSpan(text: parts.integerPart, style: integerStyle));

    if (parts.decimalPart != null) {
      spans.add(TextSpan(text: parts.decimalPart, style: decimalStyle));
    }

    if (parts.suffix.isNotEmpty) {
      spans.add(TextSpan(text: parts.suffix, style: integerStyle));
    }

    if (suffixLabel != null && suffixLabel!.trim().isNotEmpty) {
      final labelStyle = baseStyle?.copyWith(
        fontSize: decimalFontSize,
        fontWeight: FontWeight.w400,
        color: context.colors.onSurfaceVariant,
      );
      spans.add(TextSpan(text: ' $suffixLabel', style: labelStyle));
    }

    return Text.rich(
      TextSpan(children: spans),
      textAlign: textAlign,
      overflow: overflow,
      maxLines: maxLines,
    );
  }
}
