import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/controls.dart';
import '../../app/ingredient_picture.dart';
import '../../app/drawing.dart';
import '../../app/durations.dart';
import '../../app/feedback.dart';
import '../../app/floating_bar.dart';
import '../../app/layout.dart';
import '../../app/motion.dart';
import '../../app/motion_widgets.dart';
import '../../app/palette.dart';
import '../../app/steam_loader.dart';
import '../../app/theme.dart';
import '../../app/toasts.dart';
import '../../app/user_avatar.dart';
import '../../core/config.dart';
import '../../core/image_files.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../book/book_actions.dart';
import '../book/book_recipe.dart';
import '../book/book_screen.dart';
import '../editor/draft_actions.dart';
import '../editor/recipe_remote.dart';
import '../search/category_row.dart' show categoryIcons;
import '../search/search_filters.dart';
import '../shopping/shopping_screen.dart' show addToShoppingList;
import '../social/collections_sheet.dart';
import '../social/report_sheet.dart';
import '../social/social_bar.dart';
import '../social/social_repository.dart' show ReportTarget;
import 'domain.dart';
import 'recipe_repository.dart';
import 'step_media.dart';

final _recipeProvider = FutureProvider.autoDispose.family<RecipeDetail, (String, double?)>(
  (ref, key) => ref.watch(recipeRepositoryProvider).recipe(key.$1, servings: key.$2),
);

/// The recipe a fork came from. Null when it is gone or private now.
final _originalProvider = FutureProvider.autoDispose.family<RecipeDetail?, String>((ref, id) async {
  try {
    return await ref.watch(recipeRepositoryProvider).recipe(id);
  } catch (_) {
    return null;
  }
});

/// Which half of the recipe a phone shows.
enum _View { ingredients, steps }

/// The recipe: photo, title and author, the actions row, the numbers, then ingredients and steps
/// (one at a time on a phone, side by side on a tablet), with "start cooking" fixed at the bottom.
/// The same order and sizes as the website (docs/design.md, "Recipe page").
class RecipeScreen extends ConsumerStatefulWidget {
  const RecipeScreen({super.key, required this.recipeId});
  final String recipeId;

