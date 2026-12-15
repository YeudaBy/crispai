import 'package:crispai_api/crispai_api.dart' as api;

import '../search/search_filters.dart';
import '../social/reaction_api.dart';
import '../social/reaction_model.dart';

/// App-side recipe entities. Widgets depend on these, never on generated API models, so API
/// changes stay inside the data layer.

class Author {
  const Author({
    required this.id,
    required this.handle,
    required this.displayName,
    this.avatarUrl,
    this.defaultAvatar,
  });
  final String id;
  final String handle;
  final String displayName;
  final String? avatarUrl;

  /// Which kitchen drawing stands in for a photo (`pot`, `rolling_pin`…).
  final String? defaultAvatar;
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
    this.difficulty,
    this.cooked = 0,
  });

  final String id;
  final String title;
  final Author author;
  final String? coverUrl;
  final int? totalMinutes;
  final Difficulty? difficulty;
  final int likes;
  final double? rating;

  /// How many times people marked it "I made this".
  final int cooked;

  /// For the copy of the home rows kept on the device (see `SnapshotStore`).
  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'author': {
      'id': author.id,
      'handle': author.handle,
      'display_name': author.displayName,
      'avatar_url': author.avatarUrl,
      'default_avatar': author.defaultAvatar,
    },
    'cover_url': coverUrl,
    'total_minutes': totalMinutes,
    'difficulty': difficulty?.name,
    'likes': likes,
    'rating': rating,
    'cooked': cooked,
  };

  factory RecipeCardData.fromJson(Map<String, Object?> json) {
    final author = (json['author']! as Map).cast<String, Object?>();
    final difficulty = json['difficulty'] as String?;
    return RecipeCardData(
      id: json['id']! as String,
      title: json['title']! as String,
      author: Author(
        id: author['id']! as String,
        handle: author['handle']! as String,
        displayName: author['display_name']! as String,
        avatarUrl: author['avatar_url'] as String?,
        defaultAvatar: author['default_avatar'] as String?,
      ),
      coverUrl: json['cover_url'] as String?,
      totalMinutes: json['total_minutes'] as int?,
      difficulty: Difficulty.values.where((d) => d.name == difficulty).firstOrNull,
      likes: json['likes'] as int? ?? 0,
      rating: (json['rating'] as num?)?.toDouble(),
      cooked: json['cooked'] as int? ?? 0,
    );
  }
}

class Ingredient {
  const Ingredient({required this.id, required this.display, this.optional = false, this.imageUrl});
  final String id;
  final String display;
  final bool optional;

  /// The drawing of the catalog ingredient this line is linked to, if any.
  final String? imageUrl;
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

/// The photo or short video that explains one step.
class StepMedia {
  const StepMedia({
    required this.imageUrl,
    this.videoUrl,
    this.durationMs,
    this.width,
    this.height,
    this.alt,
  });

  /// The photo, or the video's poster frame.
  final String imageUrl;

  /// Set for a video: the re-encoded clip (MP4, at most a minute).
  final String? videoUrl;
  final int? durationMs;
  final int? width;
  final int? height;
  final String? alt;

  bool get isVideo => videoUrl != null;

  /// Width over height, when the API knows the size.
  double? get aspectRatio =>
      width != null && height != null && width! > 0 && height! > 0 ? width! / height! : null;

  Map<String, Object?> toJson() => {
    'image_url': imageUrl,
    'video_url': videoUrl,
    'duration_ms': durationMs,
    'width': width,
    'height': height,
    'alt': alt,
  };

  static StepMedia? fromJson(Object? value) {
    if (value is! Map) return null;
    final json = value.cast<String, Object?>();
    final image = json['image_url'] as String?;
    if (image == null) return null;
    return StepMedia(
      imageUrl: image,
      videoUrl: json['video_url'] as String?,
      durationMs: json['duration_ms'] as int?,
      width: json['width'] as int?,
      height: json['height'] as int?,
      alt: json['alt'] as String?,
    );
  }
}

class RecipeStep {
  const RecipeStep({
    required this.id,
    required this.number,
    required this.text,
    this.section,
    this.timers = const [],
    this.ingredientIds = const [],
    this.minutes,
    this.timeKind,
    this.media,
  });

