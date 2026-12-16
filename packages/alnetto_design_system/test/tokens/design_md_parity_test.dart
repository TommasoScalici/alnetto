import 'dart:io';

import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_design_system/src/tokens/app_color_schemes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

File _resolveDesignMdFile() {
  var dir = Directory.current.absolute;
  while (true) {
    final candidate = File('${dir.path}${Platform.pathSeparator}DESIGN.md');
    if (candidate.existsSync()) {
      return candidate;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) {
      throw StateError('Unable to locate root DESIGN.md from ${Directory.current.path}');
    }
    dir = parent;
  }
}

String _hexOf(Color color) {
  final rgb = color.toARGB32() & 0x00FFFFFF;
  return '#${rgb.toRadixString(16).toUpperCase().padLeft(6, '0')}';
}

List<List<String>> _parseTableUnderHeading(String content, String heading) {
  final lines = content.split(RegExp(r'\r?\n'));
  final startIndex = lines.indexWhere((line) => line.trim() == heading);
  if (startIndex == -1) {
    throw StateError('Heading not found in DESIGN.md: $heading');
  }

  final rows = <List<String>>[];
  var inTable = false;

  for (var i = startIndex + 1; i < lines.length; i++) {
    final line = lines[i].trim();
    if (line.startsWith('## ') || line.startsWith('### ')) {
      break;
    }
    if (!line.startsWith('|')) {
      if (inTable) {
        break;
      }
      continue;
    }
    inTable = true;
    final cells = line
        .split('|')
        .skip(1)
        .take(line.split('|').length - 2)
        .map((cell) => cell.trim().replaceAll('`', ''))
        .toList();
    rows.add(cells);
  }

  // Drop header row and markdown separator row (`| :--- | ...`).
  if (rows.length < 2) {
    throw StateError('Markdown table under "$heading" is missing rows.');
  }
  return rows.sublist(2);
}

Map<String, ({Color light, Color dark})> _expectedSchemePairs() {
  const light = AppColorSchemes.light;
  const dark = AppColorSchemes.dark;
  return {
    'primary': (light: light.primary, dark: dark.primary),
    'onPrimary': (light: light.onPrimary, dark: dark.onPrimary),
    'primaryContainer': (light: light.primaryContainer, dark: dark.primaryContainer),
    'onPrimaryContainer': (light: light.onPrimaryContainer, dark: dark.onPrimaryContainer),
    'inversePrimary': (light: light.inversePrimary, dark: dark.inversePrimary),
    'secondary': (light: light.secondary, dark: dark.secondary),
    'onSecondary': (light: light.onSecondary, dark: dark.onSecondary),
    'secondaryContainer': (light: light.secondaryContainer, dark: dark.secondaryContainer),
    'onSecondaryContainer': (light: light.onSecondaryContainer, dark: dark.onSecondaryContainer),
    'tertiary': (light: light.tertiary, dark: dark.tertiary),
    'onTertiary': (light: light.onTertiary, dark: dark.onTertiary),
    'tertiaryContainer': (light: light.tertiaryContainer, dark: dark.tertiaryContainer),
    'onTertiaryContainer': (light: light.onTertiaryContainer, dark: dark.onTertiaryContainer),
    'error': (light: light.error, dark: dark.error),
    'onError': (light: light.onError, dark: dark.onError),
    'errorContainer': (light: light.errorContainer, dark: dark.errorContainer),
    'onErrorContainer': (light: light.onErrorContainer, dark: dark.onErrorContainer),
    'surface': (light: light.surface, dark: dark.surface),
    'onSurface': (light: light.onSurface, dark: dark.onSurface),
    'onSurfaceVariant': (light: light.onSurfaceVariant, dark: dark.onSurfaceVariant),
    'surfaceDim': (light: light.surfaceDim, dark: dark.surfaceDim),
    'surfaceBright': (light: light.surfaceBright, dark: dark.surfaceBright),
    'surfaceContainerLowest': (
      light: light.surfaceContainerLowest,
      dark: dark.surfaceContainerLowest,
    ),
    'surfaceContainerLow': (light: light.surfaceContainerLow, dark: dark.surfaceContainerLow),
    'surfaceContainer': (light: light.surfaceContainer, dark: dark.surfaceContainer),
    'surfaceContainerHigh': (light: light.surfaceContainerHigh, dark: dark.surfaceContainerHigh),
    'surfaceContainerHighest': (
      light: light.surfaceContainerHighest,
      dark: dark.surfaceContainerHighest,
    ),
    'inverseSurface': (light: light.inverseSurface, dark: dark.inverseSurface),
    'onInverseSurface': (light: light.onInverseSurface, dark: dark.onInverseSurface),
    'outline': (light: light.outline, dark: dark.outline),
    'outlineVariant': (light: light.outlineVariant, dark: dark.outlineVariant),
  };
}

