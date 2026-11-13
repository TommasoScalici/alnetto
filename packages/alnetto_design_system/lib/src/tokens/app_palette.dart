import 'dart:ui';

/// Private primitive color palette for AlNetto Design System.
///
/// This class holds raw hexadecimal color definitions derived directly from
/// the Google Stitch Material 3 design systems:
/// - *Material Tonal Dynamics* (Light mode)
/// - *Tonal Obsidian* (Dark mode)
///
/// **Architectural Boundary**: This class is private to the design system package
/// and must NEVER be exported through the public barrel file. External consumers
/// and UI widgets must strictly access colors through `Theme.of(context).colorScheme`
/// or `context.semantic`.
abstract final class AppPalette {
  // ===========================================================================
  // LIGHT THEME TOKENS (Material Tonal Dynamics)
  // ===========================================================================

  /// Primary brand tone in light mode (deep violet).
  static const Color lightPrimary = Color(0xFF4F378A);

  /// Contrast foreground on [lightPrimary].
  static const Color lightOnPrimary = Color(0xFFFFFFFF);

  /// Low-emphasis tonal container for primary elements.
  static const Color lightPrimaryContainer = Color(0xFFE9DDFF);

  /// Contrast foreground on [lightPrimaryContainer].
  static const Color lightOnPrimaryContainer = Color(0xFF22005D);

  /// High-contrast primary tone for dark surfaces in light theme.
  static const Color lightInversePrimary = Color(0xFFD0BCFF);

  /// Secondary tone for supporting elements and badges in light mode.
  static const Color lightSecondary = Color(0xFF625B71);

  /// Contrast foreground on [lightSecondary].
  static const Color lightOnSecondary = Color(0xFFFFFFFF);

  /// Secondary container for navigation pills and selected chips.
  static const Color lightSecondaryContainer = Color(0xFFE8DEF9);

  /// Contrast foreground on [lightSecondaryContainer].
  static const Color lightOnSecondaryContainer = Color(0xFF1E192B);

  /// Tertiary accent tone in light mode.
  static const Color lightTertiary = Color(0xFF633B48);

  /// Contrast foreground on [lightTertiary].
  static const Color lightOnTertiary = Color(0xFFFFFFFF);

  /// Tertiary container for accent highlights.
  static const Color lightTertiaryContainer = Color(0xFFFFD9E3);

  /// Contrast foreground on [lightTertiaryContainer].
  static const Color lightOnTertiaryContainer = Color(0xFF31111D);

  /// Error state tone in light mode.
  static const Color lightError = Color(0xFFBA1A1A);

  /// Contrast foreground on [lightError].
  static const Color lightOnError = Color(0xFFFFFFFF);

  /// Error container for validation alerts.
  static const Color lightErrorContainer = Color(0xFFFFDAD6);

  /// Contrast foreground on [lightErrorContainer].
  static const Color lightOnErrorContainer = Color(0xFF410002);

  /// Base background and default surface tone in light mode.
  static const Color lightSurface = Color(0xFFFEF7FF);

  /// Contrast foreground for primary text and icons on light surfaces.
  static const Color lightOnSurface = Color(0xFF1D1A22);

  /// Medium-emphasis text and icon tone on light surfaces.
  static const Color lightOnSurfaceVariant = Color(0xFF494551);

  /// Dim surface tone for lower hierarchy levels.
  static const Color lightSurfaceDim = Color(0xFFDFD7E3);

  /// Bright surface tone for elevated emphasis.
  static const Color lightSurfaceBright = Color(0xFFFEF7FF);

  /// Lowest surface container tone (pure white for cards on tinted background).
  static const Color lightSurfaceContainerLowest = Color(0xFFFFFFFF);

  /// Low surface container tone for secondary grouping.
  static const Color lightSurfaceContainerLow = Color(0xFFF9F1FD);

  /// Default surface container tone for navigation bars and sheets.
  static const Color lightSurfaceContainer = Color(0xFFF3EBF7);

