import 'package:alnetto/features/dashboard/presentation/widgets/monthly_income_override_sheet.dart';
import 'package:alnetto/previews/app_preview_host.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// 1. Preview for configuring a new income override on top of base salary.
@AlNettoPreview(name: 'Income Override Sheet — New', group: 'Income')
Widget previewIncomeOverrideSheetNew(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.sheet(
    variant: variant,
    child: MonthlyIncomeOverrideSheet(
      yearMonth: YearMonth(2026, 11),
      baseIncome: IncomeFixtures.referenceBaseIncome,
      onSave: (amount, notes) {},
    ),
  );
}

/// 2. Preview for editing an existing income override with notes and reset option.
@AlNettoPreview(name: 'Income Override Sheet — Overridden', group: 'Income')
Widget previewIncomeOverrideSheetOverridden(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.sheet(
    variant: variant,
    child: MonthlyIncomeOverrideSheet(
      yearMonth: YearMonth(2026, 12),
      baseIncome: IncomeFixtures.referenceBaseIncome,
      currentOverride: IncomeFixtures.referenceOverrideDec,
      onSave: (amount, notes) {},
      onResetToBase: () {},
    ),
  );
}