  final String id;
  final int number;
  final String text;
  final String? section;
  final List<TimerSpec> timers;

  /// How long the step takes, set by the author with [timeKind] (`prep`, `cook` or `rest`).
  final int? minutes;
  final String? timeKind;
  final List<String> ingredientIds;
  final StepMedia? media;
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
    this.prepMinutes,
    this.cookMinutes,
    this.difficulty,
    this.tips,
    this.likes = 0,
    this.saves = 0,
    this.liked = false,
    this.saved = false,
    this.canEdit = false,
    this.published = true,
    this.fromDevice = false,
    this.commentCount = 0,
    this.cookedCount = 0,
    this.ratingAverage,
    this.ratingCount = 0,
    this.myRating,
    this.forkedFromId,
    this.forks = 0,
    this.categories = const [],
    this.cuisine,
    this.reactions = Reactions.none,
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
  final int? prepMinutes;
  final int? cookMinutes;
  final Difficulty? difficulty;
  final List<IngredientGroup> ingredients;
  final List<RecipeStep> steps;
  final String? tips;
  final int likes;
  final int saves;
  final bool liked;
  final bool saved;
  final bool canEdit;
  final bool published;

  /// Shown from the copy saved on this device (the network was unavailable).
  final bool fromDevice;
  final int commentCount;
  final int cookedCount;
  final double? ratingAverage;
  final int ratingCount;

  /// The viewer's own stars (1–5), if they rated it.
  final int? myRating;

  /// The recipe this one is a version of (a fork), if any.
  final String? forkedFromId;

  /// How many versions others made of this recipe.
  final int forks;

  /// Its categories and cuisine (value is the slug), shown as links to browse similar recipes.
  final List<TaxonomyOption> categories;
  final TaxonomyOption? cuisine;

  /// The emoji people reacted with, and the viewer's own. Not kept in the offline copy.
  final Reactions reactions;

  bool get isRtl => language == 'he' || language == 'ar';

  Map<String, Ingredient> get ingredientsById => {
    for (final group in ingredients)
      for (final item in group.items) item.id: item,
  };

  RecipeDetail copyWith({
    bool? liked,
    int? likes,
    bool? saved,
    int? saves,
    bool? fromDevice,
    int? commentCount,
    int? cookedCount,
    ({int? mine, double? average, int count})? rating,
  }) => RecipeDetail(
    id: id,
    title: title,
    language: language,
    description: description,
    coverUrl: coverUrl,
    author: author,
    servings: servings,
    servingsUnit: servingsUnit,
    totalMinutes: totalMinutes,
    prepMinutes: prepMinutes,
    cookMinutes: cookMinutes,
    difficulty: difficulty,
    ingredients: ingredients,
    steps: steps,
    tips: tips,
    likes: likes ?? this.likes,
    saves: saves ?? this.saves,
    liked: liked ?? this.liked,
    saved: saved ?? this.saved,
    canEdit: canEdit,
    published: published,
    fromDevice: fromDevice ?? this.fromDevice,
    commentCount: commentCount ?? this.commentCount,
    cookedCount: cookedCount ?? this.cookedCount,
    ratingAverage: rating == null ? ratingAverage : rating.average,
    ratingCount: rating?.count ?? ratingCount,
    myRating: rating == null ? myRating : rating.mine,
    forkedFromId: forkedFromId,
    forks: forks,
    categories: categories,
    cuisine: cuisine,
    reactions: reactions,
  );