  @override
  ConsumerState<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends ConsumerState<RecipeScreen> {
  double? _servings;
  final _checked = <String>{};
  RecipeDetail? _overlay; // optimistic like/save state

  /// The shopping button that was just pressed ('missing' or an ingredient id), shown as a tick
  /// for a moment, and whether an add is under way.
  String? _addedKey;
  bool _adding = false;

  /// The last recipe shown, kept on screen while new servings load.
  RecipeDetail? _shown;
  var _view = _View.ingredients;

  /// Whether the cover photo still fills the top of the screen, under the status bar and the
  /// floating buttons; it decides the status-bar icons and the shade behind them.
  var _overPhoto = true;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final async = ref.watch(_recipeProvider((widget.recipeId, _servings)));
    if (async.value != null) _shown = async.value;
    final recipe = _overlay ?? _shown;
    if (recipe == null) {
      return Scaffold(
        body: Stack(
          children: [
            Center(
              child: async.hasError
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(t.errorGeneric),
                        const SizedBox(height: 12),
                        ShadButton.outline(
                          onPressed: () => ref.invalidate(_recipeProvider),
                          child: Text(t.retry),
                        ),
                      ],
                    )
                  : const SteamLoader(),
            ),
            const FloatingTopBar(),
          ],
        ),
      );
    }
    final wide = context.windowSize != WindowSize.compact;
    final direction = recipe.isRtl ? TextDirection.rtl : TextDirection.ltr;
    final hasCover = recipe.coverUrl != null;
    final ingredients = _IngredientList(
      recipe: recipe,
      checked: _checked,
      loading: async.isLoading,
      onToggle: (id) =>
          setState(() => _checked.contains(id) ? _checked.remove(id) : _checked.add(id)),
      onClear: () => setState(_checked.clear),
      addedKey: _addedKey,
      adding: _adding,
      onAddOne: (item) => _addToShopping(recipe, [item.display], item.id),
      onAddMissing: () => _addMissing(recipe),
      onServings: (value) => setState(() {
        _overlay = null;
        _servings = value;
      }),
    );
    final steps = _StepList(recipe: recipe);
    final tips = recipe.tips == null ? null : _ChefTip(text: recipe.tips!);

    final topInset = MediaQuery.paddingOf(context).top;
    final coverHeight = math.min(MediaQuery.sizeOf(context).width, maxContentWidth) * 3 / 4;
    final overPhoto = hasCover && _overPhoto;
    final scaffold = Scaffold(
      bottomNavigationBar: recipe.steps.isEmpty
          ? null
          : _StartBar(
              added: _addedKey == 'missing',
              onAddMissing: recipe.ingredients.any((g) => g.items.isNotEmpty) && !_adding
                  ? () => _addMissing(recipe)
                  : null,
              onStart: () => context.push(
                '/r/${recipe.id}/cook${_servings == null ? '' : '?servings=${formatServings(_servings!)}'}',
              ),
            ),
      body: Stack(
        children: [
          Directionality(
            textDirection: direction,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: maxContentWidth),
                child: NotificationListener<ScrollUpdateNotification>(
                  onNotification: (n) {
                    if (n.depth != 0 || !hasCover) return false;
                    final over = n.metrics.pixels < coverHeight - topInset - floatingBarHeight;
                    if (over != _overPhoto) setState(() => _overPhoto = over);
                    return false;
                  },
                  child: CustomScrollView(
                    slivers: [
                      // With no photo, room for the floating back and menu buttons above the title.
                      if (!hasCover)
                        SliverToBoxAdapter(
                          child: SizedBox(height: topInset + floatingBarHeight - 8),
                        ),
                      if (hasCover)
                        SliverToBoxAdapter(
                          child: AspectRatio(
                            aspectRatio: 4 / 3,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                RecipeImage(recipe.coverUrl!, semanticLabel: recipe.title),
                                // A soft shade at the top keeps the status bar and the buttons
                                // readable on any picture; it scrolls away with the photo.
                                PositionedDirectional(
                                  top: 0,
                                  start: 0,
                                  end: 0,
                                  height: topInset + floatingBarHeight + 16,
                                  child: const _PhotoScrim(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      SliverToBoxAdapter(
                        child: _Header(
                          recipe: recipe,
                          bookCopy:
                              isBookRecipeId(recipe.id) &&
                              ref.watch(bookEntryProvider(recipe.id)).value?.sourceId != null,
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: _ActionsRow(
                          recipe: recipe,
                          onLike: () => _toggleLike(recipe),
                          onSave: () => _toggleSave(recipe),
                          onEdit: () => _edit(recipe),
                        ),
                      ),
                      SliverToBoxAdapter(child: _MetaRow(recipe: recipe)),
                      if (recipe.published && !recipe.fromDevice)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: RecipeSocialBar(
                              recipe: recipe,
                              onChanged: (updated) => setState(() => _overlay = updated),
                            ),
                          ),
                        ),
                      if (wide)
                        SliverToBoxAdapter(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(width: 340, child: ingredients),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [steps, ?tips],
                                ),
                              ),
                            ],
                          ),
                        )
                      else ...[
                        SliverToBoxAdapter(
                          child: _ViewSwitch(
                            value: _view,
                            stepCount: recipe.steps.length,
                            onChanged: (view) => setState(() => _view = view),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: AnimatedSwitcher(
                            duration: Motion.of(context, Motion.fast),
                            child: _view == _View.ingredients
                                ? KeyedSubtree(
                                    key: const ValueKey(_View.ingredients),
                                    child: ingredients,
                                  )
                                : Column(
                                    key: const ValueKey(_View.steps),
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [steps, ?tips],
                                  ),
                          ),
                        ),
                      ],
                      const SliverToBoxAdapter(child: SizedBox(height: 32)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          StatusBarShade(visible: !overPhoto),
          FloatingTopBar(
            menu: recipe.published
                ? _RecipeMenu(recipe: recipe, onFork: () => _fork(recipe))
                : null,
          ),
        ],
      ),
    );
    // Light status-bar icons over the photo, the theme's own over the page. Always wrapped, so
    // the screen keeps its place in the tree (and its scroll) when this flips.
    final pageIcons = Theme.of(context).brightness == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overPhoto ? SystemUiOverlayStyle.light : pageIcons,
      child: scaffold,
    );
  }

  void _addMissing(RecipeDetail recipe) => _addToShopping(recipe, [
    for (final group in recipe.ingredients)
      for (final item in group.items)
        if (!_checked.contains(item.id) && !item.optional) item.display,
  ], 'missing');

  /// Puts ingredient lines on the shopping list, like the website's cart buttons; the button
  /// that was pressed shows a tick for a moment.
  Future<void> _addToShopping(RecipeDetail recipe, List<String> texts, String key) async {
    setState(() => _adding = true);
    final ok = await addToShoppingList(
      context,
      ref,
      texts,
      recipeId: isBookRecipeId(recipe.id) ? null : recipe.id,
    );
    if (!mounted) return;
    setState(() {
      _adding = false;
      if (ok) _addedKey = key;
    });
    if (ok) {
      await Future<void>.delayed(const Duration(milliseconds: 1600));
      if (mounted && _addedKey == key) setState(() => _addedKey = null);
    }
  }

  bool _requireSignIn() {
    if (ref.read(sessionProvider).value != null) return true;
    final t = AppLocalizations.of(context);
    AppToaster.of(context)
        .message(t.signInToAct, action: t.signIn, onAction: () => context.push('/login'));
    return false;
  }

  /// Opens the recipe in the offline editor (a local draft of it).
  Future<void> _edit(RecipeDetail recipe) async {
    if (isBookRecipeId(recipe.id)) {
      // A recipe in the book: its own editor, on the device.
      await context.push('/book/${recipe.id}');
      if (mounted) ref.invalidate(_recipeProvider);
      return;
    }
    final viewer = ref.read(sessionProvider).value;
    if (viewer == null) return;
    final toaster = AppToaster.of(context);
    final t = AppLocalizations.of(context);
    try {
      final draft = await ref.read(draftActionsProvider).openServerRecipe(viewer.id, recipe.id);
      if (mounted) await context.push('/drafts/${draft.localId}');
    } on SyncFailure {
      toaster.error(t.editorOffline);
    }
  }

  /// Makes the viewer's own private version of the recipe and opens it in the editor.
  Future<void> _fork(RecipeDetail recipe) async {
    if (!_requireSignIn()) return;
    final viewer = ref.read(sessionProvider).value!;
    final toaster = AppToaster.of(context);
    final t = AppLocalizations.of(context);
    toaster.message(t.recipeForking);
    try {
      final copyId = await ref.read(recipeRepositoryProvider).fork(recipe.id);
      final draft = await ref.read(draftActionsProvider).openServerRecipe(viewer.id, copyId);
      if (mounted) await context.push('/drafts/${draft.localId}');
    } on SyncFailure {
      toaster.error(t.editorOffline);
    } catch (_) {
      toaster.error(t.errorGeneric);
    }
  }

  Future<void> _toggleLike(RecipeDetail recipe) async {
    if (!_requireSignIn()) return;
    final want = !recipe.liked;
    setState(() => _overlay = recipe.copyWith(liked: want, likes: recipe.likes + (want ? 1 : -1)));
    try {
      final r = await ref.read(recipeRepositoryProvider).setLiked(recipe.id, want);
      if (mounted) setState(() => _overlay = recipe.copyWith(liked: r.liked, likes: r.likes));
    } catch (_) {
      if (mounted) setState(() => _overlay = recipe);
    }
  }

  Future<void> _toggleSave(RecipeDetail recipe) async {
    if (!_requireSignIn()) return;
    final want = !recipe.saved;
    setState(() => _overlay = recipe.copyWith(saved: want, saves: recipe.saves + (want ? 1 : -1)));
    try {
      final r = await ref.read(recipeRepositoryProvider).setSaved(recipe.id, want);
      if (mounted) setState(() => _overlay = recipe.copyWith(saved: r.saved, saves: r.saves));
    } catch (_) {
      if (mounted) setState(() => _overlay = recipe);
    }
  }
}

/// A soft shade from the top of the cover photo, so the status bar and back button read on any
/// picture without a hard edge.
class _PhotoScrim extends StatelessWidget {
  const _PhotoScrim();

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x73000000), Color(0x00000000)],
          ),
        ),
        child: SizedBox.expand(),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.recipe, this.bookCopy = false});
  final RecipeDetail recipe;

  /// A copy of a cloud recipe in the user's book: the author is credited as the original's.
  final bool bookCopy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    final inBook = isBookRecipeId(recipe.id);
    final showForks =
        !inBook && !recipe.fromDevice && (recipe.forkedFromId != null || recipe.forks > 0);
    // A recipe written in the book while signed out has no author to show.
    final hasAuthor = recipe.author.handle.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (recipe.fromDevice || inBook)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Row(
                  children: [
                    AppIcon(
                      inBook ? TablerIcon.device : TablerIcon.offline,
                      size: 18,
                      color: p.inkMuted,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        inBook ? t.bookOnDevice : t.offlineCopy,
                        style: theme.textTheme.bodyMedium?.copyWith(color: p.inkMuted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (recipe.categories.isNotEmpty || recipe.cuisine != null) _BrowseLinks(recipe: recipe),
          Text(
            recipe.title,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
          if (hasAuthor) ...[
            const SizedBox(height: 8),
            Directionality(
              textDirection: TextDirection.rtl,
              child: InkWell(
                onTap: () => context.push('/u/${recipe.author.handle}'),
                borderRadius: BorderRadius.circular(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      UserAvatar(
                        name: recipe.author.displayName,
                        url: recipe.author.avatarUrl,
                        defaultAvatar: recipe.author.defaultAvatar,
                        size: 32,
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          bookCopy
                              ? t.bookCopyOf(recipe.author.displayName)
                              : t.byAuthor(recipe.author.displayName),
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          if (showForks) _ForkLine(recipe: recipe),
          if (recipe.description != null) ...[
            const SizedBox(height: 8),
            Text(
              recipe.description!,
              style: theme.textTheme.bodyLarge?.copyWith(color: p.inkSoft, height: 1.5),
            ),
          ],
        ],
      ),
    );
  }
}

/// Where a version came from, and how many versions others made: as on the website.
class _ForkLine extends ConsumerWidget {
  const _ForkLine({required this.recipe});
  final RecipeDetail recipe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    final style = theme.textTheme.bodyMedium?.copyWith(color: p.inkMuted);
    final fromId = recipe.forkedFromId;
    final original = fromId == null ? null : ref.watch(_originalProvider(fromId));
    Widget item(String text, {bool icon = true}) => ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon) ...[
            AppIcon(TablerIcon.fork, size: 16, color: p.inkMuted),
            const SizedBox(width: 6),
          ],
          Flexible(child: Text(text, style: style)),
        ],
      ),
    );
    final source = original?.value;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Wrap(
        spacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (fromId != null && original!.hasValue)
            source == null
                ? item(t.recipeForkOfGone)
                : InkWell(
                    onTap: () => context.push('/r/${source.id}'),
                    borderRadius: BorderRadius.circular(8),
                    child: item(t.recipeForkOf(source.title, source.author.displayName)),
                  ),
          if (recipe.forks > 0) item(t.recipeForksCount(recipe.forks), icon: fromId == null),
        ],
      ),
    );
  }
}

