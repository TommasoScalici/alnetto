import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Shared Material 3 error view displaying a localized heading, description, and retry CTA.
class AppErrorView extends StatelessWidget {
  /// Creates an [AppErrorView].
  const AppErrorView({
    required this.onRetry,
    this.title,
    this.description,
    this.retryLabel,
    super.key,
  });

  /// Callback triggered when the user taps the retry button.
  final VoidCallback onRetry;

  /// Optional custom error title (defaults to `commonLoadErrorTitle`).
  final String? title;

  /// Optional custom error description (defaults to `commonLoadErrorDescription`).
  final String? description;

  /// Optional custom retry label (defaults to `commonRetryAction`).
  final String? retryLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final textTheme = context.text;

    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: AppSpacing.insetsXl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: AppSpacing.badgeHero,
                  height: AppSpacing.badgeHero,
                  decoration: BoxDecoration(
                    color: colors.errorContainer,
                    borderRadius: AppRadii.brFull,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.error_outline,
                    size: AppSpacing.iconHero,
                    color: colors.onErrorContainer,
                  ),
                ),
              ),
              AppSpacing.gapVLg,
              Text(
                title ?? l10n.commonLoadErrorTitle,
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              AppSpacing.gapVSm,
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSpacing.maxReadableWidth),
                child: Text(
                  description ?? l10n.commonLoadErrorDescription,
                  style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
              ),
              AppSpacing.gapVXl,
              FilledButton.tonalIcon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(retryLabel ?? l10n.commonRetryAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Displays a WCAG-compliant floating error [SnackBar] with [message].
void showAppErrorSnackBar(BuildContext context, String message) {
  final colorScheme = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message, style: TextStyle(color: colorScheme.onError)),
      behavior: SnackBarBehavior.floating,
      backgroundColor: colorScheme.error,
    ),
  );
}