Map<String, ({Color light, Color dark})> _expectedSemanticPairs() {
  const light = AppSemanticColors.light;
  const dark = AppSemanticColors.dark;
  return {
    'budgetSafe': (light: light.budgetSafe, dark: dark.budgetSafe),
    'onBudgetSafe': (light: light.onBudgetSafe, dark: dark.onBudgetSafe),
    'budgetSafeContainer': (light: light.budgetSafeContainer, dark: dark.budgetSafeContainer),
    'onBudgetSafeContainer': (light: light.onBudgetSafeContainer, dark: dark.onBudgetSafeContainer),
    'budgetWarning': (light: light.budgetWarning, dark: dark.budgetWarning),
    'onBudgetWarning': (light: light.onBudgetWarning, dark: dark.onBudgetWarning),
    'budgetWarningContainer': (
      light: light.budgetWarningContainer,
      dark: dark.budgetWarningContainer,
    ),
    'onBudgetWarningContainer': (
      light: light.onBudgetWarningContainer,
      dark: dark.onBudgetWarningContainer,
    ),
    'budgetOver': (light: light.budgetOver, dark: dark.budgetOver),
    'onBudgetOver': (light: light.onBudgetOver, dark: dark.onBudgetOver),
    'budgetOverContainer': (light: light.budgetOverContainer, dark: dark.budgetOverContainer),
    'onBudgetOverContainer': (light: light.onBudgetOverContainer, dark: dark.onBudgetOverContainer),
  };
}

Map<String, TextStyle> _expectedTypeScale() {
  const tt = AppTypography.textTheme;
  return {
    'displayLarge': tt.displayLarge!,
    'displayMedium': tt.displayMedium!,
    'displaySmall': tt.displaySmall!,
    'headlineLarge': tt.headlineLarge!,
    'headlineMedium': tt.headlineMedium!,
    'headlineSmall': tt.headlineSmall!,
    'titleLarge': tt.titleLarge!,
    'titleMedium': tt.titleMedium!,
    'titleSmall': tt.titleSmall!,
    'bodyLarge': tt.bodyLarge!,
    'bodyMedium': tt.bodyMedium!,
    'bodySmall': tt.bodySmall!,
    'labelLarge': tt.labelLarge!,
    'labelMedium': tt.labelMedium!,
    'labelSmall': tt.labelSmall!,
  };
}

