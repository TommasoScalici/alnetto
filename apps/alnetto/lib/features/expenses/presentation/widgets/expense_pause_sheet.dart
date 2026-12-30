import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/utils/safe_date_picker_bounds.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Modal bottom sheet allowing users to pause an expense either indefinitely or until a scheduled date.
class ExpensePauseSheet extends StatefulWidget {
  /// Creates an [ExpensePauseSheet].
  const ExpensePauseSheet({required this.referenceDate, super.key});

  /// Reference date used to compute scheduled pause bounds.
  final DateTime referenceDate;

  /// Displays the modal sheet and returns the pause parameters, or null if dismissed.
  static Future<({bool confirmed, DateTime? untilDate})?> show(
    BuildContext context, {
    required DateTime referenceDate,
  }) {
    return showModalBottomSheet<({bool confirmed, DateTime? untilDate})>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => ExpensePauseSheet(referenceDate: referenceDate),
    );
  }

  @override
  State<ExpensePauseSheet> createState() => _ExpensePauseSheetState();
}

class _ExpensePauseSheetState extends State<ExpensePauseSheet> {
  bool _isScheduled = false;
  DateTime? _scheduledDate;

  Future<void> _pickDate() async {
    final now = widget.referenceDate;
    final initial = _scheduledDate ?? now.add(const Duration(days: 30));
    final bounds = resolveSafeDatePickerBounds(
      initialDate: initial,
      minDate: now.add(const Duration(days: 1)),
      maxDate: now.add(const Duration(days: 365 * 3)),
    );
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: bounds.firstDate,
      lastDate: bounds.lastDate,
    );
    if (picked != null && mounted) {
      setState(() {
        _scheduledDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: AppSpacing.lg,
            bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: AppSpacing.badgeLg,
                    height: AppSpacing.badgeLg,
                    decoration: BoxDecoration(color: c.tertiaryContainer, shape: BoxShape.circle),
                    child: Icon(
                      Icons.pause_circle_outline_rounded,
                      color: c.onTertiaryContainer,
                      size: AppSpacing.iconMd,
                    ),
                  ),
                  AppSpacing.gapHMd,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.expenseDetailPauseSheetTitle,
                          style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        AppSpacing.gapVXs,
                        Text(
                          l10n.expenseDetailPauseSheetSubtitle,
                          style: context.text.bodySmall?.copyWith(color: c.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              AppSpacing.gapVLg,
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment<bool>(
                    value: false,
                    label: Text(l10n.expenseDetailPauseIndefinite),
                    icon: const Icon(Icons.all_inclusive_rounded),
                  ),
                  ButtonSegment<bool>(
                    value: true,
                    label: Text(l10n.expenseDetailPauseScheduled),
                    icon: const Icon(Icons.event_rounded),
                  ),
                ],
                selected: {_isScheduled},
                onSelectionChanged: (selection) => setState(() => _isScheduled = selection.first),
              ),
              if (_isScheduled) ...[
                AppSpacing.gapVSm,
                OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today_rounded),
                  label: Text(
                    _scheduledDate != null
                        ? DateFormat.yMMMd(Localizations.localeOf(context).toString())
                              .format(_scheduledDate!)
                        : l10n.expenseDetailPauseDateLabel,
                  ),
                ),
              ],
              AppSpacing.gapVLg,
              FilledButton(
                onPressed: (_isScheduled && _scheduledDate == null)
                    ? null
                    : () {
                        Navigator.of(
                          context,
                        ).pop((confirmed: true, untilDate: _isScheduled ? _scheduledDate : null));
                      },
                child: Text(l10n.expenseDetailPauseConfirm),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
