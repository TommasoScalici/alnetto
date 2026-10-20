import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Screen for managing application preferences, budget, categories, and backup.
class SettingsScreen extends StatelessWidget {
  /// Creates a [SettingsScreen].
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.navSettings)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: const Text('Categorie'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.go('/settings/categories'),
          ),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: Text(context.l10n.homeOpenShowcaseButton),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.go('/settings/design-system'),
          ),
        ],
      ),
    );
  }
}
