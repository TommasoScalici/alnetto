import 'package:alnetto_design_system/src/theme/app_theme_extensions.dart';
import 'package:alnetto_design_system/src/tokens/app_radii.dart';
import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:alnetto_design_system/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Section showcasing Material 3 surface containers and semantic financial colors.
class ShowcaseColorsSection extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final semantic = context.semantic;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tonal Surfaces (M3)', style: context.text.titleMedium),
        AppSpacing.gapVSm,
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _ColorChip(label: 'Lowest', color: colors.surfaceContainerLowest),
            _ColorChip(label: 'Low', color: colors.surfaceContainerLow),
            _ColorChip(label: 'Container', color: colors.surfaceContainer),
            _ColorChip(label: 'High', color: colors.surfaceContainerHigh),
            _ColorChip(label: 'Highest', color: colors.surfaceContainerHighest),
          ],
        ),
        AppSpacing.gapVLg,
        Text('Financial Status & Flows', style: context.text.titleMedium),
        AppSpacing.gapVSm,
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _Badge(
              label: 'Safe (Entrate)',
              color: semantic.budgetSafeContainer,
              onColor: semantic.onBudgetSafeContainer,
            ),
            _Badge(
              label: 'Warning (Limite)',
              color: semantic.budgetWarningContainer,
              onColor: semantic.onBudgetWarningContainer,
            ),
            _Badge(
              label: 'Over (Uscite)',
              color: semantic.budgetOverContainer,
              onColor: semantic.onBudgetOverContainer,
            ),
          ],
        ),
        AppSpacing.gapVLg,
        Text('Category Tonals', style: context.text.titleMedium),
        AppSpacing.gapVSm,
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            _Badge(
              label: 'Emerald',
              color: semantic.categoryEmeraldContainer,
              onColor: semantic.categoryEmerald,
            ),
            _Badge(
              label: 'Indigo',
              color: semantic.categoryIndigoContainer,
              onColor: semantic.categoryIndigo,
            ),
            _Badge(
              label: 'Amber',
              color: semantic.categoryAmberContainer,
              onColor: semantic.categoryAmber,
            ),
            _Badge(
              label: 'Cyan',
              color: semantic.categoryCyanContainer,
              onColor: semantic.categoryCyan,
            ),
            _Badge(
              label: 'Blue',
              color: semantic.categoryBlueContainer,
              onColor: semantic.categoryBlue,
            ),
            _Badge(
              label: 'Rose',
              color: semantic.categoryRoseContainer,
              onColor: semantic.categoryRose,
            ),
            _Badge(
              label: 'Purple',
              color: semantic.categoryPurpleContainer,
              onColor: semantic.categoryPurple,
            ),
            _Badge(
              label: 'Teal',
              color: semantic.categoryTealContainer,
              onColor: semantic.categoryTeal,
            ),
          ],
        ),
      ],
    );
  }
}

/// Section showcasing Plus Jakarta Sans typography and tabular figures.
class ShowcaseTypographySection extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = context.text;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Typography Scale', style: textTheme.titleMedium),
        AppSpacing.gapVSm,
        Text('Display Small', style: textTheme.displaySmall),
        Text('Headline Small', style: textTheme.headlineSmall),
        Text('Title Large', style: textTheme.titleLarge),
        Text('Body Medium (Standard reading text)', style: textTheme.bodyMedium),
        Text('Label Small (Captions & Tags)', style: textTheme.labelSmall),
        AppSpacing.gapVLg,
        Text('Tabular Numeric Alignment', style: textTheme.titleMedium),
        AppSpacing.gapVSm,
        Card(
          child: Padding(
            padding: AppSpacing.insetsCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('1.250,00 €', style: textTheme.titleLarge?.tabular),
                Text('   89,90 €', style: textTheme.titleLarge?.tabular),
                Text('4.500,00 €', style: textTheme.titleLarge?.tabular),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Section showcasing core themed Material 3 interactive components.
class ShowcaseComponentsSection extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Interactive Components (WCAG AA)', style: context.text.titleMedium),
        AppSpacing.gapVSm,
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton(onPressed: () {}, child: const Text('Filled')),
            ElevatedButton(onPressed: () {}, child: const Text('Elevated')),
            OutlinedButton(onPressed: () {}, child: const Text('Outlined')),
            TextButton(onPressed: () {}, child: const Text('Text')),
          ],
        ),
        AppSpacing.gapVLg,
        const TextField(
          decoration: InputDecoration(
            labelText: 'Importo Spesa',
            hintText: '0,00 €',
            prefixIcon: Icon(Icons.euro),
          ),
        ),
      ],
    );
  }
}

class _ColorChip extends StatelessWidget {
  const new({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppRadii.brSm,
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Text(label, style: context.text.labelSmall),
    );
  }
}

class _Badge extends StatelessWidget {
  const new({required this.label, required this.color, required this.onColor});

  final String label;
  final Color color;
  final Color onColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(color: color, borderRadius: AppRadii.brFull),
      child: Text(
        label,
        style: context.text.labelSmall?.copyWith(color: onColor, fontWeight: FontWeight.w600),
      ),
    );
  }
}
