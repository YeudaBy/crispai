import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/controls.dart';
import '../../app/drawing.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../book/book_screen.dart';
import '../collections/collections_screen.dart';
import '../recipes/recipe_grid.dart';
import '../library/offline_library.dart';
import '../recipes/recipe_repository.dart';

/// Which half of the "my book" tab is showing.
enum SavedView { book, saved, collections }

/// The "my book" tab: the recipes kept on this phone (written here or copied from the cloud),
/// and the cloud "Saved" collection, which is also kept on the phone for reading offline.
class SavedScreen extends ConsumerStatefulWidget {
  const SavedScreen({super.key, this.initial});

  /// Opens on this half; otherwise the phone's book for a signed-out user, else "Saved".
  final SavedView? initial;

  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  late SavedView _view;

  @override
  void initState() {
    super.initState();
    final viewer = ref.read(sessionProvider).value;
    _view = widget.initial ?? (viewer == null ? SavedView.book : SavedView.saved);
    if (viewer != null) refreshOfflineLibrary(ref, viewer.id);
  }

  @override
  void didUpdateWidget(SavedScreen old) {
    super.didUpdateWidget(old);
    if (widget.initial != null && widget.initial != old.initial) _view = widget.initial!;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final viewer = ref.watch(sessionProvider).value;
    final repo = ref.watch(recipeRepositoryProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(t.tabSaved),
        actions: [
          IconButton(
            tooltip: t.shoppingOpen,
            onPressed: () => context.push('/shopping'),
            icon: const AppIcon(TablerIcon.cart),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: _view == SavedView.book ? const NewBookRecipeButton() : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: AppSegmented<SavedView>(
              value: _view,
              options: [
                (SavedView.book, t.bookDevice, const AppIcon(TablerIcon.device, size: 18)),
                (SavedView.saved, t.bookCloudSaved, const AppIcon(TablerIcon.bookmark, size: 18)),
                (
                  SavedView.collections,
                  t.collectionsTab,
                  const AppIcon(TablerIcon.folders, size: 18),
                ),
              ],
              onChanged: (view) => setState(() => _view = view),
            ),
          ),
          Expanded(
            child: switch (_view) {
              SavedView.book => const BookView(),
              SavedView.saved =>
                viewer == null
                    ? SignedOutPrompt(message: t.savedSignedOut)
                    : PagedRecipeGrid(
                        key: ValueKey(viewer.id),
                        load: (cursor) => repo.saved(cursor: cursor),
                        empty: t.savedEmpty,
                        emptyBody: t.savedEmptyBody,
                        emptyArt: EmptyArt.saved,
                      ),
              SavedView.collections =>
                viewer == null
                    ? SignedOutPrompt(message: t.savedSignedOut)
                    : CollectionsView(key: ValueKey(viewer.id)),
            },
          ),
        ],
      ),
    );
  }
}

class SignedOutPrompt extends StatelessWidget {
  const SignedOutPrompt({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ShadButton(onPressed: () => context.push('/login'), child: Text(t.signIn)),
            ShadButton.ghost(onPressed: () => context.push('/register'), child: Text(t.signUp)),
          ],
        ),
      ),
    );
  }
}