/// One labelled action and the rest quiet; the rest live in the floating ⋮ menu at the top
/// (docs/motion.md, "Recipe actions").
class _ActionsRow extends ConsumerWidget {
  const _ActionsRow({
    required this.recipe,
    required this.onLike,
    required this.onSave,
    required this.onEdit,
  });

  final RecipeDetail recipe;
  final VoidCallback onLike;
  final VoidCallback onSave;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final social = recipe.published;
    final edit = ShadButton.ghost(
      onPressed: onEdit,
      leading: const AppIcon(TablerIcon.pencil, size: 18),
      child: Text(t.editRecipe),
    );
    final like = _CountButton(
      on: recipe.liked,
      icon: TablerIcon.heart,
      onIcon: TablerIcon.heartFilled,
      label: recipe.liked ? t.liked : t.like,
      count: recipe.likes,
      onPressed: social ? onLike : null,
    );
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 12),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: [
              if (recipe.canEdit) ...[
                _Pill(child: edit),
                if (social) ...[
                  like,
                  _CountButton(
                    on: recipe.saved,
                    icon: TablerIcon.bookmark,
                    onIcon: TablerIcon.bookmarkFilled,
                    label: recipe.saved ? t.saved : t.save,
                    count: recipe.saves,
                    onPressed: onSave,
                  ),
                ],
              ] else if (social) ...[
                _SavePill(recipe: recipe, onPressed: onSave),
                like,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The recipe's ⋮ menu, floating at the top of the screen: keep it in the book, add it to a
/// collection, fork it, copy its link and, on someone else's recipe, report it.
class _RecipeMenu extends ConsumerWidget {
  const _RecipeMenu({required this.recipe, required this.onFork});
  final RecipeDetail recipe;
  final VoidCallback onFork;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final signedIn = ref.watch(sessionProvider).value != null;
    final bookCopyId = ref.watch(bookCopyIdProvider(recipe.id)).value;
    return PopupMenuButton<void>(
      tooltip: t.moreActions,
      style: floatingRoundStyle(context),
      icon: const AppIcon(TablerIcon.more, size: 20),
      itemBuilder: (_) => [
        if (bookCopyId != null)
          _menuItem(TablerIcon.device, t.bookOpen, () => context.push('/r/$bookCopyId'))
        else
          _menuItem(TablerIcon.device, t.bookSave, () => saveToBook(context, ref, recipe)),
        // The rest needs the network.
        if (signedIn && !recipe.fromDevice)
          _menuItem(
            TablerIcon.bookmark,
            t.addToCollection,
            () => showCollectionsSheet(context, recipe.id),
          ),
        if (!recipe.fromDevice && !isBookRecipeId(recipe.id))
          _menuItem(TablerIcon.fork, t.recipeFork, onFork, hint: t.recipeForkHint),
        if (!recipe.fromDevice) _menuItem(TablerIcon.link, t.copyLink, () => _copyLink(context)),
        if (!recipe.canEdit && !recipe.fromDevice) ...[
          const PopupMenuDivider(),
          _menuItem(
            TablerIcon.flag,
            t.reportRecipe,
            () => showReportSheet(context, ref, ReportTarget.recipe, recipe.id),
            danger: true,
          ),
        ],
      ],
    );
  }

  PopupMenuItem<void> _menuItem(
    TablerIcon icon,
    String label,
    VoidCallback onTap, {
    bool danger = false,
    String? hint,
  }) => PopupMenuItem(
    onTap: onTap,
    child: Builder(
      builder: (context) {
        final p = AppPalette.of(Theme.of(context).brightness);
        final color = danger ? p.danger : null;
        return Row(
          children: [
            AppIcon(icon, size: 20, color: color),
            const SizedBox(width: 12),
            Flexible(
              child: hint == null
                  ? Text(label, style: TextStyle(color: color))
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: TextStyle(color: color)),
                        Text(hint, style: TextStyle(color: p.inkMuted, fontSize: 12)),
                      ],
                    ),
            ),
          ],
        );
      },
    ),
  );

  Future<void> _copyLink(BuildContext context) async {
    final toaster = AppToaster.of(context);
    final t = AppLocalizations.of(context);
    await Clipboard.setData(ClipboardData(text: '${AppConfig.webBaseUrl}/r/${recipe.id}'));
    toaster.message(t.linkCopied);
  }
}

