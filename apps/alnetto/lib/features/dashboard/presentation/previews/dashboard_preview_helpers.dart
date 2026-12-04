import 'package:alnetto/features/dashboard/application/dashboard_controller.dart';
import 'package:alnetto/features/dashboard/application/dashboard_state.dart';
import 'package:alnetto/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:alnetto/previews/app_preview_host.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Host wrapper rendering the real [DashboardScreen] with an overridden controller.
class DashboardPreviewHost extends StatelessWidget {
  /// Creates a [DashboardPreviewHost].
  const DashboardPreviewHost({required this.variant, required this.stateStream, super.key});

  /// The active preview variant (Light, Dark, 200% text scale).
  final PreviewVariant variant;

  /// The mock/fixture stream emitted by the preview controller.
  final Stream<DashboardState> stateStream;

  @override
  Widget build(BuildContext context) {
    return AppPreviewHost(
      variant: variant,
      overrides: [
        dashboardControllerProvider.overrideWith(() => _StaticDashboardController(stateStream)),
      ],
      child: const DashboardScreen(),
    );
  }
}

/// Returns a deterministic copy of [expenses] ordered by earliest `nextDueDate`
/// relative to [referenceDate] (null due dates sorted last).
List<Expense> sortExpensesByNextDueDate(List<Expense> expenses, DateTime referenceDate) {
  return List<Expense>.of(expenses)..sort((a, b) {
    final dueA = a.nextDueDate(from: referenceDate, includeToday: true);
    final dueB = b.nextDueDate(from: referenceDate, includeToday: true);
    if (dueA == null && dueB == null) return a.id.value.compareTo(b.id.value);
    if (dueA == null) return 1;
    if (dueB == null) return -1;
    final cmp = dueA.compareTo(dueB);
    return cmp != 0 ? cmp : a.id.value.compareTo(b.id.value);
  });
}

class _StaticDashboardController extends DashboardController {
  _StaticDashboardController(this._stream);
  final Stream<DashboardState> _stream;

  @override
  Stream<DashboardState> build() => _stream;
}

/// Localizes expense titles into Italian when [isIt] is true.
List<Expense> localizeExpenses(List<Expense> original, {required bool isIt}) {
  if (!isIt) return original;
  const italianTitles = {
    'exp-rent': 'Affitto casa',
    'exp-mortgage': 'Mutuo prima casa',
    'exp-netflix': 'Netflix Premium',
    'exp-car-ins': 'Assicurazione Auto',
    'exp-gym-quarterly': 'Abbonamento Palestra',
    'exp-cleaning': 'Pulizie casa',
    'exp-spotify-paused': 'Spotify Premium',
    'exp-expired-service': 'Cloud VPS Legacy',
    'exp-loan': 'Finanziamento Auto',
  };

  return original
      .map((e) {
        final itTitle = italianTitles[e.id.value];
        if (itTitle == null) return e;
        return e.copyWith(title: itTitle);
      })
      .toList(growable: false);
}

/// Builds the unified, highly realistic recurring expenses list for previews and store screenshots.
///
/// Ensures credible financial commitments establishing immediate user trust:
/// - Total monthly fixed commitments: 1.216,00 EUR
/// - Net disposable salary margin on 2.400,00 EUR income: 1.184,00 EUR (51% UnderBudget)
/// - Debited so far at [kFixtureReferenceDate] (2026-06-15): 1.028,00 EUR | Remaining: 188,00 EUR
List<Expense> buildRealisticExpenses({required bool isIt}) {
  return [
    Expense.fromTrusted(
      id: const ExpenseId.fromTrusted('exp-rent'),
      title: isIt ? 'Affitto casa' : 'Apartment Rent',
      amount: const Money.fromCents(68000),
      recurrence: const Monthly.fromTrusted(1),
      categoryIds: const [kFixtureCategoryIdLeases],
      startDate: DateTime(2026),
    ),
    Expense.fromTrusted(
      id: const ExpenseId.fromTrusted('exp-loan'),
      title: isIt ? 'Finanziamento Auto' : 'Auto Loan',
      amount: const Money.fromCents(22000),
      recurrence: const Monthly.fromTrusted(10),
      categoryIds: const [kFixtureCategoryIdLoans],
      startDate: DateTime(2025, 10, 10),
      endDate: DateTime(2028, 9, 10),
      notes: isIt ? 'Contratto #AL-2026-99' : 'Contract #AL-2026-99',
    ),
    Expense.fromTrusted(
      id: const ExpenseId.fromTrusted('exp-gym'),
      title: isIt ? 'Palestra' : 'Fitness Club',
      amount: const Money.fromCents(5000),
      recurrence: const Monthly.fromTrusted(5),
      categoryIds: const [kFixtureCategoryIdSubscriptions],
      startDate: DateTime(2026),
    ),
    Expense.fromTrusted(
      id: const ExpenseId.fromTrusted('exp-netflix'),
      title: 'Netflix Premium',
      amount: const Money.fromCents(1800),
      recurrence: const Monthly.fromTrusted(12),
      categoryIds: const [kFixtureCategoryIdSubscriptions],
      startDate: DateTime(2026),
    ),
    Expense.fromTrusted(
      id: const ExpenseId.fromTrusted('exp-car-ins'),
      title: isIt ? 'Assicurazione Auto' : 'Car Insurance',
      amount: const Money.fromCents(6000),
      recurrence: const Monthly.fromTrusted(15),
      categoryIds: const [kFixtureCategoryIdInsurance],
      startDate: DateTime(2026),
    ),
    Expense.fromTrusted(
      id: const ExpenseId.fromTrusted('exp-utilities'),
      title: isIt ? 'Utenze Luce & Gas' : 'Electricity & Gas',
      amount: const Money.fromCents(14000),
      recurrence: const Monthly.fromTrusted(18),
      categoryIds: const [kFixtureCategoryIdUtilities],
      startDate: DateTime(2026),
    ),
    Expense.fromTrusted(
      id: const ExpenseId.fromTrusted('exp-internet'),
      title: isIt ? 'Internet Fibra' : 'Fiber Internet',
      amount: const Money.fromCents(3000),
      recurrence: const Monthly.fromTrusted(20),
      categoryIds: const [kFixtureCategoryIdUtilities],
      startDate: DateTime(2026),
    ),
    Expense.fromTrusted(
      id: const ExpenseId.fromTrusted('exp-spotify'),
      title: 'Spotify Family',
      amount: const Money.fromCents(1800),
      recurrence: const Monthly.fromTrusted(25),
      categoryIds: const [kFixtureCategoryIdSubscriptions],
      startDate: DateTime(2026),
    ),
  ];
}
