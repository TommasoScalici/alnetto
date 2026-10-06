import 'package:alnetto/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App renders localized app title', (tester) async {
    await tester.pumpWidget(const AlNettoApp());
    await tester.pumpAndSettle();

    expect(find.text('AlNetto'), findsOneWidget);
  });
}
