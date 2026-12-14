import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/controls.dart';
import '../../app/drawing.dart';
import '../../app/empty_state.dart';
import '../../app/palette.dart';
import '../../app/steam_loader.dart';
import '../../app/theme.dart';
import '../../app/toasts.dart';
import '../../core/image_files.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../recipes/recipe_grid.dart';
import 'collections_repository.dart';

/// The viewer's own collections, apart from "Saved", which has its own tab.
final myCollectionsProvider = FutureProvider.autoDispose<List<CollectionInfo>>((ref) async {
  final all = await ref.watch(collectionsRepositoryProvider).mine();
  return [
    for (final c in all)
      if (!c.isDefault) c,
  ];
});

final collectionProvider = FutureProvider.autoDispose.family<CollectionInfo, String>(
  (ref, id) => ref.watch(collectionsRepositoryProvider).get(id),
);

/// The "Collections" half of the saved tab: the website's /saved grid, with a button to start
/// a new one.
class CollectionsView extends ConsumerWidget {
  const CollectionsView({super.key});

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    final name = await askCollectionName(context, title: t.newCollection, confirm: t.create);
    if (name == null) return;
    try {
      final created = await ref.read(collectionsRepositoryProvider).create(name);
      ref.invalidate(myCollectionsProvider);
      if (context.mounted) await context.push('/collections/${created.id}');
    } catch (_) {
      toaster.error(t.errorGeneric);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final collections = ref.watch(myCollectionsProvider);
    final newButton = Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: ShadButton.outline(
        width: double.infinity,
        onPressed: () => _create(context, ref),
        leading: const AppIcon(TablerIcon.plus, size: 18),
        child: Text(t.newCollection),
      ),
    );
    return RefreshIndicator(
      onRefresh: () => ref.refresh(myCollectionsProvider.future),
      child: switch (collections) {
        AsyncValue(:final value?) when value.isEmpty => ListView(
          children: [
            EmptyState(
              art: EmptyArt.collection,
              title: t.collectionsEmpty,
              body: t.collectionsEmptyBody,
            ),
            newButton,
          ],
        ),
        AsyncValue(:final value?) => CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: newButton),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 240,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.88,
                ),
                itemCount: value.length,
                itemBuilder: (_, i) => CollectionCard(collection: value[i]),
              ),
            ),
          ],
        ),
        AsyncValue(hasError: true) => ListView(
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(t.errorGeneric, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ShadButton.outline(
                    onPressed: () => ref.invalidate(myCollectionsProvider),
                    child: Text(t.retry),
                  ),
                ],
              ),
            ),
          ],
        ),
        _ => const Center(child: SteamLoader()),
      },
    );
  }
}

/// One collection as the website's /saved shows it: its cover, its name, and how many recipes
/// it holds and who can see it.
class CollectionCard extends StatelessWidget {
  const CollectionCard({super.key, required this.collection, this.showVisibility = true});
  final CollectionInfo collection;

