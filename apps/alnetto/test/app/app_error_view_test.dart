import 'package:alnetto/app/widgets/app_error_view.dart';
import 'package:alnetto/app/widgets/app_inline_error_banner.dart';
import 'package:alnetto/features/analytics/application/analytics_controller.dart';
import 'package:alnetto/features/analytics/application/analytics_state.dart';
import 'package:alnetto/features/analytics/presentation/screens/analytics_screen.dart';
import 'package:alnetto/features/expenses/application/expense_detail_controller.dart';
import 'package:alnetto/features/expenses/application/expense_detail_state.dart';
import 'package:alnetto/features/expenses/application/expense_form_controller.dart';
import 'package:alnetto/features/expenses/application/expense_form_state.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_detail_screen.dart';
import 'package:alnetto/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto/features/profile/presentation/widgets/profile_bottom_sheet.dart';
import 'package:alnetto/features/settings/application/settings_controller.dart';
import 'package:alnetto/features/settings/application/settings_state.dart';
import 'package:alnetto/features/settings/presentation/screens/categories_screen.dart';
import 'package:alnetto/features/settings/presentation/screens/settings_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_alnetto.dart';

class _FailingAnalyticsController extends AnalyticsController {
  @override
  Stream<AnalyticsState> build() => Stream.error(StateError('raw_analytics_secret'));
}

class _FailingExpenseDetailController extends ExpenseDetailController {
  @override
  Stream<ExpenseDetailState?> build(String expenseId) =>
      Stream.error(StateError('raw_detail_secret'));
}

class _FailingExpenseFormController extends ExpenseFormController {
  @override
  Future<ExpenseFormState> build(String? expenseId) => Future.error(StateError('raw_form_secret'));
}

class _FailingSettingsController extends SettingsController {
  @override
  Stream<SettingsState> build() => Stream.error(StateError('raw_settings_secret'));
}

class _FailingProfileController extends ProfileController {
  @override
  Stream<ProfileState> build() => Stream.error(StateError('raw_profile_secret'));
}

void main() {
  group('AppErrorView & Screen Error States', () {
    testWidgets('renders localized copy, invokes onRetry, and passes a11y guidelines', (
      tester,
    ) async {
      var retried = false;
      await tester.pumpAlNetto(
        child: Scaffold(body: AppErrorView(onRetry: () => retried = true)),
      );

      expect(find.text('Impossibile caricare i dati'), findsOneWidget);
      expect(find.text('Riprova'), findsOneWidget);
      await tester.expectMeetsAccessibilityGuidelines();

      await tester.tap(find.text('Riprova'));
      await tester.pump();
      expect(retried, isTrue);
    });

    testWidgets('AnalyticsScreen shows AppErrorView without raw exception text', (tester) async {
      await tester.pumpAlNetto(
        overrides: [analyticsControllerProvider.overrideWith(_FailingAnalyticsController.new)],
        child: const AnalyticsScreen(),
      );

      expect(find.byType(AppErrorView), findsOneWidget);
      expect(find.textContaining('raw_analytics_secret'), findsNothing);
    });

    testWidgets('ExpenseDetailScreen shows AppErrorView without raw exception text', (
      tester,
    ) async {
      await tester.pumpAlNetto(
        overrides: [
          expenseDetailControllerProvider('exp-1')
              .overrideWith(_FailingExpenseDetailController.new),
        ],
        child: const ExpenseDetailScreen(expenseId: 'exp-1'),
      );

      expect(find.byType(AppErrorView), findsOneWidget);
      expect(find.textContaining('raw_detail_secret'), findsNothing);
    });

    testWidgets('ExpenseFormScreen shows AppErrorView without raw exception text', (tester) async {
      await tester.pumpAlNetto(
        overrides: [
          expenseFormControllerProvider(null).overrideWith(_FailingExpenseFormController.new),
        ],
        child: const ExpenseFormScreen(),
      );

      expect(find.byType(AppErrorView), findsOneWidget);
      expect(find.textContaining('raw_form_secret'), findsNothing);
    });

    testWidgets('SettingsScreen and CategoriesScreen show AppErrorView without raw text', (
      tester,
    ) async {
      await tester.pumpAlNetto(
        overrides: [settingsControllerProvider.overrideWith(_FailingSettingsController.new)],
        child: const SettingsScreen(),
      );
      expect(find.byType(AppErrorView), findsOneWidget);
      expect(find.textContaining('raw_settings_secret'), findsNothing);

      await tester.pumpAlNetto(
        overrides: [settingsControllerProvider.overrideWith(_FailingSettingsController.new)],
        child: const CategoriesScreen(),
      );
      expect(find.byType(AppErrorView), findsOneWidget);
      expect(find.textContaining('raw_settings_secret'), findsNothing);
    });

    testWidgets('ProfileBottomSheet shows AppErrorView without raw exception text', (tester) async {
      await tester.pumpAlNetto(
        overrides: [profileControllerProvider.overrideWith(_FailingProfileController.new)],
        child: const Scaffold(body: ProfileBottomSheet()),
      );

      expect(find.byType(AppErrorView), findsOneWidget);
      expect(find.textContaining('raw_profile_secret'), findsNothing);
    });
  });

  group('AppInlineErrorBanner', () {
    testWidgets('renders message, invokes onDismiss when provided, and hides button when null', (
      tester,
    ) async {
      var dismissed = false;
      await tester.pumpAlNetto(
        child: Scaffold(
          body: Column(
            children: [
              AppInlineErrorBanner(
                message: 'Errore di test',
                dismissButtonKey: const Key('banner_dismiss'),
                onDismiss: () => dismissed = true,
              ),
              const AppInlineErrorBanner(message: 'Errore non chiudibile'),
            ],
          ),
        ),
      );

      expect(find.text('Errore di test'), findsOneWidget);
      expect(find.text('Errore non chiudibile'), findsOneWidget);
      expect(find.byType(IconButton), findsOneWidget);

      await tester.tap(find.byKey(const Key('banner_dismiss')));
      await tester.pump();
      expect(dismissed, isTrue);
    });
  });
}
