import 'package:alnetto/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:alnetto/features/settings/presentation/screens/settings_screen.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/pump_alnetto.dart';

void main() {
  testWidgets('App renders dashboard and navigates to showcase via Settings', (tester) async {
    await tester.pumpAlNetto();

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Impostazioni'), findsOneWidget);

    await tester.tap(find.text('Impostazioni'));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Esplora Design System'), findsOneWidget);

    await tester.ensureVisible(find.text('Esplora Design System'));
    await tester.tap(find.text('Esplora Design System'));
    await tester.pumpAndSettle();

    expect(find.byType(DesignSystemShowcaseScreen), findsOneWidget);
    expect(find.text('Design System Showcase'), findsOneWidget);
  });
}
