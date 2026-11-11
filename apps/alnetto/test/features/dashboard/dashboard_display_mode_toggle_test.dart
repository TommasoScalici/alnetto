import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_display_mode_toggle.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget buildSubject({
    required DashboardDisplayMode mode,
    required ValueChanged<DashboardDisplayMode> onModeChanged,
  }) {
    return MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('it'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: DashboardDisplayModeToggle(mode: mode, onModeChanged: onModeChanged),
      ),
    );
  }

  group('DashboardDisplayModeToggle', () {
    testWidgets('renders accrual and cash flow segments with localized labels', (tester) async {
      await tester.pumpWidget(
        buildSubject(mode: DashboardDisplayMode.accrual, onModeChanged: (_) {}),
      );
      await tester.pumpAndSettle();

      expect(find.text('Spalmato (Media)'), findsOneWidget);
      expect(find.text('Cassa Mese'), findsOneWidget);
      expect(find.byIcon(Icons.auto_graph_rounded), findsOneWidget);
      expect(find.byIcon(Icons.payments_outlined), findsOneWidget);
    });

    testWidgets('invokes onModeChanged callback when tapping cash flow', (tester) async {
      DashboardDisplayMode? changedMode;

      await tester.pumpWidget(
        buildSubject(
          mode: DashboardDisplayMode.accrual,
          onModeChanged: (mode) => changedMode = mode,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cassa Mese'));
      await tester.pumpAndSettle();

      expect(changedMode, DashboardDisplayMode.cashFlow);
    });

    testWidgets('invokes onModeChanged callback when tapping accrual', (tester) async {
      DashboardDisplayMode? changedMode;

      await tester.pumpWidget(
        buildSubject(
          mode: DashboardDisplayMode.cashFlow,
          onModeChanged: (mode) => changedMode = mode,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Spalmato (Media)'));
      await tester.pumpAndSettle();

      expect(changedMode, DashboardDisplayMode.accrual);
    });
  });
}