  /// The on-device storage format of the offline library (not an API shape).
  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'language': language,
    'description': description,
    'cover_url': coverUrl,
    'author': {
      'id': author.id,
      'handle': author.handle,
      'display_name': author.displayName,
      'avatar_url': author.avatarUrl,
      'default_avatar': author.defaultAvatar,
    },
    'servings': servings,
    'servings_unit': servingsUnit,
    'total_minutes': totalMinutes,
    'prep_minutes': prepMinutes,
    'cook_minutes': cookMinutes,
    'difficulty': difficulty?.name,
    'tips': tips,
    'likes': likes,
    'saves': saves,
    'liked': liked,
    'saved': saved,
    'can_edit': canEdit,
    'published': published,
    'comment_count': commentCount,
    'cooked_count': cookedCount,
    'rating_average': ratingAverage,
    'rating_count': ratingCount,
    'my_rating': myRating,
    'forked_from_id': forkedFromId,
    'forks': forks,
    'categories': [
      for (final c in categories) {'slug': c.value, 'name': c.label},
    ],
    'cuisine': cuisine == null ? null : {'slug': cuisine!.value, 'name': cuisine!.label},
    'ingredients': [
      for (final g in ingredients)
        {
          'title': g.title,
          'items': [
            for (final i in g.items)
              {'id': i.id, 'display': i.display, 'optional': i.optional, 'image_url': i.imageUrl},
          ],
        },
    ],
    'steps': [
      for (final s in steps)
        {
          'id': s.id,
          'number': s.number,
          'text': s.text,
          'section': s.section,
          'ingredient_ids': s.ingredientIds,
          'minutes': s.minutes,
          'time_kind': s.timeKind,
          'media': s.media?.toJson(),
          'timers': [
            for (final t in s.timers) {'id': t.id, 'seconds': t.seconds, 'label': t.label},
          ],
        },
    ],
  };

  factory RecipeDetail.fromJson(Map<String, Object?> json) {
    List<Map<String, Object?>> list(Object? value) => [
      for (final item in (value as List?) ?? const []) (item as Map).cast<String, Object?>(),
    ];
    final author = (json['author']! as Map).cast<String, Object?>();
    return RecipeDetail(
      id: json['id']! as String,
      title: json['title']! as String,
      language: json['language']! as String,
      description: json['description'] as String?,
      coverUrl: json['cover_url'] as String?,
      author: Author(
        id: author['id']! as String,
        handle: author['handle']! as String,
        displayName: author['display_name']! as String,
        avatarUrl: author['avatar_url'] as String?,
        defaultAvatar: author['default_avatar'] as String?,
      ),
      servings: (json['servings']! as num).toDouble(),
      servingsUnit: json['servings_unit']! as String,
      totalMinutes: json['total_minutes'] as int?,
      prepMinutes: json['prep_minutes'] as int?,
      cookMinutes: json['cook_minutes'] as int?,
      difficulty: Difficulty.values.asNameMap()[json['difficulty']],
      tips: json['tips'] as String?,
      likes: json['likes'] as int? ?? 0,
      saves: json['saves'] as int? ?? 0,
      liked: json['liked'] as bool? ?? false,
      saved: json['saved'] as bool? ?? false,
      canEdit: json['can_edit'] as bool? ?? false,
      published: json['published'] as bool? ?? true,
      commentCount: json['comment_count'] as int? ?? 0,
      cookedCount: json['cooked_count'] as int? ?? 0,
      ratingAverage: (json['rating_average'] as num?)?.toDouble(),
      ratingCount: json['rating_count'] as int? ?? 0,
      myRating: json['my_rating'] as int?,
      forkedFromId: json['forked_from_id'] as String?,
      forks: json['forks'] as int? ?? 0,
      categories: [
        for (final c in list(json['categories']))
          TaxonomyOption(c['slug']! as String, c['name']! as String),
      ],
      cuisine: switch (json['cuisine']) {
        final Map<Object?, Object?> c => TaxonomyOption(c['slug']! as String, c['name']! as String),
        _ => null,
      },
      ingredients: [
        for (final g in list(json['ingredients']))
          IngredientGroup(
            title: g['title'] as String?,
            items: [
              for (final i in list(g['items']))
                Ingredient(
                  id: i['id']! as String,
                  display: i['display']! as String,
                  optional: i['optional'] as bool? ?? false,
                  imageUrl: i['image_url'] as String?,
                ),
            ],
          ),
      ],
      steps: [
        for (final s in list(json['steps']))
          RecipeStep(
            id: s['id']! as String,
            number: s['number']! as int,
            text: s['text']! as String,
            section: s['section'] as String?,
            minutes: s['minutes'] as int?,
            timeKind: s['time_kind'] as String?,
            ingredientIds: [
              for (final id in (s['ingredient_ids'] as List?) ?? const []) id as String,
            ],
            media: StepMedia.fromJson(s['media']),
            timers: [
              for (final t in list(s['timers']))
                TimerSpec(
                  id: t['id']! as String,
                  seconds: t['seconds']! as int,
                  label: t['label'] as String?,
                ),
            ],
          ),
      ],
    );
  }

