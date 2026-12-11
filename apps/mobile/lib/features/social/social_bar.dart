import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../recipes/domain.dart';
import 'collections_sheet.dart';
import 'social_repository.dart';
import '../../app/toasts.dart';

/// Rating, comments, "cooked this" and collections for a published recipe.
class RecipeSocialBar extends ConsumerWidget {
  const RecipeSocialBar({super.key, required this.recipe, required this.onChanged});

  final RecipeDetail recipe;

  /// Called with the recipe after the viewer rated it.
  final ValueChanged<RecipeDetail> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final signedIn = ref.watch(sessionProvider).value != null;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StarRating(
              recipe: recipe,
              onRate: signedIn ? (stars) => _rate(context, ref, stars) : null,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ShadButton.outline(
                  onPressed: () => context.push('/r/${recipe.id}/comments'),
                  child: Flexible(
                    child: Text(
                      t.commentsWithCount(recipe.commentCount),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                ShadButton.outline(
                  onPressed: () => context.push('/r/${recipe.id}/comments?tab=cooked'),
                  child: Flexible(
                    child: Text(t.cookedWithCount(recipe.cookedCount), textAlign: TextAlign.center),
                  ),
                ),
                if (signedIn)
                  ShadButton.outline(
                    onPressed: () => showCollectionsSheet(context, recipe.id),
                    leading: const AppIcon(TablerIcon.bookmark, size: 18),
                    child: Flexible(child: Text(t.addToCollection, textAlign: TextAlign.center)),
                  ),
              ],
            ),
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
  const StarRating({super.key, required this.recipe, this.onRate});

  final RecipeDetail recipe;
  final ValueChanged<int?>? onRate;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final mine = recipe.myRating;
    final shown = mine ?? recipe.ratingAverage?.round() ?? 0;
    final average = recipe.ratingAverage;
    return Row(
      children: [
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
                    size: 26,
                    // Your own rating is the accent color; the average is muted.
                    color: mine != null ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            average == null
                ? t.noRatings
                : t.ratingSummary(average.toStringAsFixed(1), recipe.ratingCount),
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
