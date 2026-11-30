import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_icon.dart';

import '../../l10n/generated/app_localizations.dart';
import '../recipes/recipe_grid.dart';
import '../recipes/recipe_repository.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final repo = ref.watch(recipeRepositoryProvider);
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: t.searchHint,
            border: InputBorder.none,
            prefixIcon: const Padding(
              padding: EdgeInsets.all(12),
              child: AppIcon(TablerIcon.search),
            ),
          ),
          onSubmitted: (value) => setState(() => _query = value.trim()),
        ),
      ),
      body: PagedRecipeGrid(
        key: ValueKey(_query),
        load: (cursor) => repo.search(_query, cursor: cursor),
        empty: t.searchEmpty,
      ),
    );
  }
}
