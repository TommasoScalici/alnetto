import 'package:flutter/material.dart';

/// Screen for managing custom and pre-seeded expense categories.
class CategoriesScreen extends StatelessWidget {
  /// Creates a [CategoriesScreen].
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categorie')),
      body: const Center(child: Text('Gestione Categorie')),
    );
  }
}
