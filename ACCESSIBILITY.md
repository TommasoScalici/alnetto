# Accessibility Statement for AlNetto

**Status:** Production release (v1.12.1) / Ongoing improvements  
**Last updated:** 2026-12-30

## 1. Accessibility Commitment

**AlNetto** aims to provide an inclusive, privacy-first personal finance experience on Android smartphones. We target conformance with **WCAG 2.1 Level AA** and follow Android **Material Design 3** accessibility guidelines across our design system and application screens.

## 2. Implemented Measures (Verified in CI)

The following accessibility safeguards are actively implemented and enforced through automated tests and static checks:

- **Color Contrast (WCAG AA):** Light and Dark color schemes plus all **84 automatic Material 3 tonal brand color pairs** are verified in [`wcag_contrast_test.dart`](packages/alnetto_design_system/test/tokens/wcag_contrast_test.dart) (`>= 4.5:1` for normal text, `>= 3:1` for UI components and input borders). Destructive confirmation buttons enforce explicit `colorScheme.onError` foreground contrast in both themes ([`wcag_widget_semantics_test.dart`](apps/alnetto/test/features/accessibility/wcag_widget_semantics_test.dart)).
- **Multimodal Status Communication:** Budget sustainability states (*Safe-to-Spend*: Comfortable, Constrained, Deficit) always combine color, icon, and localized text—never color alone.
- **Touch Target Size & Safe Navigation Bar Clearance:** Interactive controls enforce a minimum **48×48dp** touch target via `AppTheme` and widget tests, including `WelcomeCarousel` navigation/indicator controls, `DashboardMonthCapsule` arrows, the interactive expense icon badge, the reminder time selector in `SettingsNotificationsCard`, and horizontally scrollable `AnalyticsCashflowChartCard` bars (`>= 48dp` wide with `excludeSemantics: true`). Modal bottom sheets and sticky form action footers apply `SafeArea(top: false)` bottom clearance above Android system navigation bars ([`bottom_sheets_dismissal_and_safe_area_test.dart`](apps/alnetto/test/features/accessibility/bottom_sheets_dismissal_and_safe_area_test.dart)).
- **Pause, Stop, Hide (WCAG 2.2.2) & Reduced Motion:** `WelcomeCarousel` automatically suspends auto-scroll when `MediaQuery.accessibleNavigationOf(context)` (TalkBack) or `MediaQuery.disableAnimationsOf(context)` is active, and performs instant page transitions when animations are disabled. `DashboardSummaryCard` also respects `MediaQuery.disableAnimationsOf(context)` by switching its `AnimatedSwitcher` to `Duration.zero`.
- **Automated Full-Screen Guidelines Verification:** `expectMeetsAccessibilityGuidelines()` (`androidTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline`) is enforced in CI across all 10 application screens (`PrivacyConsentScreen`, `WelcomeScreen`, `DashboardScreen`, `ExpensesScreen`, `ExpenseDetailScreen`, `ExpenseFormScreen`, `AnalyticsScreen`, `SettingsScreen`, `CategoriesScreen`, `NotFoundScreen`).
- **Dynamic Text Scaling (up to 200% on 360×800dp):** All **55 app catalog previews** (including `NotFoundScreen` scroll reflow, `ExpenseIconPickerSheet`, `ExpenseQuickActionsSheet`, and `SettingsDashboardWindowCard`) and **20 design system previews** are smoke-tested at **200% text scale** on a standard **360×800 logical-dp** mobile viewport in both Light and Dark themes with zero overflow. `ImportReviewBottomSheet` explicit `Cancel` action reflow is also verified at 200% text scale on 360×800dp.
- **Screen Reader Semantics (TalkBack):** Controls, pickers, section headers, analytics cards/charts, and monetary amounts expose localized `Semantics` labels, headers, and selection states in Italian (`it-IT`) and English (`en-US`). This includes `Semantics(button: true, selected: ...)` on 8-pillar cards (`SystemCategoryGrid`), currency-labeled `HeroAmountField` with `liveRegion` validation errors and `SemanticsService.sendAnnouncement` focus guidance on form submission, named category visibility `Switch` labels, `SettingsNotificationsCard` master switch and time picker semantics, localized clear-search tooltips, and `longPressSemanticsHint` on expense tiles.
- **Numeric Legibility:** Monetary figures use the locally bundled *Plus Jakarta Sans* typeface with `FontFeature.tabularFigures()` for consistent vertical digit alignment.
- **Android Home Widget (Jetpack Glance) & Configuration Activity:** The quick-add button enforces a **48×48dp** touch target (`AlNettoWidgetTokens.QuickAddTouchTarget`), `AlNettoWidgetConfigActivity` exposes `RadioButton` checkable semantics (`View.AccessibilityDelegate` with `isCheckable` / `isChecked`) and preserves selection across rotation (`onSaveInstanceState`), and the Android Widget Picker provides both `previewLayout` and `previewImage`.

## 3. Supported Environments

- **Platform:** Android smartphones (Material Design 3).
- **Themes & Display:** System Light and Dark themes, system font scaling up to **200%**.
- **Assistive Technologies:** Android **TalkBack** and system navigation.

## 4. Known Limitations & Ongoing Work

The following accessibility areas are currently known limitations and are tracked for upcoming releases:

- **Analytics Charts:** Interactive charts on the Analytics screen are accompanied by textual summaries, while fine-grained TalkBack node traversal inside custom chart painters is still being improved.
- **Android Home Widget (Jetpack Glance):** Touch targets (`48×48dp`), `AlNettoWidgetConfigActivity` TalkBack `RadioButton` semantics, and Widget Picker previews are implemented; physical-device TalkBack verification across all widget sizes is tracked for upcoming releases.
- **Physical Device Assistive Audit:** A full end-to-end manual pass with Android TalkBack and Switch Access on physical devices is scheduled as part of post-launch accessibility verification.

## 5. Contributor & Maintenance Expectations

All UI contributions must follow the accessibility rules in [Design System (Material 3)](docs/DESIGN_SYSTEM.md), [Testing & Previews](docs/TESTING_AND_PREVIEWS.md), and [AGENTS.md](AGENTS.md). Whenever accessibility capabilities, supported assistive technologies, or known limitations change, this `ACCESSIBILITY.md` file must be updated in the same change set.

## 6. Reporting Accessibility Barriers

If you encounter an accessibility barrier in AlNetto, please report it via:

- **GitHub Issues:** Open an issue in this repository using the `accessibility` label (if available).
- **App Support:** See the support information at [tommasoscalici.dev/apps/alnetto](https://tommasoscalici.dev/apps/alnetto/).

When reporting an issue, please include:
1. Your **Android version** and device model.
2. The **assistive technology** or display setting used (e.g., TalkBack, Switch Access, 200% font scale).
3. The **screen or component** where the barrier occurred and steps to reproduce it.
