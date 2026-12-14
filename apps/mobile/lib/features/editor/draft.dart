import 'dart:convert';
import 'dart:math';

/// Offline recipe drafts: what the mobile editor edits and the sync queue uploads.
///
/// A draft is the editor form plus [DraftBase], a snapshot of the server document the form was
/// last saved against. The base keeps the ids of unchanged lines (so timers, step↔ingredient
/// links and cooking sessions survive edits), the `If-Match` version, and the fields the mobile
/// editor does not show yet (tags, categories, equipment…), which a full-document `PUT` must
/// send back unchanged.

/// A photo or short video picked for one step in the editor.
class DraftStepMedia {
  const DraftStepMedia({required this.id, this.isVideo = false, this.posterUrl, this.durationMs});

  final String id;
  final bool isVideo;

  /// The photo, or the video's poster frame, for the editor's thumbnail.
  final String? posterUrl;
  final int? durationMs;

  Map<String, Object?> toJson() => {
    'id': id,
    'video': isVideo,
    'poster_url': posterUrl,
    'duration_ms': durationMs,
  };

  static DraftStepMedia? fromJson(Object? value) {
    if (value is! Map || value['id'] is! String) return null;
    return DraftStepMedia(
      id: value['id'] as String,
      isVideo: value['video'] == true,
      posterUrl: value['poster_url'] as String?,
      durationMs: value['duration_ms'] as int?,
    );
  }
}

/// A catalog ingredient chosen for an ingredient line: what the editor shows next to the line.
class DraftIngredientLink {
  const DraftIngredientLink({
    required this.id,
    required this.name,
    this.imageUrl,
    this.pending = false,
  });

  final String id;
  final String name;
  final String? imageUrl;

  /// An ingredient this author added that the team hasn't approved yet. Only they see it.
  final bool pending;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'image_url': imageUrl,
    if (pending) 'pending': true,
  };

  static DraftIngredientLink? fromJson(Object? value) {
    if (value is! Map || value['id'] is! String) return null;
    return DraftIngredientLink(
      id: value['id'] as String,
      name: value['name'] as String? ?? '',
      imageUrl: value['image_url'] as String?,
      pending: value['pending'] == true,
    );
  }
}

/// The fields the mobile editor shows. Numbers stay as the text the user typed.
class DraftForm {
  const DraftForm({
    this.title = '',
    this.language = 'he',
    this.description = '',
    this.servings = '4',
    this.servingsUnit = 'servings',
    this.prepMinutes = '',
    this.cookMinutes = '',
    this.restMinutes = '',
    this.ingredients = '',
    this.steps = '',
    this.tips = '',
    this.coverMediaId,
    this.coverUrl,
    this.stepMedia = const {},
    this.ingredientLinks = const {},
  });

  final String title;

  /// `he` or `en`: the recipe's own language, which sets the direction of its content.
  final String language;
  final String description;
  final String servings;
  final String servingsUnit;
  final String prepMinutes;
  final String cookMinutes;
  final String restMinutes;

  /// One ingredient per line. A `Title:` line starts a section.
  final String ingredients;

  /// One step per line. A `Title:` line starts a section.
  final String steps;
  final String tips;

  /// The recipe photo picked in the editor: its media id, or `''` once it was removed. Null when
  /// the form never set one (drafts saved before the editor had a photo), so the photo the server
  /// had stays as it was.
  final String? coverMediaId;

  /// Where to show [coverMediaId] from, for the preview.
  final String? coverUrl;

  /// Photos and videos by step text (as `splitSteps` reads it). A step that is listed with
  /// null had its media removed; a step that isn't listed keeps whatever the server has.
  final Map<String, DraftStepMedia?> stepMedia;

  /// The author's own pick for an ingredient line, by the line's trimmed text. A line listed with
  /// null is "not a catalog ingredient"; a line that isn't listed keeps what the server has, or is
  /// matched by the server on save.
  final Map<String, DraftIngredientLink?> ingredientLinks;

  bool get isRtl => language == 'he';

  DraftForm copyWith({
    String? title,
    String? language,
    String? description,
    String? servings,
    String? servingsUnit,
    String? prepMinutes,
    String? cookMinutes,
    String? restMinutes,
    String? ingredients,
    String? steps,
    String? tips,
    Map<String, DraftStepMedia?>? stepMedia,
    Map<String, DraftIngredientLink?>? ingredientLinks,
  }) => DraftForm(
    title: title ?? this.title,
    language: language ?? this.language,
    description: description ?? this.description,
    servings: servings ?? this.servings,
    servingsUnit: servingsUnit ?? this.servingsUnit,
    prepMinutes: prepMinutes ?? this.prepMinutes,
    cookMinutes: cookMinutes ?? this.cookMinutes,
    restMinutes: restMinutes ?? this.restMinutes,
    ingredients: ingredients ?? this.ingredients,
    steps: steps ?? this.steps,
    tips: tips ?? this.tips,
    coverMediaId: coverMediaId,
    coverUrl: coverUrl,
    stepMedia: stepMedia ?? this.stepMedia,
    ingredientLinks: ingredientLinks ?? this.ingredientLinks,
  );

