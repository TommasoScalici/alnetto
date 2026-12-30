import 'package:alnetto/features/expenses/presentation/widgets/expense_icon_picker_sheet.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_quick_actions_sheet.dart';
import 'package:alnetto/previews/app_preview_host.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Preview for the PRO expense icon picker modal bottom sheet.
@AlNettoPreview(name: 'Expense Icon Picker Sheet', group: 'Expenses')
Widget previewExpenseIconPickerSheet(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.sheet(
    variant: variant,
    child: const ExpenseIconPickerSheet(
      currentExplicitIconKey: null,
      autoDetectedIconKey: 'spotify',
      primaryCategoryIconKey: 'subscriptions',
      primaryCategoryColorKey: 'indigo',
    ),
  );
}

/// Preview for the long-press contextual expense quick actions bottom sheet.
@AlNettoPreview(name: 'Expense Quick Actions Sheet', group: 'Expenses')
Widget previewExpenseQuickActionsSheet(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.sheet(
    variant: variant,
    child: ExpenseQuickActionsSheet(
      expense: kFixtureExpenseElectricityVariable,
      referenceDate: kFixtureReferenceDate,
      expenseIconKey: 'enel',
      categoryIconKey: 'bolt',
      categoryColorKey: 'amber',
    ),
  );
}
