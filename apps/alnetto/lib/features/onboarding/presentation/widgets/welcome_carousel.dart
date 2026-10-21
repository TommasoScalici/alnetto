import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/onboarding/presentation/widgets/welcome_feature_card.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';

/// Interactive carousel displaying key application features and value propositions.
class WelcomeCarousel extends StatefulWidget {
  /// Creates a [WelcomeCarousel] instance.
  const WelcomeCarousel({super.key});

  @override
  State<WelcomeCarousel> createState() => _WelcomeCarouselState();
}

class _WelcomeCarouselState extends State<WelcomeCarousel> {
  late final PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.88);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int page, int totalPages) {
    final target = page.clamp(0, totalPages - 1);
    _pageController.animateToPage(target, duration: AppMotion.short4, curve: AppMotion.standard);
  }

  List<WelcomeFeatureItem> _getItems(BuildContext context) {
    final l10n = context.l10n;
    return [
      WelcomeFeatureItem(
        icon: Icons.notifications_active_outlined,
        category: l10n.welcomeFeature1Category,
        title: l10n.welcomeFeature1Title,
        description: l10n.welcomeFeature1Description,
        isPrimary: true,
      ),
      WelcomeFeatureItem(
        icon: Icons.calendar_month_outlined,
        category: l10n.welcomeFeature2Category,
        title: l10n.welcomeFeature2Title,
        description: l10n.welcomeFeature2Description,
      ),
      WelcomeFeatureItem(
        icon: Icons.pie_chart_outline_rounded,
        category: l10n.welcomeFeature3Category,
        title: l10n.welcomeFeature3Title,
        description: l10n.welcomeFeature3Description,
      ),
      WelcomeFeatureItem(
        icon: Icons.cloud_sync_outlined,
        category: l10n.welcomeFeature4Category,
        title: l10n.welcomeFeature4Title,
        description: l10n.welcomeFeature4Description,
      ),
      WelcomeFeatureItem(
        icon: Icons.auto_awesome_outlined,
        category: l10n.welcomeFeature5Category,
        title: l10n.welcomeFeature5Title,
        description: l10n.welcomeFeature5Description,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = _getItems(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final carouselHeight = (144.0 * textScale).clamp(144.0, 260.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Row(
            children: [
              Icon(Icons.stars_rounded, size: 20, color: context.colors.primary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                l10n.welcomeKeyFeaturesTitle,
                style: context.text.titleSmall?.copyWith(
                  color: context.colors.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                iconSize: 18,
                tooltip: l10n.welcomePrevSlideTooltip,
                onPressed: _currentIndex > 0
                    ? () => _goToPage(_currentIndex - 1, items.length)
                    : null,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                iconSize: 18,
                tooltip: l10n.welcomeNextSlideTooltip,
                onPressed: _currentIndex < items.length - 1
                    ? () => _goToPage(_currentIndex + 1, items.length)
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        SizedBox(
          height: carouselHeight,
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
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(items.length, (index) {
            final isSelected = index == _currentIndex;
            return Semantics(
              label: l10n.welcomeSlideIndicatorA11y(index + 1),
              button: true,
              child: GestureDetector(
                onTap: () => _goToPage(index, items.length),
                child: AnimatedContainer(
                  duration: AppMotion.short4,
                  curve: AppMotion.standard,
                  margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                  width: isSelected ? 24 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: isSelected ? context.colors.primary : context.colors.outlineVariant,
                    borderRadius: const BorderRadius.all(AppRadii.radiusFull),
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
