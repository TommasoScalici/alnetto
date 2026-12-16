import 'package:alnetto/features/dashboard/presentation/widgets/dashboard_display_mode_toggle.dart';
import 'package:alnetto/previews/app_preview_host.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Multi-preview for [DashboardDisplayModeToggle] in Accrual mode.
@AlNettoPreview(name: 'Display Mode Toggle — Accrual', group: 'Dashboard')
Widget previewDisplayModeToggleAccrual(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.card(
    variant: variant,
    child: DashboardDisplayModeToggle(mode: DashboardDisplayMode.accrual, onModeChanged: (_) {}),
  );
}

/// Multi-preview for [DashboardDisplayModeToggle] in Cash Flow mode.
@AlNettoPreview(name: 'Display Mode Toggle — Cash Flow', group: 'Dashboard')
Widget previewDisplayModeToggleCashFlow(BuildContext context, PreviewVariant variant) {
  return AppPreviewHost.card(
    variant: variant,
    child: DashboardDisplayModeToggle(mode: DashboardDisplayMode.cashFlow, onModeChanged: (_) {}),
  );
}
