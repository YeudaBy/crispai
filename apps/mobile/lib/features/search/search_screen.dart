import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/controls.dart';
import '../../app/drawing.dart';
import '../../app/durations.dart';
import '../../app/feedback.dart';
import '../../app/palette.dart';
import '../../app/steam_loader.dart';
import '../../l10n/generated/app_localizations.dart';
import '../recipes/domain.dart';
import '../recipes/recipe_grid.dart';
import '../recipes/recipe_repository.dart';
import 'category_row.dart';
import 'search_filters.dart';

/// Categories and diets, loaded once and shared by search and home.
final taxonomyProvider = FutureProvider((ref) => ref.watch(recipeRepositoryProvider).taxonomy());

enum _Mode { recipes, pantry }

/// Search with the same filters as the web (category, diet, difficulty, time), plus a
/// "what can I make with what I have" mode.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initial, this.query});

  /// Filters from the link that opened the page (a category or a quick filter on home).
  final SearchFilters? initial;

  /// Words from a website search link (/search?q=…).
  final String? query;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final _controller = TextEditingController(text: _initialQuery(widget.query));
  _Mode _mode = _Mode.recipes;
  late String _query = _initialQuery(widget.query);
  late SearchFilters _filters = widget.initial ?? const SearchFilters();

  static String _initialQuery(String? query) {
    final words = query?.trim() ?? '';
    return words.length > 100 ? words.substring(0, 100) : words;
  }

  // The search tab stays alive in the background, so a new link from home arrives here.
  @override
  void didUpdateWidget(SearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final initial = widget.initial;
    final query = widget.query;
    final newFilters = initial != null && initial != oldWidget.initial;
    final newQuery = query != null && query != oldWidget.query;
    if (newFilters || newQuery) {
      _mode = _Mode.recipes;
      _query = _initialQuery(query);
      _controller.text = _query;
      _filters = initial ?? const SearchFilters();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    final result = await showModalBottomSheet<SearchFilters>(
      context: context,
      // Above the nav bar, which would otherwise cover the sheet's buttons.
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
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
            child: AppSegmented<_Mode>(
              value: _mode,
              options: [
                (_Mode.recipes, t.searchModeRecipes, const AppIcon(TablerIcon.search, size: 18)),
                (_Mode.pantry, t.searchModePantry, const AppIcon(TablerIcon.pantry, size: 18)),
              ],
              onChanged: (mode) => setState(() {
                _mode = mode;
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
                  _FilterButton(count: _filters.activeCount, onPressed: _openFilters),
                ],
              ],
            ),
          ),
          if (!pantry && _filters.activeCount > 0)
            _ActiveFilters(filters: _filters, onChanged: (f) => setState(() => _filters = f)),
          if (!pantry)
            _SortPill(
              value: _filters.sort,
              onChanged: (sort) => setState(() => _filters = _filters.copyWith(sort: sort)),
            ),
          Expanded(
            child: pantry
                ? _PantryResults(key: ValueKey(_query), text: _query)
                : PagedRecipeGrid(
                    key: ValueKey((_query, _filters)),
                    load: (cursor) => repo.search(_query, filters: _filters, cursor: cursor),
                    empty: t.searchEmpty,
                    emptyBody: t.searchEmptyBody,
                    emptyArt: EmptyArt.search,
                  ),
          ),
        ],
      ),
    );
  }
}

