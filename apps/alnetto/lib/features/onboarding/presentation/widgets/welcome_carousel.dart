import 'dart:async';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_feature_card.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Interactive carousel displaying key application features and value propositions.
class WelcomeCarousel extends StatefulWidget {
  /// Creates a [WelcomeCarousel] instance.
  const WelcomeCarousel({super.key});

  @override
  State<WelcomeCarousel> createState() => _WelcomeCarouselState();
}

class _WelcomeCarouselState extends State<WelcomeCarousel> {
  late final PageController _pageController;
  Timer? _autoScrollTimer;
  int _currentIndex = 0;
  bool _autoScrollSuspended = false;

  static const Duration _autoScrollInterval = Duration(seconds: 4);

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.88);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shouldSuspend =
        MediaQuery.accessibleNavigationOf(context) || MediaQuery.disableAnimationsOf(context);
    if (shouldSuspend) {
      _autoScrollSuspended = true;
      _pauseAutoScroll();
    } else {
      _autoScrollSuspended = false;
      if (_autoScrollTimer == null) {
        _startAutoScroll();
      }
    }
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoScroll() {
    if (_autoScrollSuspended) return;
    _autoScrollTimer?.cancel();
    _autoScrollTimer = Timer.periodic(_autoScrollInterval, (_) {
      if (!mounted || !_pageController.hasClients || _autoScrollSuspended) return;
      final nextIndex = (_currentIndex + 1) % 5;
      _goToPage(nextIndex, 5);
    });
  }

  void _pauseAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;
  }

  void _goToPage(int page, int totalPages) {
    final target = page.clamp(0, totalPages - 1);
    if (!_pageController.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pageController.jumpToPage(target);
      return;
    }
    _pageController.animateToPage(target, duration: AppMotion.medium2, curve: AppMotion.standard);
  }

  List<WelcomeFeatureItem> _getItems(BuildContext context) {
    final l10n = context.l10n;
    return [
      WelcomeFeatureItem(
        icon: Icons.account_balance_wallet_outlined,
        category: l10n.welcomeFeature1Category,
        title: l10n.welcomeFeature1Title,
        description: l10n.welcomeFeature1Description,
        tint: WelcomeFeatureTint.safe,
      ),
      WelcomeFeatureItem(
        icon: Icons.receipt_long_outlined,
        category: l10n.welcomeFeature2Category,
        title: l10n.welcomeFeature2Title,
        description: l10n.welcomeFeature2Description,
        tint: WelcomeFeatureTint.primary,
      ),
      WelcomeFeatureItem(
        icon: Icons.calendar_month_outlined,
        category: l10n.welcomeFeature3Category,
        title: l10n.welcomeFeature3Title,
        description: l10n.welcomeFeature3Description,
        tint: WelcomeFeatureTint.tertiary,
      ),
      WelcomeFeatureItem(
        icon: Icons.notifications_active_outlined,
        category: l10n.welcomeFeature4Category,
        title: l10n.welcomeFeature4Title,
        description: l10n.welcomeFeature4Description,
        tint: WelcomeFeatureTint.warning,
      ),
      WelcomeFeatureItem(
        icon: Icons.shield_outlined,
        category: l10n.welcomeFeature5Category,
        title: l10n.welcomeFeature5Title,
        description: l10n.welcomeFeature5Description,
        tint: WelcomeFeatureTint.secondary,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = _getItems(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final carouselHeight = (AppSpacing.welcomeCarouselHeight * textScale).clamp(
      AppSpacing.welcomeCarouselHeight,
      260.0,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Row(
            children: [
              Icon(Icons.stars_rounded, size: AppSpacing.iconMd, color: context.colors.primary),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  l10n.welcomeKeyFeaturesTitle,
                  style: context.text.titleSmall?.copyWith(
                    color: context.colors.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                iconSize: AppSpacing.iconSm,
                tooltip: l10n.welcomePrevSlideTooltip,
                onPressed: _currentIndex > 0
                    ? () {
                        _pauseAutoScroll();
                        _goToPage(_currentIndex - 1, items.length);
                        _startAutoScroll();
                      }
                    : null,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              IconButton(
                iconSize: AppSpacing.iconSm,
                tooltip: l10n.welcomeNextSlideTooltip,
                onPressed: _currentIndex < items.length - 1
                    ? () {
                        _pauseAutoScroll();
                        _goToPage(_currentIndex + 1, items.length);
                        _startAutoScroll();
                      }
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        SizedBox(
          height: carouselHeight,
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollStartNotification && notification.dragDetails != null) {
                _pauseAutoScroll();
              } else if (notification is ScrollEndNotification) {
                _startAutoScroll();
              }
              return false;
            },
            child: PageView.builder(
              controller: _pageController,
              itemCount: items.length,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (context, index) {
                final item = items[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  child: WelcomeFeatureCard(item: item),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(items.length, (index) {
            final isSelected = index == _currentIndex;
            return Semantics(
              label: l10n.welcomeSlideIndicatorA11y(index + 1),
              button: true,
              selected: isSelected,
              excludeSemantics: true,
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () {
                    _pauseAutoScroll();
                    _goToPage(index, items.length);
                    _startAutoScroll();
                  },
                  child: SizedBox(
                    width: AppSpacing.minTouchTarget,
                    height: AppSpacing.minTouchTarget,
                    child: Center(
                      child: AnimatedContainer(
                        duration: disableAnimations ? Duration.zero : AppMotion.short4,
                        curve: AppMotion.standard,
                        width: isSelected ? AppSpacing.xl : AppSpacing.sm,
                        height: AppSpacing.sm,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? context.colors.primary
                              : context.colors.outlineVariant,
                          borderRadius: const BorderRadius.all(AppRadii.radiusFull),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
