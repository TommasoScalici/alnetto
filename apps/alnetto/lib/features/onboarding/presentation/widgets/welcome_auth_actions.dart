import 'dart:math' as math;

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';

/// Actions section providing Google SSO and offline guest login options.
class WelcomeAuthActions extends StatelessWidget {
  /// Creates a [WelcomeAuthActions] instance.
  const WelcomeAuthActions({required this.onGuestSignIn, this.onGoogleSignIn, super.key});

  /// Callback triggered when the user chooses to continue as a guest.
  final VoidCallback onGuestSignIn;

  /// Callback triggered for Google Identity SSO.
  ///
  /// TODO(auth): Connect with Google Sign-In SDK and backend cloud sync.
  final VoidCallback? onGoogleSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Google Identity SSO Button
        SizedBox(
          height: 52,
          child: OutlinedButton(
            onPressed:
                onGoogleSignIn ??
                () {
                  // TODO(auth): Implement Google Identity SSO sync with cloud backend.
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.welcomeGoogleSignInAction),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
            style: OutlinedButton.styleFrom(
              backgroundColor: context.colors.surfaceContainerLowest,
              foregroundColor: context.colors.onSurface,
              side: BorderSide(color: context.colors.outlineVariant.withValues(alpha: 0.6)),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(AppRadii.radiusFull),
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const _GoogleGLogo(),
                const SizedBox(width: AppSpacing.md),
                Text(
                  l10n.welcomeGoogleSignInAction,
                  style: context.text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: context.colors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // MD3 Divider with "oppure" label
        Row(
          children: [
            Expanded(child: Divider(color: context.colors.outlineVariant.withValues(alpha: 0.5))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text(
                l10n.welcomeOrDivider.toUpperCase(),
                style: context.text.labelMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            Expanded(child: Divider(color: context.colors.outlineVariant.withValues(alpha: 0.5))),
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        // Guest / Offline Mode Tonal Button
        SizedBox(
          height: 52,
          child: FilledButton.tonal(
            onPressed: onGuestSignIn,
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.secondaryContainer,
              foregroundColor: context.colors.onSecondaryContainer,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(AppRadii.radiusFull),
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.person_outline_rounded, size: 22),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  l10n.welcomeGuestAction,
                  style: context.text.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: context.colors.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),

        // Local storage indicator footnote
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.smartphone_rounded, size: 14, color: context.colors.onSurfaceVariant),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                l10n.welcomeGuestFootnote,
                style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GoogleGLogo extends StatelessWidget {
  const _GoogleGLogo();

  static const double _size = 20;

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(size: Size(_size, _size), painter: _GoogleGLogoPainter());
  }
}

class _GoogleGLogoPainter extends CustomPainter {
  const _GoogleGLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final strokeWidth = size.width * 0.22;
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt
      ..color = const Color(0xFFEA4335);

    // Red (Top)
    canvas.drawArc(rect, -math.pi * 0.75, math.pi * 0.5, false, paint);

    // Blue (Right & horizontal bar)
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -math.pi * 0.25, math.pi * 0.35, false, paint);

    // Green (Bottom)
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, math.pi * 0.10, math.pi * 0.5, false, paint);

    // Yellow (Left)
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, math.pi * 0.60, math.pi * 0.65, false, paint);

    // Horizontal bar of "G"
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    final barRect = Rect.fromLTRB(
      center.dx - strokeWidth * 0.2,
      center.dy - strokeWidth / 2,
      center.dx + radius + strokeWidth / 2,
      center.dy + strokeWidth / 2,
    );
    canvas.drawRect(barRect, barPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
