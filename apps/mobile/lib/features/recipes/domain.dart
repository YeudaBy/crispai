import 'package:crispai_api/crispai_api.dart' as api;

/// App-side recipe entities. Widgets depend on these, never on generated API models, so API
/// changes stay inside the data layer.

class Author {
  const Author({required this.id, required this.handle, required this.displayName});
  final String id;
  final String handle;
  final String displayName;
}

class RecipeCardData {
  const RecipeCardData({
    required this.id,
    required this.title,
    required this.author,
    this.coverUrl,
    this.totalMinutes,
    this.likes = 0,
    this.rating,
  });

  final String id;
  final String title;
  final Author author;
  final String? coverUrl;
  final int? totalMinutes;
  final int likes;
  final double? rating;
}

class Ingredient {
  const Ingredient({required this.id, required this.display, this.optional = false});
  final String id;
  final String display;
  final bool optional;
}

class IngredientGroup {
  const IngredientGroup({this.title, required this.items});
  final String? title;
  final List<Ingredient> items;
}

class TimerSpec {
  const TimerSpec({required this.id, required this.seconds, this.label});
  final String id;
  final int seconds;
  final String? label;
}

class RecipeStep {
  const RecipeStep({
    required this.id,
    required this.number,
    required this.text,
    this.section,
    this.timers = const [],
    this.ingredientIds = const [],
  });

  final String id;
  final int number;
  final String text;
  final String? section;
  final List<TimerSpec> timers;
  final List<String> ingredientIds;
}

class RecipeDetail {
  const RecipeDetail({
    required this.id,
    required this.title,
    required this.language,
    required this.author,
    required this.servings,
    required this.servingsUnit,
    required this.ingredients,
    required this.steps,
    this.description,
    this.coverUrl,
    this.totalMinutes,
    this.tips,
    this.likes = 0,
    this.saves = 0,
    this.liked = false,
    this.saved = false,
    this.canEdit = false,
    this.published = true,
  });

  final String id;
  final String title;
  final String language;
  final String? description;
  final String? coverUrl;
  final Author author;
  final double servings;
  final String servingsUnit;
  final int? totalMinutes;
  final List<IngredientGroup> ingredients;
  final List<RecipeStep> steps;
  final String? tips;
  final int likes;
  final int saves;
  final bool liked;
  final bool saved;
  final bool canEdit;
  final bool published;

  bool get isRtl => language == 'he' || language == 'ar';

  Map<String, Ingredient> get ingredientsById => {
    for (final group in ingredients)
      for (final item in group.items) item.id: item,
  };

  RecipeDetail copyWith({bool? liked, int? likes, bool? saved, int? saves}) => RecipeDetail(
    id: id,
    title: title,
    language: language,
    description: description,
    coverUrl: coverUrl,
    author: author,
    servings: servings,
    servingsUnit: servingsUnit,
    totalMinutes: totalMinutes,
    ingredients: ingredients,
    steps: steps,
    tips: tips,
    likes: likes ?? this.likes,
    saves: saves ?? this.saves,
    liked: liked ?? this.liked,
    saved: saved ?? this.saved,
    canEdit: canEdit,
    published: published,
  );
}

class TaxonomyOption {
  const TaxonomyOption(this.value, this.label);
  final String value;
  final String label;
}

class PantryMatch {
  const PantryMatch({
    required this.recipe,
    required this.matched,
    required this.missing,
    required this.total,
  });
  final RecipeCardData recipe;
  final List<String> matched;
  final int missing;
  final int total;
}

class Paged<T> {
  const Paged(this.items, this.nextCursor);
  final List<T> items;
  final String? nextCursor;
}

// ── Mappers (data layer only) ─────────────────────────────────────────────

Author authorFrom(api.UserSummary u) =>
    Author(id: u.id, handle: u.handle, displayName: u.displayName);

RecipeCardData cardFrom(api.RecipeSummary r) => RecipeCardData(
  id: r.id,
  title: r.title,
  author: authorFrom(r.author),
  coverUrl: r.cover?.url,
  totalMinutes: r.totalMinutes,
  likes: r.stats.likes,
  rating: r.stats.ratingAvg == null ? null : double.tryParse(r.stats.ratingAvg!),
);

RecipeDetail detailFrom(api.RecipeDocument d) {
  var number = 0;
  final steps = <RecipeStep>[
    for (final section in d.stepSections)
      for (final s in section.steps)
        RecipeStep(
          id: s.id,
          number: ++number,
          text: s.text,
          section: section.title,
          timers: [
            for (final t in s.timers)
              TimerSpec(id: t.id, seconds: t.durationSeconds, label: t.label),
          ],
          ingredientIds: s.ingredientIds.toList(),
        ),
  ];
  return RecipeDetail(
    id: d.id,
    title: d.title,
    language: d.language,
    description: d.description,
    coverUrl: d.cover?.url,
    author: authorFrom(d.author),
    servings: double.tryParse(d.scaling?.servings ?? d.servings.amount) ?? 4,
    servingsUnit: d.servings.unit,
    totalMinutes: d.times.totalMinutes,
    ingredients: [
      for (final section in d.ingredientSections)
        IngredientGroup(
          title: section.title,
          items: [
            for (final i in section.items)
              Ingredient(id: i.id, display: i.display, optional: i.optional),
          ],
        ),
    ],
    steps: steps,
    tips: d.tips,
    likes: d.stats.likes,
    saves: d.stats.saves,
    liked: d.viewer.liked ?? false,
    saved: d.viewer.saved ?? false,
    canEdit: d.viewer.canEdit,
    published: d.status == api.RecipeStatus.published,
  );
}

/// "4" for 4.0, "1.5" for 1.5.
String formatServings(double value) =>
    value == value.roundToDouble() ? value.toInt().toString() : value.toStringAsFixed(1);