  Map<String, Object?> toJson() => {
    'title': title,
    'language': language,
    'description': description,
    'servings': servings,
    'servings_unit': servingsUnit,
    'prep': prepMinutes,
    'cook': cookMinutes,
    'rest': restMinutes,
    'ingredients': ingredients,
    'steps': steps,
    'tips': tips,
    if (coverMediaId != null) 'cover_media_id': coverMediaId,
    if (coverUrl != null) 'cover_url': coverUrl,
    if (stepMedia.isNotEmpty)
      'step_media': {for (final e in stepMedia.entries) e.key: e.value?.toJson()},
    if (ingredientLinks.isNotEmpty)
      'ingredient_links': {for (final e in ingredientLinks.entries) e.key: e.value?.toJson()},
  };

  factory DraftForm.fromJson(Map<String, Object?> json) {
    String s(String key, String fallback) => json[key] as String? ?? fallback;
    return DraftForm(
      title: s('title', ''),
      language: s('language', 'he'),
      description: s('description', ''),
      servings: s('servings', '4'),
      servingsUnit: s('servings_unit', 'servings'),
      prepMinutes: s('prep', ''),
      cookMinutes: s('cook', ''),
      restMinutes: s('rest', ''),
      ingredients: s('ingredients', ''),
      steps: s('steps', ''),
      tips: s('tips', ''),
      coverMediaId: json['cover_media_id'] as String?,
      coverUrl: json['cover_url'] as String?,
      stepMedia: {
        for (final e in ((json['step_media'] as Map?) ?? const {}).entries)
          if (e.key is String) e.key as String: DraftStepMedia.fromJson(e.value),
      },
      ingredientLinks: {
        for (final e in ((json['ingredient_links'] as Map?) ?? const {}).entries)
          if (e.key is String) e.key as String: DraftIngredientLink.fromJson(e.value),
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DraftForm && jsonEncode(toJson()) == jsonEncode(other.toJson());

  @override
  int get hashCode => jsonEncode(toJson()).hashCode;
}

class BaseIngredient {
  const BaseIngredient(
    this.id,
    this.rawText, {
    this.name,
    this.ingredient,
    this.authorIngredientId,
    this.unlinked = false,
  });
  final String id;
  final String rawText;

  /// The ingredient name the server read from the line, e.g. "קמח" for "2 כוסות קמח".
  final String? name;

  /// The catalog ingredient the line is linked to now, however it was linked.
  final DraftIngredientLink? ingredient;

  /// The catalog ingredient the author chose for this line (on the web), kept while the line's
  /// text stays the same. Lines the server linked on its own are matched again on save.
  final String? authorIngredientId;

  /// The author said this line is not a catalog ingredient.
  final bool unlinked;
}

class BaseTimer {
  const BaseTimer({required this.id, required this.seconds, this.label});
  final String id;
  final int seconds;
  final String? label;
}

class BaseStep {
  const BaseStep({
    required this.id,
    required this.text,
    this.temperatureC,
    this.mediaId,
    this.minutes,
    this.timeKind,
    this.timers = const [],
    this.ingredientIds = const [],
  });
  final String id;
  final String text;
  final String? temperatureC;
  final String? mediaId;

  /// The step's own time (set on the website); kept as is when the step is saved unchanged.
  final int? minutes;

  /// `prep`, `cook` or `rest`, with [minutes].
  final String? timeKind;
  final List<BaseTimer> timers;
  final List<String> ingredientIds;
}

class BaseSection<T> {
  const BaseSection({required this.id, this.title, required this.items});
  final String id;
  final String? title;
  final List<T> items;
}

/// The server document a draft was last saved against (see the library comment).
class DraftBase {
  const DraftBase({
    required this.version,
    this.published = false,
    this.ingredientSections = const [],
    this.stepSections = const [],
    this.visibility = 'public',
    this.extra = const {},
  });

  final int version;
  final bool published;
  final List<BaseSection<BaseIngredient>> ingredientSections;
  final List<BaseSection<BaseStep>> stepSections;
  final String visibility;

  /// `RecipeIn` fields the mobile editor does not edit, already in request shape
  /// (`cover_media_id`, `tags`, `equipment`, `source`…). Sent back unchanged on every save.
  final Map<String, Object?> extra;

  DraftBase copyWith({int? version}) => DraftBase(
    version: version ?? this.version,
    published: published,
    ingredientSections: ingredientSections,
    stepSections: stepSections,
    visibility: visibility,
    extra: extra,
  );

  Map<String, Object?> toJson() => {
    'version': version,
    'published': published,
    'visibility': visibility,
    'extra': extra,
    'ingredient_sections': [
      for (final s in ingredientSections)
        {
          'id': s.id,
          'title': s.title,
          'items': [
            for (final i in s.items)
              {
                'id': i.id,
                'raw_text': i.rawText,
                'name': ?i.name,
                'ingredient': ?i.ingredient?.toJson(),
                'author_ingredient_id': ?i.authorIngredientId,
                if (i.unlinked) 'unlinked': true,
              },
          ],
        },
    ],
    'step_sections': [
      for (final s in stepSections)
        {
          'id': s.id,
          'title': s.title,
          'steps': [
            for (final st in s.items)
              {
                'id': st.id,
                'text': st.text,
                'temperature_c': st.temperatureC,
                'media_id': st.mediaId,
                'minutes': st.minutes,
                'time_kind': st.timeKind,
                'ingredient_ids': st.ingredientIds,
                'timers': [
                  for (final t in st.timers) {'id': t.id, 'seconds': t.seconds, 'label': t.label},
                ],
              },
          ],
        },
    ],
  };

  factory DraftBase.fromJson(Map<String, Object?> json) {
    List<Map<String, Object?>> list(Object? value) => [
      for (final item in (value as List?) ?? const []) (item as Map).cast<String, Object?>(),
    ];
    return DraftBase(
      version: json['version'] as int,
      published: json['published'] as bool? ?? false,
      visibility: json['visibility'] as String? ?? 'public',
      extra: (json['extra'] as Map?)?.cast<String, Object?>() ?? const {},
      ingredientSections: [
        for (final s in list(json['ingredient_sections']))
          BaseSection(
            id: s['id'] as String,
            title: s['title'] as String?,
            items: [
              for (final i in list(s['items']))
                BaseIngredient(
                  i['id'] as String,
                  i['raw_text'] as String,
                  name: i['name'] as String?,
                  ingredient: DraftIngredientLink.fromJson(i['ingredient']),
                  authorIngredientId: i['author_ingredient_id'] as String?,
                  unlinked: i['unlinked'] as bool? ?? false,
                ),
            ],
          ),
      ],
      stepSections: [
        for (final s in list(json['step_sections']))
          BaseSection(
            id: s['id'] as String,
            title: s['title'] as String?,
            items: [
              for (final st in list(s['steps']))
                BaseStep(
                  id: st['id'] as String,
                  text: st['text'] as String,
                  temperatureC: st['temperature_c'] as String?,
                  mediaId: st['media_id'] as String?,
                  minutes: st['minutes'] as int?,
                  timeKind: st['time_kind'] as String?,
                  ingredientIds: [
                    for (final id in (st['ingredient_ids'] as List?) ?? const []) id as String,
                  ],
                  timers: [
                    for (final t in list(st['timers']))
                      BaseTimer(
                        id: t['id'] as String,
                        seconds: t['seconds'] as int,
                        label: t['label'] as String?,
                      ),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

enum SyncState {
  /// Every local edit is on the server.
  synced,

  /// Local edits wait in the sync queue (offline, or not sent yet).
  pending,

  /// The server copy changed since this draft was loaded (412). The user picks a side.
  conflict,

  /// The server rejected the draft (for example 422). The next edit retries.
  failed,
}

class Draft {
  const Draft({
    required this.localId,
    required this.ownerId,
    required this.form,
    required this.updatedAt,
    this.serverId,
    this.base,
    this.localRevision = 0,
    this.syncedRevision = 0,
    this.conflictVersion,
    this.syncError,
    this.publishRequested = false,
  });

  final String localId;
  final String ownerId;
  final String? serverId;
  final DraftForm form;
  final DraftBase? base;

  /// Bumped on every local edit. Equal to [syncedRevision] once the server has the edit.
  final int localRevision;
  final int syncedRevision;

  /// The server's version when a save hit a conflict.
  final int? conflictVersion;

  /// A short error code from the last failed sync (`not_ready`, `email_not_verified`…).
  final String? syncError;
  final bool publishRequested;
  final DateTime updatedAt;

  bool get published => base?.published ?? false;

  SyncState get state {
    if (conflictVersion != null) return SyncState.conflict;
    if (syncError != null) return SyncState.failed;
    if (localRevision != syncedRevision || serverId == null || publishRequested) {
      return SyncState.pending;
    }
    return SyncState.synced;
  }
}

/// A random local id for a draft that has no server id yet.
String newLocalId([Random? random]) {
  final r = random ?? Random.secure();
  return 'd_${List.generate(16, (_) => r.nextInt(16).toRadixString(16)).join()}';
}
