import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/widgets/state_views.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.libraryTitle)),
      body: const EmptyView(
        title: AppStrings.libraryEmptyTitle,
        subtitle: AppStrings.libraryEmptySubtitle,
        icon: Symbols.library_books,
      ),
    );
  }
}