  /// High surface container tone for floating or highlighted sections.
  static const Color lightSurfaceContainerHigh = Color(0xFFEDE6F1);

  /// Highest surface container tone for dialogs and pickers.
  static const Color lightSurfaceContainerHighest = Color(0xFFE7E0EB);

  /// Inverted surface tone for snackbars and banners.
  static const Color lightInverseSurface = Color(0xFF322F35);

  /// Contrast foreground on [lightInverseSurface].
  static const Color lightOnInverseSurface = Color(0xFFF5EFF7);

  /// Outline tone for prominent borders and dividers.
  static const Color lightOutline = Color(0xFF7A7582);

  /// Subtle outline tone for card borders and inactive inputs.
  static const Color lightOutlineVariant = Color(0xFFCBC4D2);

  // ===========================================================================
  // DARK THEME TOKENS (Tonal Obsidian)
  // ===========================================================================

  /// Primary brand tone in dark mode (luminous lavender).
  static const Color darkPrimary = Color(0xFFD0BCFF);

  /// Contrast foreground on [darkPrimary].
  static const Color darkOnPrimary = Color(0xFF381E72);

  /// Low-emphasis tonal container for primary elements in dark mode.
  static const Color darkPrimaryContainer = Color(0xFF381E72);

  /// Contrast foreground on [darkPrimaryContainer].
  static const Color darkOnPrimaryContainer = Color(0xFFE9DDFF);

  /// Inverse primary tone for light surfaces in dark theme.
  static const Color darkInversePrimary = Color(0xFF6750A4);

  /// Secondary tone for supporting elements and badges in dark mode.
  static const Color darkSecondary = Color(0xFFCCC2DC);

  /// Contrast foreground on [darkSecondary].
  static const Color darkOnSecondary = Color(0xFF332D41);

  /// Secondary container for navigation pills in dark mode.
  static const Color darkSecondaryContainer = Color(0xFF4A4458);

  /// Contrast foreground on [darkSecondaryContainer].
  static const Color darkOnSecondaryContainer = Color(0xFFE8DEF8);

  /// Tertiary accent tone in dark mode.
  static const Color darkTertiary = Color(0xFFEFB8C8);

  /// Contrast foreground on [darkTertiary].
  static const Color darkOnTertiary = Color(0xFF492532);

  /// Tertiary container for accent highlights in dark mode.
  static const Color darkTertiaryContainer = Color(0xFF492532);

  /// Contrast foreground on [darkTertiaryContainer].
  static const Color darkOnTertiaryContainer = Color(0xFFFFD9E3);

  /// Error state tone in dark mode.
  static const Color darkError = Color(0xFFFFB4AB);

  /// Contrast foreground on [darkError].
  static const Color darkOnError = Color(0xFF690005);

  /// Error container for validation alerts in dark mode.
  static const Color darkErrorContainer = Color(0xFF93000A);

  /// Contrast foreground on [darkErrorContainer].
  static const Color darkOnErrorContainer = Color(0xFFFFDAD6);

  /// Base obsidian surface tone in dark mode.
  static const Color darkSurface = Color(0xFF141218);

  /// Contrast foreground for primary text and icons on dark surfaces.
  static const Color darkOnSurface = Color(0xFFE6E1E5);

  /// Medium-emphasis text and icon tone on dark surfaces.
  static const Color darkOnSurfaceVariant = Color(0xFFCAC4D0);

  /// Dim surface tone in dark mode.
  static const Color darkSurfaceDim = Color(0xFF141218);

  /// Bright surface tone in dark mode.
  static const Color darkSurfaceBright = Color(0xFF3B383F);

  /// Lowest surface container tone (near black obsidian).
  static const Color darkSurfaceContainerLowest = Color(0xFF0F0D13);

  /// Low surface container tone for cards and containers.
  static const Color darkSurfaceContainerLow = Color(0xFF1D1B21);

  /// Default surface container tone for dark navigation bars.
  static const Color darkSurfaceContainer = Color(0xFF211F26);

  /// High surface container tone for highlighted cards in dark mode.
  static const Color darkSurfaceContainerHigh = Color(0xFF2B2930);

