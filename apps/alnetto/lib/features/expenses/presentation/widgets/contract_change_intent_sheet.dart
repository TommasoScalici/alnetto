import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Modal bottom sheet presenting the user with contract succession vs in-place correction options.
class ContractChangeIntentSheet extends StatelessWidget {
  /// Creates a [ContractChangeIntentSheet].
  const ContractChangeIntentSheet({super.key});

  /// Displays the modal sheet and returns the selected [ContractChangeIntent].
  static Future<ContractChangeIntent?> show(BuildContext context) {
    return showModalBottomSheet<ContractChangeIntent>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => const ContractChangeIntentSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;

    return SingleChildScrollView(
      child: Padding(
        padding: AppSpacing.insetsDialog,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: AppSpacing.badgeLg,
                  height: AppSpacing.badgeLg,
                  decoration: BoxDecoration(color: c.primaryContainer, shape: BoxShape.circle),
                  child: Icon(
                    Icons.history_edu_rounded,
                    color: c.onPrimaryContainer,
                    size: AppSpacing.iconMd,
                  ),
                ),
                AppSpacing.gapHMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.contractChangeSheetTitle,
                        style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      AppSpacing.gapVXs,
                      Text(
                        l10n.contractChangeSheetSubtitle,
                        style: context.text.bodySmall?.copyWith(color: c.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            AppSpacing.gapVLg,
            _OptionCard(
              icon: Icons.trending_up_rounded,
              title: l10n.contractChangeNewRateTitle,
              subtitle: l10n.contractChangeNewRateSubtitle,
              isRecommended: true,
              onTap: () => Navigator.of(context).pop(ContractChangeIntent.newRateFromToday),
            ),
            AppSpacing.gapVMd,
            _OptionCard(
              icon: Icons.edit_note_rounded,
              title: l10n.contractChangeFixTypoTitle,
              subtitle: l10n.contractChangeFixTypoSubtitle,
              isRecommended: false,
              onTap: () => Navigator.of(context).pop(ContractChangeIntent.fixTypo),
            ),
            AppSpacing.gapVLg,
          ],
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isRecommended,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isRecommended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Card(
      elevation: 0,
      color: isRecommended ? c.primaryContainer.withValues(alpha: 0.3) : c.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.brMd,
        side: BorderSide(
          color: isRecommended ? c.primary : c.outlineVariant,
          width: isRecommended ? 1.5 : 1.0,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.brMd,
        child: Padding(
          padding: AppSpacing.insetsCard,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                color: isRecommended ? c.primary : c.onSurfaceVariant,
                size: AppSpacing.iconMd,
              ),
              AppSpacing.gapHMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.text.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isRecommended ? c.primary : c.onSurface,
                      ),
                    ),
                    AppSpacing.gapVXs,
                    Text(
                      subtitle,
                      style: context.text.bodySmall?.copyWith(color: c.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              AppSpacing.gapHSm,
              Icon(Icons.chevron_right_rounded, color: c.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
