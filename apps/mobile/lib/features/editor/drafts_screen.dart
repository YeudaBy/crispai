import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/drawing.dart';
import '../../app/empty_state.dart';
import '../../app/app_icon.dart';
import '../../app/feedback.dart';
import '../../app/palette.dart';
import '../../app/steam_loader.dart';
import '../../app/theme.dart';
import '../../app/toasts.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../saved/saved_screen.dart';
import '../social/comments_screen.dart' show textDirectionOf;
import 'draft.dart';
import 'draft_actions.dart';
import 'draft_store.dart';
import 'editor_screen.dart';
import 'my_recipes.dart';
import 'recipe_remote.dart';

final _draftsProvider = StreamProvider.autoDispose.family<List<Draft>, String>(
  (ref, ownerId) => ref.watch(draftStoreProvider).watchAll(ownerId),
);

/// "My recipes", the same list as the website's /kitchen: everything the person wrote, with
/// filters for drafts, published and archived, including drafts started on the website. Drafts
/// that live only on this phone come first. Offline, it shows the drafts on the phone.
class DraftsScreen extends ConsumerStatefulWidget {
  const DraftsScreen({super.key});

  @override
  ConsumerState<DraftsScreen> createState() => _DraftsScreenState();
}

class _DraftsScreenState extends ConsumerState<DraftsScreen> {
  MyRecipeStatus? _filter;
  final _items = <MyRecipe>[];
  String? _cursor;
  bool _loading = false;
  bool _done = false;
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    _more();
  }

  Future<void> _more() async {
    if (_loading || _done || ref.read(sessionProvider).value == null) return;
    final filter = _filter;
    setState(() => _loading = true);
    try {
      final page = await ref
          .read(myRecipesRepositoryProvider)
          .list(status: filter, cursor: _cursor);
      if (!mounted || filter != _filter) return;
      setState(() {
        _offline = false;
        _items.addAll(page.items);
        _cursor = page.nextCursor;
        _done = page.nextCursor == null;
      });
    } catch (_) {
      if (mounted && filter == _filter) setState(() => _offline = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _reload() async {
    setState(() {
      _items.clear();
      _cursor = null;
      _done = false;
      _loading = false;
    });
    await _more();
  }

  void _setFilter(MyRecipeStatus? filter) {
    if (filter == _filter) return;
    AppFeedback.tick();
    _filter = filter;
    _reload();
  }

  Future<void> _open(String ownerId, MyRecipe recipe) async {
    final toaster = AppToaster.of(context);
    final t = AppLocalizations.of(context);
    try {
      final draft = await ref.read(draftActionsProvider).openServerRecipe(ownerId, recipe.id);
      if (mounted) await context.push('/drafts/${draft.localId}');
      if (mounted) _reload();
    } on SyncFailure {
      toaster.error(t.editorOffline);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final viewer = ref.watch(sessionProvider).value;
    if (viewer == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.myRecipes)),
        body: SignedOutPrompt(message: t.profileSignedOut),
      );
    }
    final drafts = ref.watch(_draftsProvider(viewer.id)).value ?? const <Draft>[];
    final byServerId = {
      for (final d in drafts)
        if (d.serverId != null) d.serverId!: d,
    };

    // Offline: the drafts on this phone, filtered as well as they can be.
    final local = _offline
        ? drafts.where(
            (d) => switch (_filter) {
              null => true,
              MyRecipeStatus.draft => !d.published,
              MyRecipeStatus.published => d.published,
              MyRecipeStatus.archived => false,
            },
          )
        : drafts.where(
            (d) => d.serverId == null && (_filter == null || _filter == MyRecipeStatus.draft),
          );
    final rows = <Widget>[
      for (final draft in local) _DraftTile(draft: draft),
      if (!_offline)
        for (final recipe in _items)
          _RecipeTile(
            recipe: recipe,
            local: byServerId[recipe.id],
            onTap: () => _open(viewer.id, recipe),
          ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(t.myRecipes)),
      floatingActionButton: NewRecipeButton(ownerId: viewer.id),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _Filters(value: _filter, onChanged: _setFilter),
            ),
            if (_offline)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Row(
                    children: [
                      Expanded(child: Text(t.myRecipesOffline)),
                      ShadButton.link(onPressed: _reload, child: Text(t.retry)),
                    ],
                  ),
                ),
              ),
            if (rows.isEmpty && (_offline || _done))
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: EmptyState(
                    art: EmptyArt.recipes,
                    title: _filter == MyRecipeStatus.draft || _offline
                        ? t.draftsEmptyTitle
                        : t.myRecipesEmptyTitle,
                    body: _filter == MyRecipeStatus.draft || _offline
                        ? t.draftsEmpty
                        : t.myRecipesEmptyBody,
                  ),
                ),
              )
            else
              SliverList.separated(
                itemCount: rows.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, i) => rows[i],
              ),
            if (!_offline && !_done)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: _loading
                        ? const SteamLoader()
                        : ShadButton.outline(onPressed: _more, child: Text(t.loadMore)),
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 96)),
          ],
        ),
      ),
    );
  }
}