  RecipeCardData toCard() => RecipeCardData(
    id: id,
    title: title,
    author: author,
    coverUrl: coverUrl,
    totalMinutes: totalMinutes,
    likes: likes,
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

Author authorFrom(api.UserSummary u) => Author(
  id: u.id,
  handle: u.handle,
  displayName: u.displayName,
  avatarUrl: u.avatarUrl,
  defaultAvatar: avatarKey(u.defaultAvatar),
);

/// The API's name for a default avatar (`rolling_pin`), which the drawings are keyed by.
String avatarKey(api.DefaultAvatar avatar) =>
    avatar.name.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');

RecipeCardData cardFrom(api.RecipeSummary r) => RecipeCardData(
  id: r.id,
  title: r.title,
  author: authorFrom(r.author),
  coverUrl: r.cover?.url,
  totalMinutes: r.totalMinutes,
  difficulty: Difficulty.values.asNameMap()[r.difficulty?.name],
  likes: r.stats.likes,
  rating: r.stats.ratingAvg == null ? null : double.tryParse(r.stats.ratingAvg!),
  cooked: r.stats.cooked,
);

/// A step's photo or video; null when it has none or it isn't ready yet. A video needs both its
/// clip and its poster frame.
StepMedia? stepMediaFrom(api.MediaRef? m) {
  if (m == null) return null;
  final image = m.urls?['md'] ?? m.urls?['lg'] ?? m.url;
  if (image == null) return null;
  final isVideo = m.kind == api.MediaKind.video;
  if (isVideo && m.videoUrl == null) return null;
  return StepMedia(
    imageUrl: image,
    videoUrl: isVideo ? m.videoUrl : null,
    durationMs: isVideo ? m.durationMs : null,
    width: m.width,
    height: m.height,
    alt: m.alt,
  );
}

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
          minutes: s.minutes,
          timeKind: s.timeKind?.name,
          media: stepMediaFrom(s.media),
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
    prepMinutes: d.times.prepMinutes,
    cookMinutes: d.times.cookMinutes,
    difficulty: Difficulty.values.asNameMap()[d.difficulty?.name],
    ingredients: [
      for (final section in d.ingredientSections)
        IngredientGroup(
          title: section.title,
          items: [
            for (final i in section.items)
              Ingredient(
                id: i.id,
                display: i.display,
                optional: i.optional,
                imageUrl: i.ingredient?.imageUrl,
              ),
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
    commentCount: d.stats.comments,
    cookedCount: d.stats.cooked,
    ratingAverage: d.stats.ratingAvg == null ? null : double.tryParse(d.stats.ratingAvg!),
    ratingCount: d.stats.ratingCount,
    myRating: d.viewer.rating,
    forkedFromId: d.forkedFromId,
    forks: d.stats.forks,
    categories: [for (final c in d.categories) TaxonomyOption(c.slug, c.name)],
    cuisine: d.cuisine == null ? null : TaxonomyOption(d.cuisine!.slug, d.cuisine!.name),
    reactions: reactionsFrom(d.viewer.reactions),
  );
}

/// The browse taxonomy: categories and cuisines by slug, dietary flags by code.
typedef Taxonomy = ({
  List<TaxonomyOption> categories,
  List<TaxonomyOption> diets,
  List<TaxonomyOption> cuisines,
});

/// "4" for 4.0, "1.5" for 1.5.
String formatServings(double value) =>
    value == value.roundToDouble() ? value.toInt().toString() : value.toStringAsFixed(1);
