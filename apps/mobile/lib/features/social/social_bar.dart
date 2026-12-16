import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_icon.dart';
import '../../app/palette.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../recipes/domain.dart';
import 'reactions.dart';
import 'cooked_composer.dart';
import 'social_repository.dart';
import '../../app/toasts.dart';

/// Comments, emoji reactions and "cooked this" for a published recipe: one row of quiet pills
/// under the recipe's facts.
class RecipeSocialLinks extends StatelessWidget {
  const RecipeSocialLinks({super.key, required this.recipe});

  final RecipeDetail recipe;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    Widget pill(TablerIcon icon, String label, String path) => Expanded(
      child: Semantics(
        link: true,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          onTap: () => context.push(path),
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: p.line),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppIcon(icon, size: 18, color: p.inkSoft),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, color: p.ink),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                pill(
                  TablerIcon.comment,
                  t.commentsWithCount(recipe.commentCount),
                  '/r/${recipe.id}/comments',
                ),
                const SizedBox(width: 8),
                ReactionsPill(
                  target: ReactionTarget.recipe,
                  id: recipe.id,
                  initial: recipe.reactions,
                ),
                const SizedBox(width: 8),
                pill(
                  TablerIcon.chefHat,
                  t.cookedWithCount(recipe.cookedCount),
                  '/r/${recipe.id}/comments?tab=cooked',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The end of a published recipe: "made it? how did it turn out?", the five stars to rate it and,
/// for someone signed in, photos and a few words to share how it went.
class RecipeRateCard extends ConsumerWidget {
  const RecipeRateCard({super.key, required this.recipe, required this.onChanged});

  final RecipeDetail recipe;

  /// Called with the recipe after the viewer rated it.
  final ValueChanged<RecipeDetail> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    final signedIn = ref.watch(sessionProvider).value != null;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 24, 16, 0),
        padding: const EdgeInsets.fromLTRB(12, 18, 12, 10),
        decoration: BoxDecoration(color: p.surface2, borderRadius: BorderRadius.circular(20)),
        child: Column(
          children: [
            Semantics(
              header: true,
              child: Text(
                t.rateTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 4),
            StarRating(
              recipe: recipe,
              centered: true,
              onRate: signedIn ? (stars) => _rate(context, ref, stars) : null,
            ),
            if (signedIn) ...[
              const SizedBox(height: 12),
              CookedComposer(
                recipeId: recipe.id,
                // The author can't rate their own recipe, so their post goes without stars.
                stars: recipe.canEdit ? null : recipe.myRating,
                onPosted: (_) => onChanged(recipe.copyWith(cookedCount: recipe.cookedCount + 1)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _rate(BuildContext context, WidgetRef ref, int? stars) async {
    final toaster = AppToaster.of(context);
    final t = AppLocalizations.of(context);
    try {
      final rating = await ref.read(socialRepositoryProvider).rate(recipe.id, stars);
      onChanged(recipe.copyWith(rating: rating));
    } catch (_) {
      toaster.error(t.errorGeneric);
    }
  }
}

/// Five tappable stars (the viewer's rating) and the average. Tapping the current rating again
/// clears it.
class StarRating extends StatelessWidget {
  const StarRating({super.key, required this.recipe, this.onRate, this.centered = false});

  final RecipeDetail recipe;
  final ValueChanged<int?>? onRate;

  /// Stars in the middle with the average under them, as in the card at the end of a recipe.
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final mine = recipe.myRating;
    final shown = mine ?? recipe.ratingAverage?.round() ?? 0;
    final average = recipe.ratingAverage;
    final stars = [
      for (var star = 1; star <= 5; star++)
        Semantics(
          button: onRate != null,
          selected: mine == star,
          label: mine == star ? '${t.rateStars(star)}, ${t.clearRating}' : t.rateStars(star),
          excludeSemantics: true,
          child: InkResponse(
            onTap: onRate == null ? null : () => onRate!(mine == star ? null : star),
            radius: 24,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: AppIcon(
                  star <= shown ? TablerIcon.starFilled : TablerIcon.star,
                  size: centered ? 30 : 26,
                  // Your own rating is the accent color; the average is muted.
                  color: mine != null ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
    ];
    final summary = Text(
      average == null
          ? t.noRatings
          : t.ratingSummary(average.toStringAsFixed(1), recipe.ratingCount),
      textAlign: centered ? TextAlign.center : null,
      style: TextStyle(color: scheme.onSurfaceVariant, fontSize: centered ? 13 : null),
    );
    if (centered) {
      return Column(
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: stars),
          summary,
        ],
      );
    }
    return Row(
      children: [
        ...stars,
        const SizedBox(width: 8),
        Flexible(child: summary),
      ],
    );
  }
}