/// "Sort: most popular" above the results, at the end of the row. A tap opens the orders as a
/// menu; the pick reloads the results.
class _SortPill extends StatelessWidget {
  const _SortPill({required this.value, required this.onChanged});
  final SortOrder value;
  final ValueChanged<SortOrder> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 4),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: MenuAnchor(
          alignmentOffset: const Offset(0, 4),
          menuChildren: [
            for (final o in SortOrder.values)
              MenuItemButton(
                leadingIcon: o == value
                    ? AppIcon(TablerIcon.tick, size: 18, color: p.accent)
                    : const SizedBox(width: 18),
                style: const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(200, 48))),
                onPressed: () {
                  if (o == value) return;
                  AppFeedback.tick();
                  onChanged(o);
                },
                child: Text(sortLabel(t, o)),
              ),
          ],
          builder: (context, menu, _) => Material(
            color: p.surface2,
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => menu.isOpen ? menu.close() : menu.open(),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 10, 0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIcon(TablerIcon.sort, size: 18, color: p.inkSoft),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          t.sortPill(sortLabel(t, value)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Heebo',
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: p.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      AppIcon(TablerIcon.chevronDown, size: 18, color: p.inkMuted),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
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
    final taxonomy = ref.watch(taxonomyProvider).value;
    String labelOf(List<TaxonomyOption>? options, String value) =>
        options?.where((o) => o.value == value).firstOrNull?.label ?? value;
    final chips = <(String, SearchFilters)>[
      if (filters.category != null)
        (labelOf(taxonomy?.categories, filters.category!), filters.copyWith(category: () => null)),
      if (filters.cuisine != null)
        (labelOf(taxonomy?.cuisines, filters.cuisine!), filters.copyWith(cuisine: () => null)),
      for (final d in filters.diets)
        (labelOf(taxonomy?.diets, d), filters.copyWith(diets: {...filters.diets}..remove(d))),
      if (filters.difficulty != null)
        (difficultyLabel(t, filters.difficulty!), filters.copyWith(difficulty: () => null)),
      if (filters.maxMinutes != null)
        (t.upTo(formatMinutes(t, filters.maxMinutes!)), filters.copyWith(maxMinutes: () => null)),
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
              child: _RemovableChip(
                label: label,
                removeLabel: t.removeFilter(label),
                onRemove: () => onChanged(without),
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet({required this.initial});
  final SearchFilters initial;

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late SearchFilters _f = widget.initial;

  void _set(SearchFilters f) {
    AppFeedback.tick();
    setState(() => _f = f);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final taxonomy = ref.watch(taxonomyProvider);
    Widget section(String title, Widget child, {String? hint}) => Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          if (hint != null) ...[
            const SizedBox(height: 2),
            Text(
              hint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppPalette.of(theme.brightness).inkMuted,
              ),
            ),
          ],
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
                  t.sortBy,
                  chips([
                    for (final o in SortOrder.values)
                      AppChip(
                        label: sortLabel(t, o),
                        selected: _f.sort == o,
                        onSelected: (_) => _set(_f.copyWith(sort: o)),
                      ),
                  ]),
                ),
                section(
                  t.filterCategory,
                  taxonomy.when(
                    data: (tx) => CategoryRow(
                      options: [for (final c in tx.categories) (c.value, c.label)],
                      value: _f.category,
                      anyLabel: t.anyCategory,
                      bleed: 20,
                      // The row gives its own haptic tick.
                      onChanged: (slug) => setState(() => _f = _f.copyWith(category: () => slug)),
                    ),
                    loading: () => const SizedBox(height: 108),
                    error: (_, _) => Text(t.errorGeneric),
                  ),
                ),
                section(
                  t.filterDiet,
                  taxonomy.when(
                    data: (tx) => chips([
                      for (final d in tx.diets)
                        AppChip(
                          label: d.label,
                          selected: _f.diets.contains(d.value),
                          // Several diets can be on at once; the tick says so.
                          multiple: true,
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
                  _DifficultySlider(
                    value: _f.difficulty,
                    onChanged: (d) => _set(_f.copyWith(difficulty: () => d)),
                  ),
                ),
                section(
                  t.filterTime,
                  chips([
                    AppChip(
                      label: t.anyOption,
                      selected: _f.maxMinutes == null,
                      onSelected: (_) => _set(_f.copyWith(maxMinutes: () => null)),
                    ),
                    for (final m in SearchFilters.times)
                      AppChip(
                        label: t.upTo(formatMinutes(t, m)),
                        selected: _f.maxMinutes == m,
                        onSelected: (_) => _set(_f.copyWith(maxMinutes: () => m)),
                      ),
                  ]),
                  hint: t.filterTimeHint,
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
                  ShadButton.ghost(
                    foregroundColor: AppPalette.of(Theme.of(context).brightness).inkSoft,
                    onPressed: () => _set(const SearchFilters()),
                    child: Text(t.clearFilters),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ShadButton(
                      width: double.infinity,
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
        if (page == null) return const CenteredLoader();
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

/// The filter sheet's button, with the number of active filters on its corner.
class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.count, required this.onPressed});
  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final label = count > 0 ? t.filtersCount(count) : t.filters;
    return Semantics(
      button: true,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ShadButton.outline(
            width: 52,
            height: 52,
            padding: EdgeInsets.zero,
            onPressed: onPressed,
            child: AppIcon(TablerIcon.filter, color: p.ink),
          ),
          if (count > 0)
            PositionedDirectional(
              top: -6,
              end: -6,
              child: Container(
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                padding: const EdgeInsets.symmetric(horizontal: 5),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: p.accent,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: p.bg, width: 2),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontFamily: 'Heebo',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                    color: p.accentInk,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// An active filter under the search field; tapping it removes the filter.
class _RemovableChip extends StatelessWidget {
  const _RemovableChip({required this.label, required this.removeLabel, required this.onRemove});
  final String label;
  final String removeLabel;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    return Semantics(
      button: true,
      label: removeLabel,
      onTap: onRemove,
      excludeSemantics: true,
      child: TapTarget(
        onTap: onRemove,
        child: Container(
          height: 36,
          padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 10, 0),
          decoration: BoxDecoration(
            color: p.surface2,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: p.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(fontFamily: 'Heebo', fontSize: 14, color: p.ink, height: 1.2),
              ),
              const SizedBox(width: 6),
              AppIcon(TablerIcon.close, size: 16, color: p.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}

const double _sliderOverlayRadius = 24;

/// Difficulty as a four-stop slider: any, easy, medium, hard. Runs right to left in Hebrew.
class _DifficultySlider extends StatelessWidget {
  const _DifficultySlider({required this.value, required this.onChanged});
  final Difficulty? value;
  final ValueChanged<Difficulty?> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final stops = <Difficulty?>[null, ...Difficulty.values];
    String labelOf(Difficulty? d) => d == null ? t.anyOption : difficultyLabel(t, d);
    final index = stops.indexOf(value);
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            activeTrackColor: p.ink,
            inactiveTrackColor: p.line,
            activeTickMarkColor: p.bg,
            inactiveTickMarkColor: p.lineStrong,
            thumbColor: p.ink,
            overlayColor: p.ink.withValues(alpha: 0.08),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 11, elevation: 1),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: _sliderOverlayRadius),
            tickMarkShape: const RoundSliderTickMarkShape(tickMarkRadius: 2.5),
            showValueIndicator: ShowValueIndicator.never,
          ),
          child: Slider(
            value: index.toDouble(),
            max: stops.length - 1,
            divisions: stops.length - 1,
            semanticFormatterCallback: (v) => labelOf(stops[v.round()]),
            onChanged: (v) {
              final next = stops[v.round()];
              if (next != value) onChanged(next);
            },
          ),
        ),
        // Stop labels under the track, each centred on its stop. The track starts and ends
        // one overlay radius in from the edges.
        ExcludeSemantics(
          child: LayoutBuilder(
            builder: (context, constraints) {
              const inset = _sliderOverlayRadius;
              final step = (constraints.maxWidth - 2 * inset) / (stops.length - 1);
              return SizedBox(
                height: 20,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (final (i, d) in stops.indexed)
                      PositionedDirectional(
                        start: inset + i * step - 40,
                        width: 80,
                        child: Text(
                          labelOf(d),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          style: TextStyle(
                            fontFamily: 'Heebo',
                            fontSize: 13,
                            height: 1.4,
                            fontWeight: i == index ? FontWeight.w600 : FontWeight.w400,
                            color: i == index ? p.ink : p.inkMuted,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
