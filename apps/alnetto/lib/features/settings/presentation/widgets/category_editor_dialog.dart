import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

/// Callback signature for saving category modifications.
typedef CategorySaveCallback = void Function({
  required String name,
  required String iconKey,
  required String colorKey,
});

/// Material 3 modal dialog to create or edit a category.
class CategoryEditorDialog extends StatefulWidget {
  /// Creates a [CategoryEditorDialog].
  const CategoryEditorDialog({required this.onSave, super.key, this.category});

  /// The category to edit, or `null` to create a new one.
  final Category? category;

  /// Callback invoked when confirmed.
  final CategorySaveCallback onSave;

  /// Shows the dialog in an alert dialog.
  static Future<void> show(
    BuildContext context, {
    required CategorySaveCallback onSave,
    Category? category,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => CategoryEditorDialog(category: category, onSave: onSave),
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

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _selectedIconKey = widget.category?.iconKey ?? AppCategoryIcons.supportedKeys.first;
    _selectedColorKey = widget.category?.colorKey ?? AppCategoryColors.supportedKeys.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    widget.onSave(
      name: _nameController.text.trim(),
      iconKey: _selectedIconKey,
      colorKey: _selectedColorKey,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isEditing = widget.category != null;

    return AlertDialog(
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.brLg),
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
                  decoration: InputDecoration(
                    labelText: l10n.categoryEditorNameLabel,
                    border: const OutlineInputBorder(borderRadius: AppRadii.brMd),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.categoryEditorNameRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.categoryEditorIconSection, style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                _IconPicker(
                  selectedKey: _selectedIconKey,
                  onSelected: (key) => setState(() => _selectedIconKey = key),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.categoryEditorColorSection, style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                _ColorPicker(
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
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          child: Text(l10n.categoryEditorCancelAction),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
          child: Text(l10n.categoryEditorSaveAction),
        ),
      ],
    );
  }
}

class _IconPicker extends StatelessWidget {
  const _IconPicker({required this.selectedKey, required this.onSelected});

  final String selectedKey;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final key in AppCategoryIcons.supportedKeys)
          Semantics(
            button: true,
            selected: key == selectedKey,
            label: key,
            child: InkWell(
              onTap: () => onSelected(key),
              borderRadius: AppRadii.brSm,
              child: Container(
                width: AppSpacing.minTouchTarget,
                height: AppSpacing.minTouchTarget,
                decoration: BoxDecoration(
                  color: key == selectedKey
                      ? theme.colorScheme.primaryContainer
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: AppRadii.brSm,
                  border: Border.all(
                    color: key == selectedKey ? theme.colorScheme.primary : Colors.transparent,
                    width: AppSpacing.borderThick,
                  ),
                ),
                child: Icon(
                  AppCategoryIcons.resolve(key),
                  color: key == selectedKey
                      ? theme.colorScheme.onPrimaryContainer
                      : theme.colorScheme.onSurfaceVariant,
                  size: AppSpacing.iconXl,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ColorPicker extends StatelessWidget {
  const _ColorPicker({required this.selectedKey, required this.onSelected});

  final String selectedKey;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final key in AppCategoryColors.supportedKeys)
          _ColorTile(colorKey: key, isSelected: key == selectedKey, onTap: () => onSelected(key)),
      ],
    );
  }
}

class _ColorTile extends StatelessWidget {
  const _ColorTile({required this.colorKey, required this.isSelected, required this.onTap});

  final String colorKey;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pair = AppCategoryColors.fromContext(context, colorKey);

    return Semantics(
      button: true,
      selected: isSelected,
      label: colorKey,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.brSm,
        child: Container(
          width: AppSpacing.minTouchTarget,
          height: AppSpacing.minTouchTarget,
          decoration: BoxDecoration(
            color: pair.container,
            borderRadius: AppRadii.brSm,
            border: Border.all(
              color: isSelected ? pair.foreground : Colors.transparent,
              width: AppSpacing.borderThick,
            ),
          ),
          child: isSelected
              ? Icon(Icons.check_rounded, color: pair.foreground, size: AppSpacing.iconLg)
              : null,
        ),
      ),
    );
  }
}