  /// Whether the meta line says who can see it. Off on someone's profile, where all are public.
  final bool showVisibility;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final text = Theme.of(context).textTheme;
    final c = collection;
    final name = c.isDefault ? t.bookCloudSaved : c.name;
    final meta = showVisibility
        ? '${t.collectionCount(c.itemCount)} · '
              '${c.isPublic ? t.collectionPublic : t.collectionPrivate}'
        : t.collectionCount(c.itemCount);
    return Semantics(
      button: true,
      label: '$name, $meta',
      excludeSemantics: true,
      child: Material(
        color: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kRadius),
          side: BorderSide(color: p.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/collections/${c.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The cover takes what the text leaves, so larger text never overflows the card.
              Expanded(
                child: ColoredBox(
                  color: p.surface2,
                  child: c.coverUrl == null
                      ? Center(child: AppIcon(TablerIcon.bookmark, size: 36, color: p.inkMuted))
                      : RecipeImage(c.coverUrl!),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: p.inkMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _Action { rename, visibility, delete }

/// The website's /collections/:id: the collection's recipes, and for its owner, rename, who
/// can see it, and delete.
class CollectionScreen extends ConsumerWidget {
  const CollectionScreen({super.key, required this.id});
  final String id;

  Future<void> _act(BuildContext context, WidgetRef ref, CollectionInfo c, _Action action) async {
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    final repo = ref.read(collectionsRepositoryProvider);
    try {
      switch (action) {
        case _Action.rename:
          final name = await askCollectionName(
            context,
            title: t.collectionRename,
            confirm: t.collectionSave,
            initial: c.name,
          );
          if (name == null || name == c.name) return;
          await repo.rename(c.id, name);
        case _Action.visibility:
          await repo.setPublic(c.id, !c.isPublic);
        case _Action.delete:
          final sure = await confirmAction(
            context,
            message: t.collectionDeleteConfirm,
            confirm: t.collectionDelete,
            destructive: true,
          );
          if (!sure) return;
          await repo.delete(c.id);
          ref.invalidate(myCollectionsProvider);
          toaster.message(t.collectionDeleted);
          if (context.mounted) {
            context.canPop() ? context.pop() : context.go('/saved?view=collections');
          }
          return;
      }
      ref.invalidate(collectionProvider(c.id));
      ref.invalidate(myCollectionsProvider);
    } catch (_) {
      toaster.error(t.errorGeneric);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final collection = ref.watch(collectionProvider(id));
    final viewer = ref.watch(sessionProvider).value;
    final c = collection.value;
    final mine = c != null && viewer?.id == c.ownerId;
    return Scaffold(
      appBar: AppBar(
        title: Text(c == null ? '' : (c.isDefault ? t.bookCloudSaved : c.name)),
        actions: [
          if (mine && !c.isDefault)
            PopupMenuButton<_Action>(
              tooltip: t.collectionMenu,
              icon: AppIcon(TablerIcon.more, semanticLabel: t.collectionMenu),
              onSelected: (action) => _act(context, ref, c, action),
              itemBuilder: (_) => [
                _item(_Action.rename, TablerIcon.pencil, t.collectionRename),
                _item(
                  _Action.visibility,
                  c.isPublic ? TablerIcon.lock : TablerIcon.website,
                  c.isPublic ? t.collectionMakePrivate : t.collectionMakePublic,
                ),
                _item(_Action.delete, TablerIcon.trash, t.collectionDelete),
              ],
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: switch (collection) {
        AsyncValue(:final value?) => PagedRecipeGrid(
          key: ValueKey('${value.id}-${value.itemCount}'),
          load: (cursor) => ref.read(collectionsRepositoryProvider).recipes(id, cursor: cursor),
          empty: t.collectionEmpty,
          emptyBody: mine ? t.collectionEmptyBody : null,
          emptyArt: EmptyArt.collection,
          header: _CollectionHeader(collection: value),
        ),
        AsyncValue(hasError: true) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(t.collectionMissing, textAlign: TextAlign.center),
          ),
        ),
        _ => const Center(child: SteamLoader()),
      },
    );
  }

  PopupMenuItem<_Action> _item(_Action value, TablerIcon icon, String label) => PopupMenuItem(
    value: value,
    child: Row(
      children: [
        AppIcon(icon, size: 18),
        const SizedBox(width: 12),
        Flexible(child: Text(label)),
      ],
    ),
  );
}

class _CollectionHeader extends StatelessWidget {
  const _CollectionHeader({required this.collection});
  final CollectionInfo collection;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final text = Theme.of(context).textTheme;
    final c = collection;
    return Padding(
      // The owner link carries its own 8 px of tap padding, so the row starts 8 px in.
      padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppLink(
                onTap: () => context.push('/u/${c.ownerHandle}'),
                label: c.ownerName,
                textAlign: TextAlign.start,
              ),
              Text(
                '· ${t.collectionCount(c.itemCount)} · '
                '${c.isPublic ? t.collectionPublic : t.collectionPrivate}',
                style: text.bodyMedium?.copyWith(color: p.inkMuted),
              ),
            ],
          ),
          if (c.description case final description? when description.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, top: 4),
              child: Text(description, style: text.bodyMedium),
            ),
        ],
      ),
    );
  }
}

/// Asks for a collection's name. Returns the trimmed name, or null when cancelled.
Future<String?> askCollectionName(
  BuildContext context, {
  required String title,
  required String confirm,
  String initial = '',
}) => showShadDialog<String>(
  context: context,
  builder: (context) => _NameDialog(title: title, confirm: confirm, initial: initial),
);

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.title, required this.confirm, required this.initial});
  final String title;
  final String confirm;
  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() {
    final name = _name.text.trim();
    if (name.isNotEmpty) Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return ShadDialog(
      title: Text(widget.title),
      actions: [
        ShadButton.outline(onPressed: () => Navigator.of(context).pop(), child: Text(t.cancel)),
        ListenableBuilder(
          listenable: _name,
          builder: (_, _) => ShadButton(
            enabled: _name.text.trim().isNotEmpty,
            onPressed: _done,
            child: Text(widget.confirm),
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Material(
          type: MaterialType.transparency,
          child: TextField(
            controller: _name,
            autofocus: true,
            maxLength: 80,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _done(),
            decoration: InputDecoration(labelText: t.newCollectionHint),
          ),
        ),
      ),
    );
  }
}
