import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/controls.dart';
import '../../app/durations.dart';
import '../../app/feedback.dart';
import '../../app/layout.dart';
import '../../app/motion_widgets.dart';
import '../../app/steam_loader.dart';
import '../../app/toasts.dart';
import '../../core/image_files.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../editor/draft_actions.dart';
import '../editor/recipe_remote.dart';
import '../social/report_sheet.dart';
import '../social/social_bar.dart';
import '../social/social_repository.dart' show ReportTarget;
import 'domain.dart';
import 'recipe_repository.dart';

final _recipeProvider = FutureProvider.autoDispose.family<RecipeDetail, (String, double?)>(
  (ref, key) => ref.watch(recipeRepositoryProvider).recipe(key.$1, servings: key.$2),
);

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

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final async = ref.watch(_recipeProvider((widget.recipeId, _servings)));
    final recipe = _overlay ?? async.value;
    if (recipe == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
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
      );
    }
    final wide = context.windowSize != WindowSize.compact;
    final direction = recipe.isRtl ? TextDirection.rtl : TextDirection.ltr;
    final ingredients = _IngredientList(
      recipe: recipe,
      checked: _checked,
      onToggle: (id) =>
          setState(() => _checked.contains(id) ? _checked.remove(id) : _checked.add(id)),
      onServings: (value) => setState(() {
        _overlay = null;
        _servings = value;
      }),
    );
    final steps = _StepList(recipe: recipe);

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (recipe.canEdit)
            IconButton(
              tooltip: t.editRecipe,
              onPressed: () => _edit(recipe),
              icon: AppIcon(TablerIcon.pencil, semanticLabel: t.editRecipe),
            ),
          _ToggleButton(
            on: recipe.liked,
            icon: TablerIcon.heart,
            onIcon: TablerIcon.heartFilled,
            label: recipe.liked ? t.liked : t.like,
            count: recipe.likes,
            onPressed: recipe.published ? () => _toggleLike(recipe) : null,
          ),
          _ToggleButton(
            on: recipe.saved,
            icon: TablerIcon.bookmark,
            onIcon: TablerIcon.bookmarkFilled,
            label: recipe.saved ? t.saved : t.save,
            count: recipe.saves,
            onPressed: recipe.published ? () => _toggleSave(recipe) : null,
          ),
          if (recipe.published && !recipe.canEdit)
            PopupMenuButton<void>(
              tooltip: t.moreActions,
              icon: AppIcon(TablerIcon.more, semanticLabel: t.moreActions),
              itemBuilder: (_) => [
                PopupMenuItem(
                  onTap: () => showReportSheet(context, ref, ReportTarget.recipe, recipe.id),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const AppIcon(TablerIcon.flag, size: 20),
                    title: Text(t.reportRecipe),
                  ),
                ),
              ],
            ),
        ],
      ),
      floatingActionButton: recipe.steps.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push(
                '/r/${recipe.id}/cook${_servings == null ? '' : '?servings=${formatServings(_servings!)}'}',
              ),
              icon: const AppIcon(TablerIcon.chefHat),
              label: Text(t.startCooking),
            ),
      body: Directionality(
        textDirection: direction,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxContentWidth),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _Header(recipe: recipe)),
                if (recipe.published && !recipe.fromDevice)
                  SliverToBoxAdapter(
                    child: RecipeSocialBar(
                      recipe: recipe,
                      onChanged: (updated) => setState(() => _overlay = updated),
                    ),
                  ),
                if (wide)
                  SliverToBoxAdapter(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 340, child: ingredients),
                        Expanded(child: steps),
                      ],
                    ),
                  )
                else ...[
                  SliverToBoxAdapter(child: ingredients),
                  SliverToBoxAdapter(child: steps),
                ],
                if (recipe.tips != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.tips, style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 8),
                          Text(recipe.tips!),
                        ],
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 96)),
              ],
            ),
          ),
        ),
      ),
    );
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

class _ToggleButton extends StatelessWidget {
  const _ToggleButton({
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
  Widget build(BuildContext context) => ShadButton.ghost(
    enabled: onPressed != null,
    onPressed: onPressed == null
        ? null
        : () {
            AppFeedback.confirm();
            onPressed!();
          },
    padding: const EdgeInsets.symmetric(horizontal: 10),
    gap: 6,
    leading: PopOnToggle(
      on: on,
      child: AppIcon(
        on ? onIcon : icon,
        semanticLabel: label,
        color: on ? Theme.of(context).colorScheme.primary : null,
      ),
    ),
    child: RollingCount(count),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.recipe});
  final RecipeDetail recipe;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (recipe.coverUrl != null)
          AspectRatio(
            aspectRatio: 16 / 9,
            child: RecipeImage(recipe.coverUrl!, semanticLabel: recipe.title),
          ),
        if (recipe.fromDevice)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 0),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Row(
                children: [
                  AppIcon(TablerIcon.offline, size: 18, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      t.offlineCopy,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                recipe.title,
                style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
              Directionality(
                textDirection: TextDirection.rtl,
                child: InkWell(
                  onTap: () => context.push('/u/${recipe.author.handle}'),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: 1,
                      child: Text(
                        t.byAuthor(recipe.author.displayName),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (recipe.totalMinutes != null) ...[
                const SizedBox(height: 4),
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppIcon(TablerIcon.clock, size: 18),
                      const SizedBox(width: 6),
                      Text(formatMinutes(t, recipe.totalMinutes!)),
                    ],
                  ),
                ),
              ],
              if (recipe.description != null) ...[
                const SizedBox(height: 12),
                Text(recipe.description!, style: theme.textTheme.bodyLarge),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _IngredientList extends StatelessWidget {
  const _IngredientList({
    required this.recipe,
    required this.checked,
    required this.onToggle,
    required this.onServings,
  });

  final RecipeDetail recipe;
  final Set<String> checked;
  final ValueChanged<String> onToggle;
  final ValueChanged<double> onServings;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final servings = recipe.servings;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.ingredients, style: theme.textTheme.titleLarge),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Row(
              children: [
                IconButton(
                  tooltip: t.decreaseServings,
                  onPressed: servings > 1 ? () => onServings(servings - 1) : null,
                  icon: const AppIcon(TablerIcon.minus),
                ),
                Text(t.servingsCount(formatServings(servings)), style: theme.textTheme.titleMedium),
                IconButton(
                  tooltip: t.increaseServings,
                  onPressed: servings < 100 ? () => onServings(servings + 1) : null,
                  icon: const AppIcon(TablerIcon.plus),
                ),
              ],
            ),
          ),
          for (final group in recipe.ingredients) ...[
            if (group.title != null)
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: Text(group.title!, style: theme.textTheme.titleMedium),
              ),
            for (final item in group.items)
              AppCheckRow(
                value: checked.contains(item.id),
                onChanged: (_) => onToggle(item.id),
                strikeWhenChecked: true,
                label: item.optional ? '${item.display} (${t.optional})' : item.display,
              ),
          ],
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
    String? section;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(radius: 16, child: Text('${step.number}')),
                  const SizedBox(width: 12),
                  Expanded(child: Text(step.text, style: theme.textTheme.bodyLarge)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
