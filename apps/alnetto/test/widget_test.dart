import 'package:alnetto/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:alnetto/features/settings/presentation/screens/categories_screen.dart';
import 'package:alnetto/features/settings/presentation/screens/settings_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/pump_alnetto.dart';

void main() {
  testWidgets('App renders dashboard and navigates to categories via Settings', (tester) async {
    await tester.pumpAlNetto();

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Impostazioni'), findsOneWidget);

    await tester.tap(find.text('Impostazioni'));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Gestione categorie'), findsOneWidget);

    await tester.ensureVisible(find.text('Gestione categorie'));
    await tester.tap(find.text('Gestione categorie'));
    await tester.pumpAndSettle();

    expect(find.byType(CategoriesScreen), findsOneWidget);
    expect(find.text('Gestione categorie'), findsOneWidget);
  });
}