/// All, drafts, published, archived: the website's filter pills.
class _Filters extends StatelessWidget {
  const _Filters({required this.value, required this.onChanged});
  final MyRecipeStatus? value;
  final ValueChanged<MyRecipeStatus?> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final options = <(MyRecipeStatus?, String)>[
      (null, t.myRecipesAll),
      (MyRecipeStatus.draft, t.drafts),
      (MyRecipeStatus.published, t.myRecipesPublished),
      (MyRecipeStatus.archived, t.myRecipesArchived),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          for (final (status, label) in options) ...[
            if (status != null) const SizedBox(width: 8),
            Semantics(
              button: true,
              selected: status == value,
              child: InkWell(
                onTap: () => onChanged(status),
                borderRadius: BorderRadius.circular(kRadius),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: status == value ? p.accentSoft : null,
                    border: Border.all(color: status == value ? p.accent : p.line),
                    borderRadius: BorderRadius.circular(kRadius),
                  ),
                  child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A recipe on the server. When this phone has unsent edits to it, it says so.
class _RecipeTile extends StatelessWidget {
  const _RecipeTile({required this.recipe, required this.local, required this.onTap});
  final MyRecipe recipe;
  final Draft? local;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final draft = local;
    final title = (draft?.form.title.trim().isNotEmpty ?? false)
        ? draft!.form.title.trim()
        : recipe.title.trim();
    final status = draft != null && draft.state != SyncState.synced
        ? syncStateText(t, draft)
        : switch (recipe.status) {
            MyRecipeStatus.draft => t.statusDraft,
            MyRecipeStatus.archived => t.myRecipesArchived,
            MyRecipeStatus.published => switch (recipe.visibility) {
              'private' => t.statusPrivate,
              'unlisted' => t.statusUnlisted,
              _ => t.published,
            },
          };
    final updated = DateFormat.yMd('he').format(recipe.updatedAt.toLocal());
    return ListTile(
      minTileHeight: 64,
      leading: AppIcon(switch (recipe.status) {
        MyRecipeStatus.published when recipe.visibility != 'public' => TablerIcon.eyeOff,
        MyRecipeStatus.published => TablerIcon.website,
        MyRecipeStatus.archived => TablerIcon.archive,
        MyRecipeStatus.draft => TablerIcon.notes,
      }),
      title: Text(
        title.isEmpty ? t.draftUntitled : title,
        textDirection: title.isEmpty ? null : textDirectionOf(title),
      ),
      subtitle: Text('$status · ${t.myRecipesUpdated(updated)}'),
      onTap: onTap,
    );
  }
}

String syncStateText(AppLocalizations t, Draft draft) => switch (draft.state) {
  SyncState.synced => draft.published ? t.published : t.syncSynced,
  SyncState.pending => t.syncPending,
  SyncState.conflict => t.syncConflict,
  SyncState.failed => syncErrorText(t, draft.syncError),
};

/// A draft on this phone that the server does not have yet, or any draft when offline.
class _DraftTile extends StatelessWidget {
  const _DraftTile({required this.draft});
  final Draft draft;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final title = draft.form.title.trim();
    final edited = DateFormat.yMd('he').add_Hm().format(draft.updatedAt);
    return ListTile(
      minTileHeight: 64,
      leading: AppIcon(draft.state == SyncState.pending ? TablerIcon.offline : TablerIcon.notes),
      title: Text(
        title.isEmpty ? t.draftUntitled : title,
        textDirection: title.isEmpty
            ? null
            : (draft.form.isRtl ? TextDirection.rtl : TextDirection.ltr),
      ),
      subtitle: Text('${syncStateText(t, draft)} · $edited'),
      onTap: () => context.push('/drafts/${draft.localId}'),
    );
  }
}

/// Starts a new draft on the device and opens it.
class NewRecipeButton extends ConsumerWidget {
  const NewRecipeButton({super.key, required this.ownerId});
  final String ownerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return FloatingActionButton.extended(
      heroTag: 'new-recipe',
      onPressed: () async {
        final draft = await ref.read(draftActionsProvider).create(ownerId);
        if (context.mounted) await context.push('/drafts/${draft.localId}');
      },
      icon: const AppIcon(TablerIcon.plus),
      label: Text(t.newRecipe),
    );
  }
}
