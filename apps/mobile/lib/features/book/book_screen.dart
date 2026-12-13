import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_icon.dart';
import '../../app/drawing.dart';
import '../../app/empty_state.dart';
import '../../app/layout.dart';
import '../../app/motion_widgets.dart';
import '../../app/steam_loader.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../editor/draft.dart';
import '../recipes/domain.dart';
import '../recipes/recipe_grid.dart';
import 'book_store.dart';

final bookEntriesProvider = StreamProvider.autoDispose<List<BookEntry>>(
  (ref) => ref.watch(bookStoreProvider).watchAll(),
);

/// The book entry with this id, kept current.
final bookEntryProvider = StreamProvider.autoDispose.family<BookEntry?, String>(
  (ref, id) => ref.watch(bookStoreProvider).watch(id),
);

/// The id of the book's copy of the cloud recipe [sourceId], if it has one.
final bookCopyIdProvider = StreamProvider.autoDispose.family<String?, String>(
  (ref, sourceId) => ref
      .watch(bookStoreProvider)
      .watchAll()
      .map((all) => all.where((e) => e.sourceId == sourceId).firstOrNull?.id),
);

/// From this many recipes the book shows a search field.
const _searchFrom = 6;

/// The recipes in the user's book on this phone: a grid of cards, a search field once the book
/// grows, and an empty state that explains what the book is. Reads only the device.
class BookView extends ConsumerStatefulWidget {
  const BookView({super.key});

  @override
  ConsumerState<BookView> createState() => _BookViewState();
}

class _BookViewState extends ConsumerState<BookView> {
  final _query = TextEditingController();
  final _shown = <String>{};

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final async = ref.watch(bookEntriesProvider);
    final entries = async.value;
    if (entries == null) return const Center(child: SteamLoader());
    final query = _query.text.trim().toLowerCase();
    final shown = query.isEmpty
        ? entries
        : entries.where((e) => _matches(e.recipe, query)).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = gridColumnsFor(constraints.maxWidth);
        return CustomScrollView(
          slivers: [
            if (entries.length >= _searchFrom)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: TextField(
                    controller: _query,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: t.bookSearchHint,
                      prefixIcon: const Padding(
                        padding: EdgeInsets.all(12),
                        child: AppIcon(TablerIcon.search, size: 20),
                      ),
                    ),
                  ),
                ),
              ),
            if (entries.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: EmptyState(
                    art: EmptyArt.recipes,
                    title: t.bookEmptyTitle,
                    body: t.bookEmptyBody,
                  ),
                ),
              )
            else if (shown.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(t.bookNoMatches, textAlign: TextAlign.center),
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
                itemCount: shown.length,
                itemBuilder: (context, index) {
                  final recipe = shown[index].recipe;
                  final card = recipe.toCard();
                  return FadeInOnce(
                    key: ValueKey(recipe.id),
                    animate: _shown.add(recipe.id),
                    child: RecipeCard(
                      recipe: recipe.title.isNotEmpty
                          ? card
                          : RecipeCardData(
                              id: card.id,
                              title: t.draftUntitled,
                              author: card.author,
                              coverUrl: card.coverUrl,
                              totalMinutes: card.totalMinutes,
                            ),
                    ),
                  );
                },
              ),
            ),
            // Clear the floating navigation bar and the "new recipe" button.
            SliverToBoxAdapter(
              child: SizedBox(height: 96 + 72 + MediaQuery.paddingOf(context).bottom),
            ),
          ],
        );
      },
    );
  }
}

bool _matches(RecipeDetail recipe, String query) =>
    recipe.title.toLowerCase().contains(query) ||
    recipe.ingredients.any((g) => g.items.any((i) => i.display.toLowerCase().contains(query)));

/// Starts a new recipe in the book and opens it in the book editor. Works signed out and
/// offline; a signed-in user is credited by name.
class NewBookRecipeButton extends ConsumerWidget {
  const NewBookRecipeButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return FloatingActionButton.extended(
      heroTag: 'new-book-recipe',
      onPressed: () async {
        final entry = await startBookRecipe(ref);
        if (context.mounted) await context.push('/book/${entry.id}?new=1');
      },
      icon: const AppIcon(TablerIcon.plus),
      label: Text(t.newRecipe),
    );
  }
}

/// Adds an empty recipe to the book, credited to the signed-in user (or to no one).
Future<BookEntry> startBookRecipe(WidgetRef ref) => ref
    .read(bookStoreProvider)
    .create(form: const DraftForm(), author: bookAuthor(ref.read(sessionProvider).value));

/// Who a recipe written on this phone is credited to: [viewer], or no one when signed out.
Author bookAuthor(Viewer? viewer) => viewer == null
    ? const Author(id: '', handle: '', displayName: '')
    : Author(
        id: viewer.id,
        handle: viewer.handle,
        displayName: viewer.displayName,
        avatarUrl: viewer.avatarUrl,
        defaultAvatar: viewer.defaultAvatar,
      );

/// Opened by the launcher's "new recipe" shortcut: starts a recipe in the book and opens it
/// in the editor, with the book underneath so that Back lands there.
class NewBookRecipeLauncher extends ConsumerStatefulWidget {
  const NewBookRecipeLauncher({super.key});

  @override
  ConsumerState<NewBookRecipeLauncher> createState() => _NewBookRecipeLauncherState();
}

class _NewBookRecipeLauncherState extends ConsumerState<NewBookRecipeLauncher> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    final router = GoRouter.of(context);
    final entry = await startBookRecipe(ref);
    router.go('/saved?view=book');
    unawaited(router.push('/book/${entry.id}?new=1'));
  }

  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: SteamLoader()));
}
