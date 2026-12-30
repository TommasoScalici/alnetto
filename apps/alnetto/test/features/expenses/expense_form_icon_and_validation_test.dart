import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_icon_picker_sheet.dart';
import 'package:alnetto/features/profile/presentation/widgets/pro_paywall_bottom_sheet.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_alnetto.dart';

void main() {
  group('ExpenseFormScreen Sticky Save, Validation Focus & Icon Picker', () {
    late AlNettoDataStore store;
    late FakeClock fakeClock;

    setUp(() async {
      store = AlNettoDataStore.inMemory();
      fakeClock = FakeClock(DateTime(2026, 6, 15));
      for (final c in SystemCategories.all) {
        await store.categories.saveCategory(c);
      }
    });

    tearDown(() async {
      await store.close();
    });

    testWidgets('renders sticky Save footer in SafeArea and omits AppBar check button', (
      tester,
    ) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const ExpenseFormScreen());

      expect(find.byKey(const Key('expense_form_save_app_bar_button')), findsNothing);
      final bottomSaveFinder = find.byKey(const Key('expense_form_save_bottom_button'));
      expect(bottomSaveFinder, findsOneWidget);
      expect(
        find.ancestor(of: bottomSaveFinder, matching: find.byType(SafeArea)),
        findsAtLeastNWidgets(1),
      );
    });

    testWidgets('invalid submit focuses amount first, then title when amount is valid', (
      tester,
    ) async {
      await tester.pumpAlNetto(store: store, clock: fakeClock, child: const ExpenseFormScreen());

      await tester.tap(find.byKey(const Key('expense_form_save_bottom_button')));
      await tester.pumpAndSettle();

      final amountField = tester.widget<TextField>(
        find.byKey(const Key('expense_form_amount_text_field')),
      );
      expect(amountField.focusNode?.hasFocus, isTrue);

      await tester.enterText(find.byKey(const Key('expense_form_amount_text_field')), '12,99');
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('expense_form_save_bottom_button')));
      await tester.pumpAndSettle();

      final titleFocus = FocusManager.instance.primaryFocus;
      expect(titleFocus, isNotNull);
      expect(titleFocus != amountField.focusNode, isTrue);
    });

    testWidgets('Free user sees live auto-detected icon badge and opens Paywall on tap', (
      tester,
    ) async {
      await tester.pumpAlNetto(
        store: store,
        clock: fakeClock,
        overrides: [
          currentProfileProvider.overrideWith(
            (ref) => Stream.value(kFixtureUserProfilePro.copyWith(tier: SubscriptionTier.free)),
          ),
        ],
        child: const ExpenseFormScreen(),
      );

      await tester.enterText(find.byKey(const Key('expense_form_title_text_field')), 'Spotify');
      await tester.pumpAndSettle();

      final badgeFinder = find.byKey(const Key('expense_form_icon_badge_button'));
      expect(
        find.descendant(
          of: badgeFinder,
          matching: find.byIcon(AppCategoryIcons.resolve('spotify')),
        ),
        findsOneWidget,
      );

      await tester.tap(badgeFinder);
      await tester.pumpAndSettle();

      expect(find.byType(ProPaywallBottomSheet), findsOneWidget);
    });

    testWidgets(
      'PRO user can pick custom brand or disable auto-detection via ExpenseIconPickerSheet',
      (tester) async {
        await tester.pumpAlNetto(
          store: store,
          clock: fakeClock,
          overrides: [
            currentProfileProvider.overrideWith((ref) => Stream.value(kFixtureUserProfilePro)),
          ],
          child: const ExpenseFormScreen(),
        );

        await tester.enterText(find.byKey(const Key('expense_form_amount_text_field')), '15,99');
        await tester.enterText(find.byKey(const Key('expense_form_title_text_field')), 'Spotify');
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('expense_form_icon_badge_button')));
        await tester.pumpAndSettle();

        expect(find.byType(ExpenseIconPickerSheet), findsOneWidget);

        await tester.enterText(find.byKey(const Key('expense_icon_picker_search')), 'netflix');
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('expense_icon_tile_netflix')));
        await tester.pumpAndSettle();

        final badgeFinder = find.byKey(const Key('expense_form_icon_badge_button'));
        expect(
          find.descendant(
            of: badgeFinder,
            matching: find.byIcon(AppCategoryIcons.resolve('netflix')),
          ),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('expense_form_save_bottom_button')));
        await tester.pumpAndSettle();

        final saved = await store.expenses.getExpenses();
        expect(saved, hasLength(1));
        expect(saved.first.iconKey, equals('netflix'));
      },
    );
  });
}
