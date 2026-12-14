import 'package:built_value/serializer.dart';
import 'package:crispai_api/crispai_api.dart' as api;
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api.dart';
import 'draft.dart';
import 'recipe_in.dart';

final recipeRemoteProvider = Provider<RecipeRemote>(
  (ref) => ApiRecipeRemote(ref.watch(apiProvider)),
);

/// A recipe as the server has it, split into what the editor shows and the base it saves against.
class ServerRecipe {
  const ServerRecipe({required this.id, required this.form, required this.base});
  final String id;
  final DraftForm form;
  final DraftBase base;
}

/// Sync failures the queue reacts to. Anything else is treated like [SyncOffline].
sealed class SyncFailure implements Exception {
  const SyncFailure();
}

/// No connection or a server error: keep the op and retry later.
class SyncOffline extends SyncFailure {
  const SyncOffline();
}

/// Signed out (the refresh token is gone): keep the op until the user signs in again.
class SyncUnauthorized extends SyncFailure {
  const SyncUnauthorized();
}

/// `412`: the server copy changed. [currentVersion] is the server's version.
class SyncConflict extends SyncFailure {
  const SyncConflict(this.currentVersion);
  final int currentVersion;
}

/// A 4xx the user must fix (for example `not_ready` or `email_not_verified`).
class SyncRejected extends SyncFailure {
  const SyncRejected(this.code);
  final String code;
}

/// The recipe write endpoints the sync queue uses.
abstract class RecipeRemote {
  Future<List<ParsedLine>> parseIngredients(String text);

  /// Detected timer durations in seconds.
  Future<List<int>> detectTimers(String text);
  Future<ServerRecipe> fetch(String id);
  Future<ServerRecipe> create(Map<String, Object?> body);
  Future<ServerRecipe> replace(String id, int version, Map<String, Object?> body);
  Future<ServerRecipe> publish(String id, int version);
  Future<void> delete(String id);
}

class ApiRecipeRemote implements RecipeRemote {
  ApiRecipeRemote(this._api);
  final api.CrispaiApi _api;

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<List<ParsedLine>> parseIngredients(String text) => _guard(() async {
    final response = await _api.getParsingApi().parseIngredients(
      parseIngredientsIn: api.ParseIngredientsIn((b) => b.text = text),
    );
    return [
      for (final p in response.data ?? <api.ParsedIngredient>[])
        ParsedLine(
          rawText: p.rawText,
          name: p.name,
          section: p.section,
          quantityMin: p.quantity?.min,
          quantityMax: p.quantity?.max,
          unitCode: p.unitCode,
          note: p.note,
          optional: p.optional,
          confidence: p.confidence.toDouble(),
        ),
    ];
  });

  @override
  Future<List<int>> detectTimers(String text) => _guard(() async {
    final response = await _api.getParsingApi().parseTimers(
      parseTimersIn: api.ParseTimersIn((b) => b.text = text),
    );
    return [for (final t in response.data ?? <api.DetectedTimer>[]) t.durationSeconds];
  });

  // The write bodies are `RecipeIn` JSON built by `buildRecipeIn`: the generated builders
  // cannot express its `anyOf(number, string)` fields, so these calls go through Dio directly
  // and read the response with the generated serializers.
  Future<ServerRecipe> _document(Future<Response<Object?>> request) => _guard(() async {
    final response = await request;
    final doc = _api.serializers.deserializeWith(api.RecipeDocument.serializer, response.data)!;
    return serverRecipeFrom(doc, _api.serializers);
  });

  Options _ifMatch(int version) => Options(headers: {'If-Match': '"$version"'});

  @override
  Future<ServerRecipe> fetch(String id) => _document(_api.dio.get<Object?>('/v1/recipes/$id'));

  @override
  Future<ServerRecipe> create(Map<String, Object?> body) =>
      _document(_api.dio.post<Object?>('/v1/recipes', data: body));

  @override
  Future<ServerRecipe> replace(String id, int version, Map<String, Object?> body) =>
      _document(_api.dio.put<Object?>('/v1/recipes/$id', data: body, options: _ifMatch(version)));

  @override
  Future<ServerRecipe> publish(String id, int version) =>
      _document(_api.dio.post<Object?>('/v1/recipes/$id/publish', options: _ifMatch(version)));

  @override
  Future<void> delete(String id) => _guard(() => _api.getRecipesApi().recipesDelete(recipeId: id));
}