  /// Highest surface container tone for dialogs in dark mode.
  static const Color darkSurfaceContainerHighest = Color(0xFF36343B);

  /// Inverted surface tone in dark mode.
  static const Color darkInverseSurface = Color(0xFFE6E1E5);

  /// Contrast foreground on [darkInverseSurface].
  static const Color darkOnInverseSurface = Color(0xFF322F35);

  /// Outline tone for borders in dark mode.
  static const Color darkOutline = Color(0xFF938F99);

  /// Subtle outline tone for cards and inputs in dark mode.
  static const Color darkOutlineVariant = Color(0xFF49454F);

  // ===========================================================================
  // SEMANTIC FINANCIAL PRIMITIVES (Safe, Warning, Over, Expense, Income)
  // ===========================================================================

  /// Budget safe indicator tone (Light: forest green).
  static const Color lightBudgetSafe = Color(0xFF1B6D2F);

  /// Contrast text/icon on [lightBudgetSafe].
  static const Color lightOnBudgetSafe = Color(0xFFFFFFFF);

  /// Budget safe container background (Light: mint).
  static const Color lightBudgetSafeContainer = Color(0xFFA6F2B4);

  /// Contrast text/icon on [lightBudgetSafeContainer].
  static const Color lightOnBudgetSafeContainer = Color(0xFF002107);

  /// Budget safe indicator tone (Dark: radiant sage green).
  static const Color darkBudgetSafe = Color(0xFF8BD69A);

  /// Contrast text/icon on [darkBudgetSafe].
  static const Color darkOnBudgetSafe = Color(0xFF003910);

  /// Budget safe container background (Dark: deep forest).
  static const Color darkBudgetSafeContainer = Color(0xFF00531A);

  /// Contrast text/icon on [darkBudgetSafeContainer].
  static const Color darkOnBudgetSafeContainer = Color(0xFFA6F2B4);

  /// Budget warning indicator tone (Light: amber ochre).
  static const Color lightBudgetWarning = Color(0xFF7A5900);

  /// Contrast text/icon on [lightBudgetWarning].
  static const Color lightOnBudgetWarning = Color(0xFFFFFFFF);

  /// Budget warning container background (Light: warm amber tint).
  static const Color lightBudgetWarningContainer = Color(0xFFFFDEA1);

  /// Contrast text/icon on [lightBudgetWarningContainer].
  static const Color lightOnBudgetWarningContainer = Color(0xFF261900);

  /// Budget warning indicator tone (Dark: bright amber gold).
  static const Color darkBudgetWarning = Color(0xFFF5BF42);

  /// Contrast text/icon on [darkBudgetWarning].
  static const Color darkOnBudgetWarning = Color(0xFF402D00);

  /// Budget warning container background (Dark: deep amber bronze).
  static const Color darkBudgetWarningContainer = Color(0xFF5C4200);

  /// Contrast text/icon on [darkBudgetWarningContainer].
  static const Color darkOnBudgetWarningContainer = Color(0xFFFFDEA1);

  /// Budget over-limit & expense tone (Light: crimson red).
  static const Color lightBudgetOver = Color(0xFFBA1A1A);

  /// Contrast text/icon on [lightBudgetOver].
  static const Color lightOnBudgetOver = Color(0xFFFFFFFF);

  /// Budget over container background (Light: soft coral tint).
  static const Color lightBudgetOverContainer = Color(0xFFFFDAD6);

  /// Contrast text/icon on [lightBudgetOverContainer].
  static const Color lightOnBudgetOverContainer = Color(0xFF410002);

  /// Budget over-limit & expense tone (Dark: bright coral pink).
  static const Color darkBudgetOver = Color(0xFFFFB4AB);

  /// Contrast text/icon on [darkBudgetOver].
  static const Color darkOnBudgetOver = Color(0xFF690005);

  /// Budget over container background (Dark: deep garnet red).
  static const Color darkBudgetOverContainer = Color(0xFF93000A);

