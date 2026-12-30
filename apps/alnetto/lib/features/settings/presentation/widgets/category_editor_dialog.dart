import 'dart:async';

import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/features/settings/presentation/widgets/category_color_picker.dart';
import 'package:alnetto/features/settings/presentation/widgets/category_icon_picker.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Callback signature for saving category modifications.
typedef CategorySaveCallback = FutureOr<void> Function({
  required String name,
  required String iconKey,
  required String colorKey,
});

/// Material 3 modal dialog to create or edit a category.
class CategoryEditorDialog extends StatefulWidget {
  /// Creates a [CategoryEditorDialog].
  const CategoryEditorDialog({
    required this.onSave,
    super.key,
    this.category,
    this.existingCategories = const [],
  });

  /// The category to edit, or `null` to create a new one.
  final Category? category;

  /// Existing categories checked to prevent duplicate category names.
  final Iterable<Category> existingCategories;

  /// Callback invoked when confirmed.
  final CategorySaveCallback onSave;

  /// Shows the dialog in an alert dialog.
  static Future<void> show(
    BuildContext context, {
    required CategorySaveCallback onSave,
    Category? category,
    Iterable<Category> existingCategories = const [],
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => CategoryEditorDialog(
        category: category,
        existingCategories: existingCategories,
        onSave: onSave,
      ),
    );
  }

  @override
  State<CategoryEditorDialog> createState() => _CategoryEditorDialogState();
}

class _CategoryEditorDialogState extends State<CategoryEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late String _selectedIconKey;
  late String _selectedColorKey;
  bool _isSaving = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _selectedIconKey = widget.category != null
        ? AppCategoryIcons.canonicalKey(widget.category!.iconKey)
        : AppCategoryIcons.supportedKeys.first;
    _selectedColorKey = widget.category != null
        ? AppCategoryColors.canonicalKey(widget.category!.colorKey)
        : AppCategoryColors.supportedKeys.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool _isDuplicateName(String trimmedName) {
    final normalized = trimmedName.toLowerCase();
    for (final existing in widget.existingCategories) {
      if (existing.id == widget.category?.id) continue;
      if (existing.name.trim().toLowerCase() == normalized) {
        return true;
      }
    }
    return false;
  }

  Future<void> _submit() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _submitError = null;
    });

    try {
      await widget.onSave(
        name: _nameController.text.trim(),
        iconKey: _selectedIconKey,
        colorKey: _selectedColorKey,
      );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on AppFailureException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _submitError = context.localizeFailure(e.failure);
      });
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _submitError = context.localizeFailure(UnexpectedFailure(message: e.toString(), cause: e));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isEditing = widget.category != null;

    return AlertDialog(
      title: Text(isEditing ? l10n.categoryEditorEditTitle : l10n.categoryEditorNewTitle),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  autofocus: !isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: l10n.categoryEditorNameLabel),
                  onChanged: (_) {
                    if (_submitError != null) {
                      setState(() => _submitError = null);
                    }
                  },
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) {
                      return l10n.categoryEditorNameRequired;
                    }
                    if (_isDuplicateName(trimmed)) {
                      return l10n.categoryEditorNameDuplicate;
                    }
                    return null;
                  },
                ),
                if (_submitError != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _submitError!,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Text(l10n.categoryEditorIconSection, style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                CategoryIconPicker(
                  selectedKey: _selectedIconKey,
                  onSelected: (key) => setState(() => _selectedIconKey = key),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.categoryEditorColorSection, style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                if (AppCategoryIcons.isBrand(_selectedIconKey))
                  CategoryBrandColorPreview(
                    iconKey: _selectedIconKey,
                    colorKey: _selectedColorKey,
                    hint: l10n.categoryEditorBrandColorAutomaticHint,
                  )
                else
                  CategoryColorPicker(
                    selectedKey: _selectedColorKey,
                    onSelected: (key) => setState(() => _selectedColorKey = key),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
            minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
          ),
          child: Text(l10n.categoryEditorCancelAction),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _submit,
          style: FilledButton.styleFrom(
            minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
          ),
          child: Text(l10n.categoryEditorSaveAction),
        ),
      ],
    );
  }
}
