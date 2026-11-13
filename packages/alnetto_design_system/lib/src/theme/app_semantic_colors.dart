import 'package:alnetto_design_system/src/tokens/app_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Semantic color tokens for financial status indicators and category badges.
///
/// Implemented as a [ThemeExtension] so that widgets can access strongly typed
/// semantic colors through `Theme.of(context).extension<AppSemanticColors>()`
/// or via the concise extension `context.semantic`.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  /// Creates a new [AppSemanticColors] theme extension instance.
  const new({
    required this.budgetSafe,
    required this.onBudgetSafe,
    required this.budgetSafeContainer,
    required this.onBudgetSafeContainer,
    required this.budgetWarning,
    required this.onBudgetWarning,
    required this.budgetWarningContainer,
    required this.onBudgetWarningContainer,
    required this.budgetOver,
    required this.onBudgetOver,
    required this.budgetOverContainer,
    required this.onBudgetOverContainer,
    required this.income,
    required this.onIncome,
    required this.incomeContainer,
    required this.onIncomeContainer,
    required this.expense,
    required this.onExpense,
    required this.expenseContainer,
    required this.onExpenseContainer,
    required this.categoryEmerald,
    required this.categoryEmeraldContainer,
    required this.categoryIndigo,
    required this.categoryIndigoContainer,
    required this.categoryAmber,
    required this.categoryAmberContainer,
    required this.categoryCyan,
    required this.categoryCyanContainer,
    required this.categoryBlue,
    required this.categoryBlueContainer,
    required this.categoryRose,
    required this.categoryRoseContainer,
    required this.categoryPurple,
    required this.categoryPurpleContainer,
    required this.categoryTeal,
    required this.categoryTealContainer,
    required this.categorySlate,
    required this.categorySlateContainer,
  });

  // --- Financial Status: Budget Safe ---
  final Color budgetSafe;
  final Color onBudgetSafe;
  final Color budgetSafeContainer;
  final Color onBudgetSafeContainer;

  // --- Financial Status: Budget Warning ---
  final Color budgetWarning;
  final Color onBudgetWarning;
  final Color budgetWarningContainer;
  final Color onBudgetWarningContainer;

  // --- Financial Status: Budget Over ---
  final Color budgetOver;
  final Color onBudgetOver;
  final Color budgetOverContainer;
  final Color onBudgetOverContainer;

  // --- Transaction Flows ---
  final Color income;
  final Color onIncome;
  final Color incomeContainer;
  final Color onIncomeContainer;
  final Color expense;
  final Color onExpense;
  final Color expenseContainer;
  final Color onExpenseContainer;

  // --- Category Tonals ---
  final Color categoryEmerald;
  final Color categoryEmeraldContainer;
  final Color categoryIndigo;
  final Color categoryIndigoContainer;
  final Color categoryAmber;
  final Color categoryAmberContainer;
  final Color categoryCyan;
  final Color categoryCyanContainer;
  final Color categoryBlue;
  final Color categoryBlueContainer;
  final Color categoryRose;
  final Color categoryRoseContainer;
  final Color categoryPurple;
  final Color categoryPurpleContainer;
  final Color categoryTeal;
  final Color categoryTealContainer;
  final Color categorySlate;
  final Color categorySlateContainer;

  /// Semantic colors for the Light (*Material Tonal Dynamics*) theme.
  static const AppSemanticColors light = AppSemanticColors(
    budgetSafe: AppPalette.lightBudgetSafe,
    onBudgetSafe: AppPalette.lightOnBudgetSafe,
    budgetSafeContainer: AppPalette.lightBudgetSafeContainer,
    onBudgetSafeContainer: AppPalette.lightOnBudgetSafeContainer,
    budgetWarning: AppPalette.lightBudgetWarning,
    onBudgetWarning: AppPalette.lightOnBudgetWarning,
    budgetWarningContainer: AppPalette.lightBudgetWarningContainer,
    onBudgetWarningContainer: AppPalette.lightOnBudgetWarningContainer,
    budgetOver: AppPalette.lightBudgetOver,
    onBudgetOver: AppPalette.lightOnBudgetOver,
    budgetOverContainer: AppPalette.lightBudgetOverContainer,
    onBudgetOverContainer: AppPalette.lightOnBudgetOverContainer,
    income: AppPalette.lightBudgetSafe,
    onIncome: AppPalette.lightOnBudgetSafe,
    incomeContainer: AppPalette.lightBudgetSafeContainer,
    onIncomeContainer: AppPalette.lightOnBudgetSafeContainer,
    expense: AppPalette.lightBudgetOver,
    onExpense: AppPalette.lightOnBudgetOver,
    expenseContainer: AppPalette.lightBudgetOverContainer,
    onExpenseContainer: AppPalette.lightOnBudgetOverContainer,
    categoryEmerald: AppPalette.categoryEmeraldLight,
    categoryEmeraldContainer: AppPalette.categoryEmeraldLightContainer,
    categoryIndigo: AppPalette.categoryIndigoLight,
    categoryIndigoContainer: AppPalette.categoryIndigoLightContainer,
    categoryAmber: AppPalette.categoryAmberLight,
    categoryAmberContainer: AppPalette.categoryAmberLightContainer,
    categoryCyan: AppPalette.categoryCyanLight,
    categoryCyanContainer: AppPalette.categoryCyanLightContainer,
    categoryBlue: AppPalette.categoryBlueLight,
    categoryBlueContainer: AppPalette.categoryBlueLightContainer,
    categoryRose: AppPalette.categoryRoseLight,
    categoryRoseContainer: AppPalette.categoryRoseLightContainer,
    categoryPurple: AppPalette.categoryPurpleLight,
    categoryPurpleContainer: AppPalette.categoryPurpleLightContainer,
    categoryTeal: AppPalette.categoryTealLight,
    categoryTealContainer: AppPalette.categoryTealLightContainer,
    categorySlate: AppPalette.categorySlateLight,
    categorySlateContainer: AppPalette.categorySlateLightContainer,
  );

  /// Semantic colors for the Dark (*Tonal Obsidian*) theme.
  static const AppSemanticColors dark = AppSemanticColors(
    budgetSafe: AppPalette.darkBudgetSafe,
    onBudgetSafe: AppPalette.darkOnBudgetSafe,
    budgetSafeContainer: AppPalette.darkBudgetSafeContainer,
    onBudgetSafeContainer: AppPalette.darkOnBudgetSafeContainer,
    budgetWarning: AppPalette.darkBudgetWarning,
    onBudgetWarning: AppPalette.darkOnBudgetWarning,
    budgetWarningContainer: AppPalette.darkBudgetWarningContainer,
    onBudgetWarningContainer: AppPalette.darkOnBudgetWarningContainer,
    budgetOver: AppPalette.darkBudgetOver,
    onBudgetOver: AppPalette.darkOnBudgetOver,
    budgetOverContainer: AppPalette.darkBudgetOverContainer,
    onBudgetOverContainer: AppPalette.darkOnBudgetOverContainer,
    income: AppPalette.darkBudgetSafe,
    onIncome: AppPalette.darkOnBudgetSafe,
    incomeContainer: AppPalette.darkBudgetSafeContainer,
    onIncomeContainer: AppPalette.darkOnBudgetSafeContainer,
    expense: AppPalette.darkBudgetOver,
    onExpense: AppPalette.darkOnBudgetOver,
    expenseContainer: AppPalette.darkBudgetOverContainer,
    onExpenseContainer: AppPalette.darkOnBudgetOverContainer,
    categoryEmerald: AppPalette.categoryEmeraldDark,
    categoryEmeraldContainer: AppPalette.categoryEmeraldDarkContainer,
    categoryIndigo: AppPalette.categoryIndigoDark,
    categoryIndigoContainer: AppPalette.categoryIndigoDarkContainer,
    categoryAmber: AppPalette.categoryAmberDark,
    categoryAmberContainer: AppPalette.categoryAmberDarkContainer,
    categoryCyan: AppPalette.categoryCyanDark,
    categoryCyanContainer: AppPalette.categoryCyanDarkContainer,
    categoryBlue: AppPalette.categoryBlueDark,
    categoryBlueContainer: AppPalette.categoryBlueDarkContainer,
    categoryRose: AppPalette.categoryRoseDark,
    categoryRoseContainer: AppPalette.categoryRoseDarkContainer,
    categoryPurple: AppPalette.categoryPurpleDark,
    categoryPurpleContainer: AppPalette.categoryPurpleDarkContainer,
    categoryTeal: AppPalette.categoryTealDark,
    categoryTealContainer: AppPalette.categoryTealDarkContainer,
    categorySlate: AppPalette.categorySlateDark,
    categorySlateContainer: AppPalette.categorySlateDarkContainer,
  );

  @override
  AppSemanticColors copyWith({
    Color? budgetSafe,
    Color? onBudgetSafe,
    Color? budgetSafeContainer,
    Color? onBudgetSafeContainer,
    Color? budgetWarning,
    Color? onBudgetWarning,
    Color? budgetWarningContainer,
    Color? onBudgetWarningContainer,
    Color? budgetOver,
    Color? onBudgetOver,
    Color? budgetOverContainer,
    Color? onBudgetOverContainer,
    Color? income,
    Color? onIncome,
    Color? incomeContainer,
    Color? onIncomeContainer,
    Color? expense,
    Color? onExpense,
    Color? expenseContainer,
    Color? onExpenseContainer,
    Color? categoryEmerald,
    Color? categoryEmeraldContainer,
    Color? categoryIndigo,
    Color? categoryIndigoContainer,
    Color? categoryAmber,
    Color? categoryAmberContainer,
    Color? categoryCyan,
    Color? categoryCyanContainer,
    Color? categoryBlue,
    Color? categoryBlueContainer,
    Color? categoryRose,
    Color? categoryRoseContainer,
    Color? categoryPurple,
    Color? categoryPurpleContainer,
    Color? categoryTeal,
    Color? categoryTealContainer,
    Color? categorySlate,
    Color? categorySlateContainer,
  }) {
    return AppSemanticColors(
      budgetSafe: budgetSafe ?? this.budgetSafe,
      onBudgetSafe: onBudgetSafe ?? this.onBudgetSafe,
      budgetSafeContainer: budgetSafeContainer ?? this.budgetSafeContainer,
      onBudgetSafeContainer: onBudgetSafeContainer ?? this.onBudgetSafeContainer,
      budgetWarning: budgetWarning ?? this.budgetWarning,
      onBudgetWarning: onBudgetWarning ?? this.onBudgetWarning,
      budgetWarningContainer: budgetWarningContainer ?? this.budgetWarningContainer,
      onBudgetWarningContainer: onBudgetWarningContainer ?? this.onBudgetWarningContainer,
      budgetOver: budgetOver ?? this.budgetOver,
      onBudgetOver: onBudgetOver ?? this.onBudgetOver,
      budgetOverContainer: budgetOverContainer ?? this.budgetOverContainer,
      onBudgetOverContainer: onBudgetOverContainer ?? this.onBudgetOverContainer,
      income: income ?? this.income,
      onIncome: onIncome ?? this.onIncome,
      incomeContainer: incomeContainer ?? this.incomeContainer,
      onIncomeContainer: onIncomeContainer ?? this.onIncomeContainer,
      expense: expense ?? this.expense,
      onExpense: onExpense ?? this.onExpense,
      expenseContainer: expenseContainer ?? this.expenseContainer,
      onExpenseContainer: onExpenseContainer ?? this.onExpenseContainer,
      categoryEmerald: categoryEmerald ?? this.categoryEmerald,
      categoryEmeraldContainer: categoryEmeraldContainer ?? this.categoryEmeraldContainer,
      categoryIndigo: categoryIndigo ?? this.categoryIndigo,
      categoryIndigoContainer: categoryIndigoContainer ?? this.categoryIndigoContainer,
      categoryAmber: categoryAmber ?? this.categoryAmber,
      categoryAmberContainer: categoryAmberContainer ?? this.categoryAmberContainer,
      categoryCyan: categoryCyan ?? this.categoryCyan,
      categoryCyanContainer: categoryCyanContainer ?? this.categoryCyanContainer,
      categoryBlue: categoryBlue ?? this.categoryBlue,
      categoryBlueContainer: categoryBlueContainer ?? this.categoryBlueContainer,
      categoryRose: categoryRose ?? this.categoryRose,
      categoryRoseContainer: categoryRoseContainer ?? this.categoryRoseContainer,
      categoryPurple: categoryPurple ?? this.categoryPurple,
      categoryPurpleContainer: categoryPurpleContainer ?? this.categoryPurpleContainer,
      categoryTeal: categoryTeal ?? this.categoryTeal,
      categoryTealContainer: categoryTealContainer ?? this.categoryTealContainer,
      categorySlate: categorySlate ?? this.categorySlate,
      categorySlateContainer: categorySlateContainer ?? this.categorySlateContainer,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppSemanticColors(
      budgetSafe: l(budgetSafe, other.budgetSafe),
      onBudgetSafe: l(onBudgetSafe, other.onBudgetSafe),
      budgetSafeContainer: l(budgetSafeContainer, other.budgetSafeContainer),
      onBudgetSafeContainer: l(onBudgetSafeContainer, other.onBudgetSafeContainer),
      budgetWarning: l(budgetWarning, other.budgetWarning),
      onBudgetWarning: l(onBudgetWarning, other.onBudgetWarning),
      budgetWarningContainer: l(budgetWarningContainer, other.budgetWarningContainer),
      onBudgetWarningContainer: l(onBudgetWarningContainer, other.onBudgetWarningContainer),
      budgetOver: l(budgetOver, other.budgetOver),
      onBudgetOver: l(onBudgetOver, other.onBudgetOver),
      budgetOverContainer: l(budgetOverContainer, other.budgetOverContainer),
      onBudgetOverContainer: l(onBudgetOverContainer, other.onBudgetOverContainer),
      income: l(income, other.income),
      onIncome: l(onIncome, other.onIncome),
      incomeContainer: l(incomeContainer, other.incomeContainer),
      onIncomeContainer: l(onIncomeContainer, other.onIncomeContainer),
      expense: l(expense, other.expense),
      onExpense: l(onExpense, other.onExpense),
      expenseContainer: l(expenseContainer, other.expenseContainer),
      onExpenseContainer: l(onExpenseContainer, other.onExpenseContainer),
      categoryEmerald: l(categoryEmerald, other.categoryEmerald),
      categoryEmeraldContainer: l(categoryEmeraldContainer, other.categoryEmeraldContainer),
      categoryIndigo: l(categoryIndigo, other.categoryIndigo),
      categoryIndigoContainer: l(categoryIndigoContainer, other.categoryIndigoContainer),
      categoryAmber: l(categoryAmber, other.categoryAmber),
      categoryAmberContainer: l(categoryAmberContainer, other.categoryAmberContainer),
      categoryCyan: l(categoryCyan, other.categoryCyan),
      categoryCyanContainer: l(categoryCyanContainer, other.categoryCyanContainer),
      categoryBlue: l(categoryBlue, other.categoryBlue),
      categoryBlueContainer: l(categoryBlueContainer, other.categoryBlueContainer),
      categoryRose: l(categoryRose, other.categoryRose),
      categoryRoseContainer: l(categoryRoseContainer, other.categoryRoseContainer),
      categoryPurple: l(categoryPurple, other.categoryPurple),
      categoryPurpleContainer: l(categoryPurpleContainer, other.categoryPurpleContainer),
      categoryTeal: l(categoryTeal, other.categoryTeal),
      categoryTealContainer: l(categoryTealContainer, other.categoryTealContainer),
      categorySlate: l(categorySlate, other.categorySlate),
      categorySlateContainer: l(categorySlateContainer, other.categorySlateContainer),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSemanticColors &&
        other.budgetSafe == budgetSafe &&
        other.onBudgetSafe == onBudgetSafe &&
        other.budgetSafeContainer == budgetSafeContainer &&
        other.onBudgetSafeContainer == onBudgetSafeContainer &&
        other.budgetWarning == budgetWarning &&
        other.onBudgetWarning == onBudgetWarning &&
        other.budgetWarningContainer == budgetWarningContainer &&
        other.onBudgetWarningContainer == onBudgetWarningContainer &&
        other.budgetOver == budgetOver &&
        other.onBudgetOver == onBudgetOver &&
        other.budgetOverContainer == budgetOverContainer &&
        other.onBudgetOverContainer == onBudgetOverContainer &&
        other.income == income &&
        other.onIncome == onIncome &&
        other.incomeContainer == incomeContainer &&
        other.onIncomeContainer == onIncomeContainer &&
        other.expense == expense &&
        other.onExpense == onExpense &&
        other.expenseContainer == expenseContainer &&
        other.onExpenseContainer == onExpenseContainer &&
        other.categoryEmerald == categoryEmerald &&
        other.categoryEmeraldContainer == categoryEmeraldContainer &&
        other.categoryIndigo == categoryIndigo &&
        other.categoryIndigoContainer == categoryIndigoContainer &&
        other.categoryAmber == categoryAmber &&
        other.categoryAmberContainer == categoryAmberContainer &&
        other.categoryCyan == categoryCyan &&
        other.categoryCyanContainer == categoryCyanContainer &&
        other.categoryBlue == categoryBlue &&
        other.categoryBlueContainer == categoryBlueContainer &&
        other.categoryRose == categoryRose &&
        other.categoryRoseContainer == categoryRoseContainer &&
        other.categoryPurple == categoryPurple &&
        other.categoryPurpleContainer == categoryPurpleContainer &&
        other.categoryTeal == categoryTeal &&
        other.categoryTealContainer == categoryTealContainer &&
        other.categorySlate == categorySlate &&
        other.categorySlateContainer == categorySlateContainer;
  }

  @override
  int get hashCode => Object.hashAll([
    budgetSafe,
    onBudgetSafe,
    budgetSafeContainer,
    onBudgetSafeContainer,
    budgetWarning,
    onBudgetWarning,
    budgetWarningContainer,
    onBudgetWarningContainer,
    budgetOver,
    onBudgetOver,
    budgetOverContainer,
    onBudgetOverContainer,
    income,
    onIncome,
    incomeContainer,
    onIncomeContainer,
    expense,
    onExpense,
    expenseContainer,
    onExpenseContainer,
    categoryEmerald,
    categoryEmeraldContainer,
    categoryIndigo,
    categoryIndigoContainer,
    categoryAmber,
    categoryAmberContainer,
    categoryCyan,
    categoryCyanContainer,
    categoryBlue,
    categoryBlueContainer,
    categoryRose,
    categoryRoseContainer,
    categoryPurple,
    categoryPurpleContainer,
    categoryTeal,
    categoryTealContainer,
    categorySlate,
    categorySlateContainer,
  ]);
}