void main() {
  final designMdContent = _resolveDesignMdFile().readAsStringSync();

  group('DESIGN.md deterministic token parity', () {
    test('Material 3 ColorScheme matches AppColorSchemes light and dark', () {
      final rows = _parseTableUnderHeading(designMdContent, '### Material 3 Color Scheme');
      final expected = _expectedSchemePairs();
      expect(rows.length, equals(expected.length));

      final actual = {for (final r in rows) r[0]: (light: r[1], dark: r[2])};
      expect(actual.keys.toSet(), equals(expected.keys.toSet()));

      for (final entry in expected.entries) {
        expect(actual[entry.key]?.light, equals(_hexOf(entry.value.light)), reason: entry.key);
        expect(actual[entry.key]?.dark, equals(_hexOf(entry.value.dark)), reason: entry.key);
      }
    });

    test('Semantic financial colors match AppSemanticColors light and dark', () {
      final rows = _parseTableUnderHeading(
        designMdContent,
        '### Semantic Financial Colors (Safe-to-Spend)',
      );
      final expected = _expectedSemanticPairs();
      expect(rows.length, equals(expected.length));

      final actual = {for (final r in rows) r[0]: (light: r[1], dark: r[2])};
      expect(actual.keys.toSet(), equals(expected.keys.toSet()));

      for (final entry in expected.entries) {
        expect(actual[entry.key]?.light, equals(_hexOf(entry.value.light)), reason: entry.key);
        expect(actual[entry.key]?.dark, equals(_hexOf(entry.value.dark)), reason: entry.key);
      }
    });

    test('Category tonal pairs match AppSemanticColors.categoryColors', () {
      final rows = _parseTableUnderHeading(
        designMdContent,
        '### Category Tonal Pairs (8 Pillars + Custom)',
      );
      expect(rows.length, equals(CategoryColorTone.values.length));

      final byName = {for (final tone in CategoryColorTone.values) tone.name: tone};
      final actual = {
        for (final r in rows) r[0]: (lightFg: r[2], lightBg: r[3], darkFg: r[4], darkBg: r[5]),
      };
      expect(actual.keys.toSet(), equals(byName.keys.toSet()));

      for (final entry in byName.entries) {
        final lightPair = AppSemanticColors.light.category(entry.value);
        final darkPair = AppSemanticColors.dark.category(entry.value);
        final docPair = actual[entry.key]!;
        expect(docPair.lightFg, equals(_hexOf(lightPair.foreground)), reason: entry.key);
        expect(docPair.lightBg, equals(_hexOf(lightPair.container)), reason: entry.key);
        expect(docPair.darkFg, equals(_hexOf(darkPair.foreground)), reason: entry.key);
        expect(docPair.darkBg, equals(_hexOf(darkPair.container)), reason: entry.key);
      }
    });

    test('Typography scale and constants match AppTypography', () {
      expect(designMdContent, contains('Plus Jakarta Sans'));
      expect(designMdContent, contains(AppTypography.emphasizedDecimalScale.toString()));
      expect(designMdContent, contains(AppTypography.largeTextScaleThreshold.toString()));

      final rows = _parseTableUnderHeading(designMdContent, '### Type Scale');
      final expected = _expectedTypeScale();
      expect(rows.length, equals(expected.length));

      final actual = {for (final r in rows) r[0]: r};
      expect(actual.keys.toSet(), equals(expected.keys.toSet()));

      for (final entry in expected.entries) {
        final row = actual[entry.key]!;
        final style = entry.value;
        final expectedLineHeight = ((style.fontSize ?? 0) * (style.height ?? 1)).round();
        expect(row[1], equals('${style.fontSize!.toInt()}dp'), reason: entry.key);
        expect(row[2], equals('${expectedLineHeight}dp'), reason: entry.key);
        expect(row[3], equals('${style.fontWeight!.value}'), reason: entry.key);
        expect(double.parse(row[4]), equals(style.letterSpacing), reason: entry.key);
      }
    });

    test('Opacity, Spacing, Radii, Motion, and Breakpoint tokens match code', () {
      final opacityRows = _parseTableUnderHeading(designMdContent, '### Opacity Scale');
      final expectedOpacity = {
        'disabled': AppOpacity.disabled,
        'high': AppOpacity.high,
        'subtleBorder': AppOpacity.subtleBorder,
        'cardBorder': AppOpacity.cardBorder,
        'containerTint': AppOpacity.containerTint,
        'backdrop': AppOpacity.backdrop,
        'hover': AppOpacity.hover,
      };
      expect(opacityRows.length, equals(expectedOpacity.length));
      for (final r in opacityRows) {
        expect(double.parse(r[1]), equals(expectedOpacity[r[0]]), reason: r[0]);
      }

      final spacingRows = _parseTableUnderHeading(designMdContent, '### Spacing Scale');
      final expectedSpacing = {
        'xxs': AppSpacing.xxs,
        'xs': AppSpacing.xs,
        'sm': AppSpacing.sm,
        'md': AppSpacing.md,
        'lg': AppSpacing.lg,
        'xl': AppSpacing.xl,
        'xxl': AppSpacing.xxl,
        'xxxl': AppSpacing.xxxl,
        'minTouchTarget': AppSpacing.minTouchTarget,
        'maxReadableWidth': AppSpacing.maxReadableWidth,
      };
      expect(spacingRows.length, equals(expectedSpacing.length));
      for (final r in spacingRows) {
        expect(r[1], equals('${expectedSpacing[r[0]]!.toInt()}dp'), reason: r[0]);
      }

      final radiiRows = _parseTableUnderHeading(designMdContent, '### Corner Radius Scale');
      final expectedRadii = {
        'xs': AppRadii.xs,
        'sm': AppRadii.sm,
        'md': AppRadii.md,
        'lg': AppRadii.lg,
        'xl': AppRadii.xl,
        'full': AppRadii.full,
      };
      expect(radiiRows.length, equals(expectedRadii.length));
      for (final r in radiiRows) {
        expect(r[1], equals('${expectedRadii[r[0]]!.toInt()}dp'), reason: r[0]);
      }

      final motionRows = _parseTableUnderHeading(designMdContent, '### Motion Scale');
      final expectedMotion = {
        'fast': AppMotion.fast.inMilliseconds,
        'short4': AppMotion.short4.inMilliseconds,
        'medium': AppMotion.medium.inMilliseconds,
        'medium2': AppMotion.medium2.inMilliseconds,
        'slow': AppMotion.slow.inMilliseconds,
      };
      expect(motionRows.length, equals(expectedMotion.length));
      for (final r in motionRows) {
        expect(r[1], equals('${expectedMotion[r[0]]}ms'), reason: r[0]);
      }
      expect(designMdContent, contains('easeInOutCubicEmphasized'));

      final breakpointRows = _parseTableUnderHeading(designMdContent, '### Adaptive Breakpoints');
      expect(breakpointRows.length, equals(3));
      expect(designMdContent, contains('${AppBreakpoints.mediumMinWidth.toInt()}dp'));
      expect(designMdContent, contains('${AppBreakpoints.expandedMinWidth.toInt()}dp'));
    });
  });
}
