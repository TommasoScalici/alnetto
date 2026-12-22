import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Top header bar for `ProfileBottomSheet` with title and close button.
class ProfileSheetHeader extends StatelessWidget {
  /// Creates a [ProfileSheetHeader].
  const ProfileSheetHeader({required this.onClose, super.key});

  /// Callback invoked when the close icon button is tapped.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              l10n.profileTitle,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: l10n.commonClose,
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}