/// A rounded outline around an action, the website's pill.
class _Pill extends StatelessWidget {
  const _Pill({required this.child, this.filled = false});
  final Widget child;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    return AnimatedContainer(
      duration: Motion.of(context, Motion.fast),
      decoration: BoxDecoration(
        color: filled ? p.accentSoft : null,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: filled ? p.accent : p.lineStrong),
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(999), child: child),
    );
  }
}

/// The reader's main action: "שמירה" with the save count, soft-filled once saved.
class _SavePill extends StatelessWidget {
  const _SavePill({required this.recipe, required this.onPressed});
  final RecipeDetail recipe;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final on = recipe.saved;
    return _Pill(
      filled: on,
      child: Semantics(
        button: true,
        toggled: on,
        label: on ? t.saved : t.save,
        value: '${recipe.saves}',
        excludeSemantics: true,
        child: ShadButton.ghost(
          onPressed: () {
            if (!on) AppFeedback.confirm();
            onPressed();
          },
          gap: 8,
          leading: PopOnToggle(
            on: on,
            child: AppIcon(
              on ? TablerIcon.bookmarkFilled : TablerIcon.bookmark,
              size: 20,
              color: on ? p.accent : null,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(on ? t.saved : t.save),
              const SizedBox(width: 6),
              RollingCount(recipe.saves, style: TextStyle(color: p.inkMuted)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A quiet icon with its count (like, and save on your own recipe).
class _CountButton extends StatelessWidget {
  const _CountButton({
    required this.on,
    required this.icon,
    required this.onIcon,
    required this.label,
    required this.count,
    required this.onPressed,
  });

  final bool on;
  final TablerIcon icon;
  final TablerIcon onIcon;
  final String label;
  final int count;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    return ShadButton.ghost(
      enabled: onPressed != null,
      onPressed: onPressed == null
          ? null
          : () {
              if (!on) AppFeedback.confirm();
              onPressed!();
            },
      padding: const EdgeInsets.symmetric(horizontal: 10),
      gap: 6,
      leading: PopOnToggle(
        on: on,
        child: AppIcon(on ? onIcon : icon, semanticLabel: label, color: on ? p.accent : null),
      ),
      child: RollingCount(count),
    );
  }
}

/// The numbers in one row of equal columns between two hairlines: the value large, what it is
/// under it. Only the numbers the recipe has.
class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.recipe});
  final RecipeDetail recipe;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    final items = <(String, String)>[
      if (recipe.prepMinutes case final m? when m > 0) (t.recipePrep, formatMinutes(t, m)),
      if (recipe.cookMinutes case final m? when m > 0) (t.recipeCook, formatMinutes(t, m)),
      if (recipe.totalMinutes case final m? when m > 0) (t.recipeTotal, formatMinutes(t, m)),
      if (recipe.difficulty case final d?) (t.recipeDifficulty, difficultyLabel(t, d)),
      if (recipe.servings > 0)
        (
          recipe.servingsUnit == 'servings' ? t.recipeServings : recipe.servingsUnit,
          formatServings(recipe.servings),
        ),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border.symmetric(horizontal: BorderSide(color: p.line)),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, (label, value)) in items.indexed) ...[
                if (i > 0) VerticalDivider(width: 1, thickness: 1, color: p.line),
                Expanded(
                  child: Semantics(
                    label: '$label: $value',
                    excludeSemantics: true,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            value,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 17,
                              fontWeight: FontWeight.w500,
                              height: 1.2,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            label,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              color: p.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A segmented pill: "מצרכים" or "שלבים · N".
class _ViewSwitch extends StatelessWidget {
  const _ViewSwitch({required this.value, required this.stepCount, required this.onChanged});

  final _View value;
  final int stepCount;
  final ValueChanged<_View> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    Widget tab(_View view, String label) {
      final on = view == value;
      return Expanded(
        child: Semantics(
          selected: on,
          button: true,
          label: label,
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (on) return;
              AppFeedback.tick();
              onChanged(view);
            },
            child: AnimatedContainer(
              duration: Motion.of(context, Motion.fast),
              curve: Motion.curve,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? p.surface : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
                boxShadow: on
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 3,
                          offset: const Offset(0, 1),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: on ? p.ink : p.inkSoft,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Semantics(
        label: t.recipeView,
        container: true,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 20, 16, 4),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: p.surface2, borderRadius: BorderRadius.circular(999)),
          child: Row(
            children: [
              tab(_View.ingredients, t.ingredients),
              tab(_View.steps, t.stepsTab(stepCount)),
            ],
          ),
        ),
      ),
    );
  }
}

class _IngredientList extends StatelessWidget {
  const _IngredientList({
    required this.recipe,
    required this.checked,
    required this.loading,
    required this.onToggle,
    required this.onClear,
    required this.addedKey,
    required this.adding,
    required this.onAddOne,
    required this.onAddMissing,
    required this.onServings,
  });

  final RecipeDetail recipe;
  final Set<String> checked;
  final bool loading;
  final ValueChanged<String> onToggle;
  final VoidCallback onClear;
  final String? addedKey;
  final bool adding;
  final ValueChanged<Ingredient> onAddOne;
  final VoidCallback onAddMissing;
  final ValueChanged<double> onServings;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    final servings = recipe.servings;
    final items = [for (final g in recipe.ingredients) ...g.items];
    final done = items.where((i) => checked.contains(i.id)).length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.ingredients, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: p.line),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: t.decreaseServings,
                    onPressed: servings > 1 ? () => onServings(servings - 1) : null,
                    icon: const AppIcon(TablerIcon.minus),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 72),
                    child: Text(
                      t.servingsCount(formatServings(servings)),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: loading ? p.inkMuted : null,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: t.increaseServings,
                    onPressed: servings < 100 ? () => onServings(servings + 1) : null,
                    icon: const AppIcon(TablerIcon.plus),
                  ),
                ],
              ),
            ),
          ),
          for (final group in recipe.ingredients) ...[
            if (group.title != null)
              Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 4),
                child: Text(group.title!, style: theme.textTheme.titleMedium),
              ),
            for (final item in group.items)
              Row(
                children: [
                  Expanded(
                    child: AppCheckRow(
                      value: checked.contains(item.id),
                      onChanged: (_) => onToggle(item.id),
                      strikeWhenChecked: true,
                      leading: item.imageUrl == null
                          ? null
                          : IngredientPicture(url: item.imageUrl!),
                      label: item.optional ? '${item.display} (${t.optional})' : item.display,
                    ),
                  ),
                  _CartButton(
                    label: t.shoppingAddOne(item.display),
                    added: addedKey == item.id,
                    onPressed: adding ? null : () => onAddOne(item),
                  ),
                ],
              ),
          ],
          if (items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _AddMissingButton(
                added: addedKey == 'missing',
                onPressed: adding ? null : onAddMissing,
              ),
            ),
          if (items.isNotEmpty)
            Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      t.checkedCount(done, items.length),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: done > 0 ? p.fresh : p.inkMuted,
                        fontWeight: done > 0 ? FontWeight.w500 : null,
                      ),
                    ),
                    if (done > 0) ...[
                      const SizedBox(width: 4),
                      ShadButton.link(onPressed: onClear, child: Text(t.clearChecks)),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StepList extends StatelessWidget {
  const _StepList({required this.recipe});
  final RecipeDetail recipe;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    String? section;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.steps, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final step in recipe.steps) ...[
            if (step.section != null && step.section != section) ...[
              Builder(
                builder: (_) {
                  section = step.section;
                  return Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 4),
                    child: Text(step.section!, style: theme.textTheme.titleMedium),
                  );
                },
              ),
            ],
            Semantics(
              label: [
                '${t.stepNumber(step.number)}. ${step.text}',
                ?formatStepTime(t, step.minutes, step.timeKind),
              ].join('. '),
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: p.accentSoft, shape: BoxShape.circle),
                      child: Text(
                        '${step.number}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: p.accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              step.text,
                              style: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
                            ),
                            if (formatStepTime(t, step.minutes, step.timeKind) case final time?)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: _StepTime(label: time),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (step.media != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 50, bottom: 10),
                child: StepMediaView(media: step.media!, stepLabel: t.stepNumber(step.number)),
              ),
          ],
        ],
      ),
    );
  }
}