SyncFailure _failure(DioException e) {
  final status = e.response?.statusCode;
  final data = e.response?.data;
  final code = problemCode(e);
  if (status == null || status >= 500 || status == 429 || status == 408) return const SyncOffline();
  if (status == 401) return const SyncUnauthorized();
  if (status == 412) {
    final current = data is Map ? data['current_version'] : null;
    return SyncConflict(current is int ? current : -1);
  }
  if (status == 404) return const SyncRejected('not_found');
  if (status == 422) return SyncRejected(code ?? 'not_ready');
  return SyncRejected(code ?? 'rejected');
}

/// Maps a server document to the editor form and the base for the next save.
ServerRecipe serverRecipeFrom(api.RecipeDocument d, Serializers serializers) {
  Object? wire<T>(T? value) =>
      value == null ? null : serializers.serialize(value, specifiedType: FullType(T));
  final base = DraftBase(
    version: d.version,
    published: d.status == api.RecipeStatus.published,
    visibility: wire<api.Visibility>(d.visibility) as String? ?? 'public',
    ingredientSections: [
      for (final s in d.ingredientSections)
        BaseSection(
          id: s.id,
          title: s.title,
          items: [
            for (final i in s.items)
              BaseIngredient(
                i.id,
                i.rawText.isEmpty ? i.display : i.rawText,
                name: i.name,
                ingredient: switch (i.ingredient) {
                  final ref? => DraftIngredientLink(
                    id: ref.id,
                    name: ref.name,
                    imageUrl: ref.imageUrl,
                    pending: ref.pending ?? false,
                  ),
                  null => null,
                },
                authorIngredientId: i.matchSource == api.IngredientLineMatchSourceEnum.author
                    ? i.ingredient?.id
                    : null,
                unlinked: i.matchSource == api.IngredientLineMatchSourceEnum.none,
              ),
          ],
        ),
    ],
    stepSections: [
      for (final s in d.stepSections)
        BaseSection(
          id: s.id,
          title: s.title,
          items: [
            for (final st in s.steps)
              BaseStep(
                id: st.id,
                text: st.text,
                temperatureC: st.temperatureC,
                mediaId: st.media?.mediaId,
                minutes: st.minutes,
                timeKind: st.timeKind?.name,
                ingredientIds: st.ingredientIds.toList(),
                timers: [
                  for (final t in st.timers)
                    BaseTimer(id: t.id, seconds: t.durationSeconds, label: t.label),
                ],
              ),
          ],
        ),
    ],
    extra: {
      'cover_media_id': d.cover?.mediaId,
      'gallery_media_ids': [for (final g in d.gallery) g.mediaId],
      'difficulty': wire<api.Difficulty>(d.difficulty),
      'cuisine_id': d.cuisine?.id,
      'category_ids': [for (final c in d.categories) c.id],
      'tags': d.tags.toList(),
      'dietary_flags': d.dietaryFlags.toList(),
      'equipment': [
        for (final e in d.equipment) {'name': e.name, 'equipment_id': e.equipmentId},
      ],
      'links': [for (final l in d.links ?? const <api.RecipeLink>[]) l.url],
      'source': {
        'type': wire<api.SourceType>(d.source_.type),
        'name': d.source_.name,
        'url': d.source_.url,
      },
    },
  );
  String number(String? value) {
    final n = num.tryParse(value ?? '');
    if (n == null) return '';
    return n == n.roundToDouble() ? n.toInt().toString() : n.toString();
  }

  return ServerRecipe(
    id: d.id,
    base: base,
    form: DraftForm(
      title: d.title,
      language: d.language == 'en' ? 'en' : 'he',
      description: d.description ?? '',
      servings: number(d.servings.amount),
      servingsUnit: d.servings.unit,
      prepMinutes: d.times.prepMinutes?.toString() ?? '',
      cookMinutes: d.times.cookMinutes?.toString() ?? '',
      restMinutes: d.times.restMinutes?.toString() ?? '',
      ingredients: ingredientsText(base),
      steps: stepsText(base),
      tips: d.tips ?? '',
      coverMediaId: d.cover?.mediaId ?? '',
      coverUrl: d.cover?.url,
      stepMedia: {
        for (final section in d.stepSections)
          for (final st in section.steps)
            stepKey(st.text.replaceAll(RegExp(r'\s*\n\s*'), ' ')): ?draftStepMedia(st.media),
      },
    ),
  );
}

/// A step's media as the editor shows it; null while a video is still being prepared.
DraftStepMedia? draftStepMedia(api.MediaRef? m) {
  if (m == null) return null;
  final video = m.kind == api.MediaKind.video;
  if (video && m.videoUrl == null) return null;
  return DraftStepMedia(
    id: m.mediaId,
    isVideo: video,
    posterUrl: m.urls?['thumb'] ?? m.urls?['md'] ?? m.url,
    durationMs: video ? m.durationMs : null,
  );
}
