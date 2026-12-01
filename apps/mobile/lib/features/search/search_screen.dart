import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_icon.dart';
import '../../l10n/generated/app_localizations.dart';
import '../recipes/domain.dart';
import '../recipes/recipe_grid.dart';
import '../recipes/recipe_repository.dart';
import 'search_filters.dart';

final _taxonomyProvider = FutureProvider((ref) => ref.watch(recipeRepositoryProvider).taxonomy());

enum _Mode { recipes, pantry }

/// Search with the same filters as the web (category, diet, difficulty, time, sort), plus a
/// "what can I make with what I have" mode.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  _Mode _mode = _Mode.recipes;
  String _query = '';
  SearchFilters _filters = const SearchFilters();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    final result = await showModalBottomSheet<SearchFilters>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _FilterSheet(initial: _filters),
    );
    if (result != null && mounted) setState(() => _filters = result);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final repo = ref.watch(recipeRepositoryProvider);
    final pantry = _mode == _Mode.pantry;
    return Scaffold(
      appBar: AppBar(title: Text(t.tabSearch)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SegmentedButton<_Mode>(
              segments: [
                ButtonSegment(
                  value: _Mode.recipes,
                  label: Text(t.searchModeRecipes),
                  icon: const AppIcon(TablerIcon.search, size: 18),
                ),
                ButtonSegment(
                  value: _Mode.pantry,
                  label: Text(t.searchModePantry),
                  icon: const AppIcon(TablerIcon.pantry, size: 18),
                ),
              ],
              selected: {_mode},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() {
                _mode = s.first;
                _query = '';
                _controller.clear();
              }),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: pantry ? t.pantryHint : t.searchHint,
                      prefixIcon: const Padding(
                        padding: EdgeInsets.all(12),
                        child: AppIcon(TablerIcon.search),
                      ),
                    ),
                    onSubmitted: (value) => setState(() => _query = value.trim()),
                  ),
                ),
                if (!pantry) ...[
                  const SizedBox(width: 8),
                  Badge(
                    isLabelVisible: _filters.activeCount > 0,
                    label: Text('${_filters.activeCount}'),
                    child: IconButton.filledTonal(
                      tooltip: _filters.activeCount > 0
                          ? t.filtersCount(_filters.activeCount)
                          : t.filters,
                      onPressed: _openFilters,
                      iconSize: 24,
                      constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
                      icon: const AppIcon(TablerIcon.filter),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (!pantry && _filters.activeCount > 0)
            _ActiveFilters(filters: _filters, onChanged: (f) => setState(() => _filters = f)),
          Expanded(
            child: pantry
                ? _PantryResults(key: ValueKey(_query), text: _query)
                : PagedRecipeGrid(
                    key: ValueKey((_query, _filters)),
                    load: (cursor) => repo.search(_query, filters: _filters, cursor: cursor),
                    empty: t.searchEmpty,
                  ),
          ),
        ],
      ),
    );
  }
}

/// The active filters as removable chips under the search field.
class _ActiveFilters extends ConsumerWidget {
  const _ActiveFilters({required this.filters, required this.onChanged});
  final SearchFilters filters;
  final ValueChanged<SearchFilters> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final taxonomy = ref.watch(_taxonomyProvider).value;
    String labelOf(List<TaxonomyOption>? options, String value) =>
        options?.where((o) => o.value == value).firstOrNull?.label ?? value;
    final chips = <(String, SearchFilters)>[
      if (filters.category != null)
        (labelOf(taxonomy?.categories, filters.category!), filters.copyWith(category: () => null)),
      for (final d in filters.diets)
        (labelOf(taxonomy?.diets, d), filters.copyWith(diets: {...filters.diets}..remove(d))),
      if (filters.difficulty != null)
        (_difficultyLabel(t, filters.difficulty!), filters.copyWith(difficulty: () => null)),
      if (filters.maxMinutes != null)
        (t.upToMinutes(filters.maxMinutes!), filters.copyWith(maxMinutes: () => null)),
      if (filters.sort != SortOrder.popular)
        (_sortLabel(t, filters.sort), filters.copyWith(sort: SortOrder.popular)),
    ];
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final (label, without) in chips)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: InputChip(
                label: Text(label),
                onDeleted: () => onChanged(without),
                deleteIcon: const AppIcon(TablerIcon.close, size: 16),
                deleteButtonTooltipMessage: t.removeFilter(label),
              ),
            ),
        ],
      ),
    );
  }
}

String _difficultyLabel(AppLocalizations t, Difficulty d) => switch (d) {
  Difficulty.easy => t.difficultyEasy,
  Difficulty.medium => t.difficultyMedium,
  Difficulty.hard => t.difficultyHard,
};

