import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/expenses/presentation/widgets/expense_form_card.dart';
import 'package:material_ui/material_ui.dart';

/// Form card providing a text input field for optional notes.
class ExpenseNotesCard extends StatelessWidget {
  /// Creates an [ExpenseNotesCard].
  const ExpenseNotesCard({required this.controller, required this.onChanged, super.key});

  /// The text editing controller driving the notes field.
  final TextEditingController controller;

  /// Callback when notes text is modified.
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ExpenseFormCard(
      child: TextFormField(
        key: const Key('expense_form_notes_text_field'),
        controller: controller,
        minLines: 2,
        maxLines: 4,
        decoration: InputDecoration(
          labelText: l10n.expenseFormNotesLabel,
          hintText: l10n.expenseFormNotesHint,
          hintMaxLines: 2,
          alignLabelWithHint: true,
        ),
        onChanged: onChanged,
      ),
    );
  }
}
