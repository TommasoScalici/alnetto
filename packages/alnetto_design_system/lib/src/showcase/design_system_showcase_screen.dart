import 'package:alnetto_design_system/src/showcase/showcase_domain_widgets_section.dart';
import 'package:alnetto_design_system/src/showcase/showcase_sections.dart';
import 'package:alnetto_design_system/src/theme/app_theme.dart';
import 'package:alnetto_design_system/src/theme/app_theme_extensions.dart';
import 'package:alnetto_design_system/src/tokens/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Interactive showcase screen for the AlNetto Material 3 Design System.
///
/// Displays living typography scales, Material 3 tonal surfaces, financial semantics,
/// category badges, and interactive components. Provides an interactive theme toggle
/// in the [AppBar] to preview transitions between Light and Dark modes.
class DesignSystemShowcaseScreen extends StatefulWidget {
  /// Creates a new [DesignSystemShowcaseScreen].
  const new({super.key});

  @override
  State<DesignSystemShowcaseScreen> createState() => _DesignSystemShowcaseScreenState();
}

class _DesignSystemShowcaseScreenState extends State<DesignSystemShowcaseScreen> {
  ThemeMode? _overrideMode;

  @override
  Widget build(BuildContext context) {
    final systemIsDark = Theme.of(context).brightness == Brightness.dark;
    final currentIsDark = _overrideMode != null ? _overrideMode == ThemeMode.dark : systemIsDark;

    final activeTheme = currentIsDark ? AppTheme.dark : AppTheme.light;

    return Theme(
      data: activeTheme,
      child: Builder(
        builder: (themedContext) {
          final windowTier = themedContext.windowSize.name.toUpperCase();

          return Scaffold(
            appBar: AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Design System Showcase'),
                  Text(
                    'Window: $windowTier • Mode: ${currentIsDark ? "Dark" : "Light"}',
                    style: themedContext.text.labelSmall,
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'Cambia Tema',
                  icon: Icon(currentIsDark ? Icons.light_mode : Icons.dark_mode),
                  onPressed: () {
                    setState(() {
                      _overrideMode = currentIsDark ? ThemeMode.light : ThemeMode.dark;
                    });
                  },
                ),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              children: const [
                ShowcaseColorsSection(),
                Divider(height: AppSpacing.xxxl),
                ShowcaseTypographySection(),
                Divider(height: AppSpacing.xxxl),
                ShowcaseComponentsSection(),
                Divider(height: AppSpacing.xxxl),
                ShowcaseDomainWidgetsSection(),
                AppSpacing.gapVXxl,
              ],
            ),
          );
        },
      ),
    );
  }
}