String _sortLabel(AppLocalizations t, SortOrder s) => switch (s) {
  SortOrder.popular => t.sortPopular,
  SortOrder.newest => t.sortNewest,
  SortOrder.trending => t.sortTrending,
};

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet({required this.initial});
  final SearchFilters initial;

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late SearchFilters _f = widget.initial;

  void _set(SearchFilters f) {
    HapticFeedback.selectionClick();
    setState(() => _f = f);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final taxonomy = ref.watch(_taxonomyProvider);
    Widget section(String title, Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
    Widget chips(List<Widget> children) => Wrap(spacing: 8, runSpacing: 8, children: children);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scroll) => Column(
        children: [
          Expanded(
            child: ListView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              children: [
                Text(t.filters, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 16),
                section(
                  t.filterSort,
                  chips([
                    for (final s in SortOrder.values)
                      ChoiceChip(
                        label: Text(_sortLabel(t, s)),
                        selected: _f.sort == s,
                        onSelected: (_) => _set(_f.copyWith(sort: s)),
                      ),
                  ]),
                ),
                section(
                  t.filterCategory,
                  taxonomy.when(
                    data: (tx) => chips([
                      ChoiceChip(
                        label: Text(t.anyOption),
                        selected: _f.category == null,
                        onSelected: (_) => _set(_f.copyWith(category: () => null)),
                      ),
                      for (final c in tx.categories)
                        ChoiceChip(
                          label: Text(c.label),
                          selected: _f.category == c.value,
                          onSelected: (_) => _set(_f.copyWith(category: () => c.value)),
                        ),
                    ]),
                    loading: () => const LinearProgressIndicator(),
                    error: (_, _) => Text(t.errorGeneric),
                  ),
                ),
                section(
                  t.filterDiet,
                  taxonomy.when(
                    data: (tx) => chips([
                      for (final d in tx.diets)
                        FilterChip(
                          label: Text(d.label),
                          selected: _f.diets.contains(d.value),
                          onSelected: (on) => _set(
                            _f.copyWith(
                              diets: on ? {..._f.diets, d.value} : ({..._f.diets}..remove(d.value)),
                            ),
                          ),
                        ),
                    ]),
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                  ),
                ),
                section(
                  t.filterDifficulty,
                  chips([
                    ChoiceChip(
                      label: Text(t.anyOption),
                      selected: _f.difficulty == null,
                      onSelected: (_) => _set(_f.copyWith(difficulty: () => null)),
                    ),
                    for (final d in Difficulty.values)
                      ChoiceChip(
                        label: Text(_difficultyLabel(t, d)),
                        selected: _f.difficulty == d,
                        onSelected: (_) => _set(_f.copyWith(difficulty: () => d)),
                      ),
                  ]),
                ),
                section(
                  t.filterTime,
                  chips([
                    ChoiceChip(
                      label: Text(t.anyOption),
                      selected: _f.maxMinutes == null,
                      onSelected: (_) => _set(_f.copyWith(maxMinutes: () => null)),
                    ),
                    for (final m in SearchFilters.times)
                      ChoiceChip(
                        label: Text(t.upToMinutes(m)),
                        selected: _f.maxMinutes == m,
                        onSelected: (_) => _set(_f.copyWith(maxMinutes: () => m)),
                      ),
                  ]),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => _set(const SearchFilters()),
                    child: Text(t.clearFilters),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                      onPressed: () => Navigator.of(context).pop(_f),
                      child: Text(t.showResults),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Recipes ranked by how many of your ingredients they use and how few they are missing.
class _PantryResults extends ConsumerWidget {
  const _PantryResults({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final have = splitIngredients(text);
    if (have.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(t.pantryIntro, textAlign: TextAlign.center),
        ),
      );
    }
    final theme = Theme.of(context);
    return FutureBuilder(
      future: ref.read(recipeRepositoryProvider).byIngredients(have),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text(t.errorGeneric));
        final page = snapshot.data;
        if (page == null) return const Center(child: CircularProgressIndicator());
        if (page.items.isEmpty) return Center(child: Text(t.pantryNone));
        return LayoutBuilder(
          builder: (context, constraints) => GridView.builder(
            padding: EdgeInsets.fromLTRB(12, 8, 12, 24 + MediaQuery.paddingOf(context).bottom),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: (constraints.maxWidth / 320).floor().clamp(1, 4),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.8,
            ),
            itemCount: page.items.length,
            itemBuilder: (context, i) {
              final m = page.items[i];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: RecipeCard(recipe: m.recipe)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                    child: Text(
                      '${t.pantryUses(m.matched.join(', '))} · '
                      '${m.missing == 0 ? t.pantryMissingNone : t.pantryMissing(m.missing)}',
                      style: theme.textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