  /// Contrast text/icon on [darkBudgetOverContainer].
  static const Color darkOnBudgetOverContainer = Color(0xFFFFDAD6);

  // ===========================================================================
  // CATEGORY TONAL PRIMITIVES (M3 tonal pairs for category tags)
  // ===========================================================================

  /// Emerald category tone (Light: deep emerald, Dark: bright mint).
  static const Color categoryEmeraldLight = Color(0xFF005F3E);
  static const Color categoryEmeraldLightContainer = Color(0xFF8EF7C0);
  static const Color categoryEmeraldDark = Color(0xFF72DAA6);
  static const Color categoryEmeraldDarkContainer = Color(0xFF005234);

  /// Indigo category tone (Light: deep indigo, Dark: luminous lavender).
  static const Color categoryIndigoLight = Color(0xFF4F378A);
  static const Color categoryIndigoLightContainer = Color(0xFFE9DDFF);
  static const Color categoryIndigoDark = Color(0xFFD0BCFF);
  static const Color categoryIndigoDarkContainer = Color(0xFF381E72);

  /// Amber category tone (Light: rich ochre, Dark: warm gold).
  static const Color categoryAmberLight = Color(0xFF6A4800);
  static const Color categoryAmberLightContainer = Color(0xFFFFDE9F);
  static const Color categoryAmberDark = Color(0xFFFABD00);
  static const Color categoryAmberDarkContainer = Color(0xFF5B3E00);

  /// Cyan category tone (Light: dark cyan, Dark: bright cyan).
  static const Color categoryCyanLight = Color(0xFF005D6B);
  static const Color categoryCyanLightContainer = Color(0xFFA5EEFF);
  static const Color categoryCyanDark = Color(0xFF53D7F1);
  static const Color categoryCyanDarkContainer = Color(0xFF004E5A);

  /// Blue category tone (Light: classic cobalt, Dark: sky blue).
  static const Color categoryBlueLight = Color(0xFF0055A1);
  static const Color categoryBlueLightContainer = Color(0xFFD4E3FF);
  static const Color categoryBlueDark = Color(0xFFA4C8FF);
  static const Color categoryBlueDarkContainer = Color(0xFF004787);

  /// Rose category tone (Light: deep berry rose, Dark: soft blush).
  static const Color categoryRoseLight = Color(0xFF8C3151);
  static const Color categoryRoseLightContainer = Color(0xFFFFD9E2);
  static const Color categoryRoseDark = Color(0xFFFFB1C7);
  static const Color categoryRoseDarkContainer = Color(0xFF7D2746);

  /// Purple category tone (Light: plum violet, Dark: orchid purple).
  static const Color categoryPurpleLight = Color(0xFF61457B);
  static const Color categoryPurpleLightContainer = Color(0xFFF2DAFF);
  static const Color categoryPurpleDark = Color(0xFFDABCF8);
  static const Color categoryPurpleDarkContainer = Color(0xFF573B70);

  /// Teal category tone (Light: deep pine teal, Dark: aquamarine).
  static const Color categoryTealLight = Color(0xFF005E57);
  static const Color categoryTealLightContainer = Color(0xFF70F7E9);
  static const Color categoryTealDark = Color(0xFF4EDACD);
  static const Color categoryTealDarkContainer = Color(0xFF005049);

  /// Slate category tone (Light: deep mineral slate, Dark: soft lavender-grey).
  static const Color categorySlateLight = Color(0xFF4D465B);
  static const Color categorySlateLightContainer = Color(0xFFE8DEF9);
  static const Color categorySlateDark = Color(0xFFCCC2DC);
  static const Color categorySlateDarkContainer = Color(0xFF4A4458);

  // ===========================================================================
  // UNIVERSAL SYSTEM PRIMITIVES
  // ===========================================================================

  /// Universal pure white.
  static const Color white = Color(0xFFFFFFFF);

  /// Universal pure black.
  static const Color black = Color(0xFF000000);

  /// Universal transparent.
  static const Color transparent = Color(0x00000000);
}
