import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:material_ui/material_ui.dart';

/// Intercepts back navigation when [hasUnsavedChanges] is true and asks for confirmation.
class UnsavedChangesGuard extends StatefulWidget {
  /// Creates an [UnsavedChangesGuard].
  const UnsavedChangesGuard({required this.hasUnsavedChanges, required this.child, super.key});

  /// Whether the wrapped form has unsaved edits.
  final bool hasUnsavedChanges;

  /// The protected screen subtree.
  final Widget child;

  @override
  State<UnsavedChangesGuard> createState() => _UnsavedChangesGuardState();
}

class _UnsavedChangesGuardState extends State<UnsavedChangesGuard> {
  bool _allowPop = false;

  Future<void> _onPopInvokedWithResult(bool didPop, Object? _) async {
    if (didPop) return;
    final l10n = context.l10n;
    final shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.expenseFormDiscardTitle),
        content: Text(l10n.expenseFormDiscardMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.expenseFormDiscardCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.expenseFormDiscardConfirm),
          ),
        ],
      ),
    );
    if ((shouldDiscard ?? false) && mounted) {
      setState(() => _allowPop = true);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: _allowPop || !widget.hasUnsavedChanges,
      onPopInvokedWithResult: _onPopInvokedWithResult,
      child: widget.child,
    );
  }
}
