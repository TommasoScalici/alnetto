import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_upcoming_list.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  testWidgets('DashboardUpcomingList shows contextual empty state when hasExpenses is true', (
    tester,
  ) async {
    final catCasa = Category(
      id: const CategoryId.fromTrusted('cat-casa'),
      name: 'Casa',
      iconKey: 'home',
      colorKey: 'primary',
    );

    await tester.pumpAlNetto(
      child: DashboardUpcomingList(
        upcomingExpenses: const [],
        categoriesById: {catCasa.id: catCasa},
        referenceDate: DateTime(2026, 6, 15),
        hasExpenses: true,
        onViewAllPressed: () {},
      ),
    );

    expect(find.text('Nessun addebito attivo questo mese'), findsOneWidget);
    expect(find.text('Nessuna spesa registrata'), findsNothing);
    expect(find.text('Aggiungi prima spesa'), findsNothing);
    expect(find.text('Vedi tutte'), findsOneWidget);
  });
}