/// A step's own time ("המתנה: שעה"), quiet, with a clock.
class _StepTime extends StatelessWidget {
  const _StepTime({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIcon(TablerIcon.clock, size: 16, color: p.inkMuted),
        const SizedBox(width: 6),
        Flexible(
          child: Text(label, style: TextStyle(fontSize: 14, color: p.inkMuted)),
        ),
      ],
    );
  }
}

/// The author's tips, on a soft card with a small kitchen drawing.
class _ChefTip extends StatelessWidget {
  const _ChefTip({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.surface2,
        borderRadius: BorderRadius.circular(kRadius * 1.6),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(child: DrawingView(kitchenAvatars['spoon']!, width: 48)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.tips, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(text, style: theme.textTheme.bodyLarge?.copyWith(height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "מתחילים להכין", fixed at the bottom in place of the main navigation.
/// The small cart beside an ingredient. Pressed, it turns into an accent tick for a moment.
class _CartButton extends StatelessWidget {
  const _CartButton({required this.label, required this.added, required this.onPressed});
  final String label;
  final bool added;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: added ? p.accent : null,
        disabledForegroundColor: added ? p.accentInk : null,
      ),
      icon: AnimatedSwitcher(
        duration: Motion.of(context, Motion.fast),
        child: added
            ? AppIcon(TablerIcon.tick, key: const ValueKey(true), size: 20, color: p.accentInk)
            : AppIcon(TablerIcon.cartPlus, key: const ValueKey(false), size: 20, color: p.inkMuted),
      ),
    );
  }
}

/// "Add what's missing": every unticked, non-optional ingredient, as on the website.
class _AddMissingButton extends StatelessWidget {
  const _AddMissingButton({required this.added, required this.onPressed});
  final bool added;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: added
            ? ShadButton(
                height: kControlHeight,
                leading: AppIcon(TablerIcon.tick, size: 18, color: p.accentInk),
                child: Text(t.shoppingAddedState),
              )
            : ShadButton.outline(
                height: kControlHeight,
                enabled: onPressed != null,
                onPressed: onPressed,
                leading: const AppIcon(TablerIcon.cartPlus, size: 18),
                child: Flexible(
                  child: Text(t.shoppingAddMissing, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
      ),
    );
  }
}

class _StartBar extends StatelessWidget {
  const _StartBar({required this.onStart, required this.added, required this.onAddMissing});
  final VoidCallback onStart;
  final bool added;
  final VoidCallback? onAddMissing;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.bg.withValues(alpha: 0.96),
          border: Border(top: BorderSide(color: p.line)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: ShadButton(
                      onPressed: () {
                        AppFeedback.confirm();
                        onStart();
                      },
                      width: double.infinity,
                      height: 52,
                      decoration: const ShadDecoration(
                        border: ShadBorder(radius: BorderRadius.all(Radius.circular(999))),
                      ),
                      leading: const AppIcon(TablerIcon.chefHat, size: 22),
                      child: Flexible(
                        child: Text(
                          t.startCooking,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                ),
                if (onAddMissing != null || added) ...[
                  const SizedBox(width: 8),
                  Semantics(
                    button: true,
                    label: t.shoppingAddMissing,
                    excludeSemantics: true,
                    child: InkResponse(
                      onTap: onAddMissing,
                      radius: 28,
                      child: AnimatedContainer(
                        duration: Motion.of(context, Motion.fast),
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: added ? p.accent : null,
                          border: Border.all(color: added ? p.accent : p.line),
                        ),
                        alignment: Alignment.center,
                        child: AppIcon(
                          added ? TablerIcon.tick : TablerIcon.cartPlus,
                          size: 22,
                          color: added ? p.accentInk : p.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The recipe's categories and cuisine as small pills above the title, like the website's
/// "browse similar" row. Each opens search with that category or cuisine.
class _BrowseLinks extends StatelessWidget {
  const _BrowseLinks({required this.recipe});
  final RecipeDetail recipe;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final links = [
      for (final c in recipe.categories)
        (c.label, categoryIcons[c.value], SearchFilters(category: c.value)),
      if (recipe.cuisine case final c?) (c.label, null, SearchFilters(cuisine: c.value)),
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        label: t.browseSimilar,
        container: true,
        // Taxonomy names are Hebrew, whatever language the recipe is in.
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Wrap(
            spacing: 4,
            children: [
              for (final (label, icon, filters) in links)
                _BrowsePill(label: label, icon: icon, onTap: () => context.go(filters.link)),
            ],
          ),
        ),
      ),
    );
  }
}

class _BrowsePill extends StatelessWidget {
  const _BrowsePill({required this.label, required this.icon, required this.onTap});
  final String label;
  final TablerIcon? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    return Semantics(
      link: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        // The pill is small; the row around it keeps the 48 dp target.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            widthFactor: 1,
            child: Container(
              padding: EdgeInsetsDirectional.fromSTEB(icon == null ? 12 : 8, 4, 12, 4),
              decoration: BoxDecoration(
                color: p.surface2,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    AppIcon(icon!, size: 20, color: p.inkSoft),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    label,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: p.inkSoft),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
