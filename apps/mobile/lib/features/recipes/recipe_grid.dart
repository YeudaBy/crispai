import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/drawing.dart';
import '../../app/durations.dart';
import '../../app/empty_state.dart';
import '../../app/layout.dart';
import '../../app/motion_widgets.dart';
import '../../app/steam_loader.dart';
import '../../core/image_files.dart';
import '../../l10n/generated/app_localizations.dart';
import 'domain.dart';

typedef PageLoader = Future<Paged<RecipeCardData>> Function(String? cursor);

/// A responsive, paginated grid of recipe cards (1 column on phones, up to 5 on tablets).
class PagedRecipeGrid extends StatefulWidget {
  const PagedRecipeGrid({
    super.key,
    required this.load,
    required this.empty,
    this.emptyBody,
    this.emptyArt = EmptyArt.recipes,
    this.header,
  });

  final PageLoader load;

  /// The empty state's title, its line of help and its drawing.
  final String empty;
  final String? emptyBody;
  final EmptyArt emptyArt;
  final Widget? header;

  @override
  State<PagedRecipeGrid> createState() => _PagedRecipeGridState();
}

class _PagedRecipeGridState extends State<PagedRecipeGrid> {
  final _items = <RecipeCardData>[];
  final _shown = <String>{};
  String? _cursor;
  bool _loading = false;
  bool _done = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _more();
  }

  Future<void> _more() async {
    if (_loading || _done) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await widget.load(_cursor);
      if (!mounted) return;
      setState(() {
        final seen = _items.map((r) => r.id).toSet();
        _items.addAll(page.items.where((r) => !seen.contains(r.id)));
        _cursor = page.nextCursor;
        _done = page.nextCursor == null;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _items.clear();
      _shown.clear();
      _cursor = null;
      _done = false;
    });
    await _more();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return RefreshIndicator(
      onRefresh: _refresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = gridColumnsFor(constraints.maxWidth);
          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (widget.header != null) SliverToBoxAdapter(child: widget.header),
              if (_items.isEmpty && !_loading && _error == null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: EmptyState(
                      art: widget.emptyArt,
                      title: widget.empty,
                      body: widget.emptyBody,
                    ),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.all(12),
                sliver: SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.95,
                  ),
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    if (index >= _items.length - 4) {
                      WidgetsBinding.instance.addPostFrameCallback((_) => _more());
                    }
                    final recipe = _items[index];
                    // Fade a card in the first time it arrives, not again when it scrolls back.
                    return FadeInOnce(
                      key: ValueKey(recipe.id),
                      animate: _shown.add(recipe.id),
                      child: RecipeCard(recipe: recipe),
                    );
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  // Clear the floating navigation bar, and the page's floating button if it
                  // has one, so the last card can scroll out from under both.
                  padding: EdgeInsets.only(
                    bottom:
                        24 +
                        MediaQuery.paddingOf(context).bottom +
                        ((Scaffold.maybeOf(context)?.hasFloatingActionButton ?? false) ? 72 : 0),
                  ),
                  child: Center(
                    child: _loading
                        ? const SteamLoader()
                        : _error != null
                        ? Column(
                            children: [
                              Text(t.errorGeneric),
                              ShadButton.ghost(onPressed: _more, child: Text(t.retry)),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class RecipeCard extends StatelessWidget {
  const RecipeCard({super.key, required this.recipe});
  final RecipeCardData recipe;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: () => context.push('/r/${recipe.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: recipe.coverUrl == null
                  ? ColoredBox(
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: Center(
                        child: AppIcon(
                          TablerIcon.soup,
                          size: 44,
                          color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                        ),
                      ),
                    )
                  : RecipeImage(recipe.coverUrl!, semanticLabel: ''),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    // A recipe written in the book while signed out has no author name.
                    recipe.author.displayName.isEmpty
                        ? t.bookYourRecipe
                        : t.byAuthor(recipe.author.displayName),
                    style: theme.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 12,
                    children: [
                      if (recipe.totalMinutes != null)
                        _Stat(TablerIcon.clock, formatMinutes(t, recipe.totalMinutes!)),
                      if (recipe.likes > 0) _Stat(TablerIcon.heart, '${recipe.likes}'),
                      if (recipe.rating != null)
                        _Stat(TablerIcon.star, recipe.rating!.toStringAsFixed(1)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.icon, this.text);
  final TablerIcon icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIcon(icon, size: 16, color: style?.color),
        const SizedBox(width: 4),
        Text(text, style: style),
      ],
    );
  }
}
