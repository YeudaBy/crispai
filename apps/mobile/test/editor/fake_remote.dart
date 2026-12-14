import 'package:crispai/features/editor/draft.dart';
import 'package:crispai/features/editor/recipe_in.dart';
import 'package:crispai/features/editor/recipe_remote.dart';

/// An in-memory recipe server for sync tests.
class FakeRecipeRemote implements RecipeRemote {
  bool offline = false;

  /// Thrown (once) by the next write instead of answering.
  SyncFailure? failNext;

  /// Runs while a create or replace is "in flight", before it answers.
  Future<void> Function()? duringWrite;

  final recipes = <String, ServerRecipe>{};
  final calls = <String>[];
  final bodies = <Map<String, Object?>>[];
  int _ids = 0;

  void _check() {
    if (offline) throw const SyncOffline();
    final fail = failNext;
    if (fail != null) {
      failNext = null;
      throw fail;
    }
  }

  ServerRecipe _store(String id, Map<String, Object?> body, int version, {bool published = false}) {
    var n = 0;
    String sid(Object? id) => id is String && !id.startsWith('tmp_') ? id : 'srv-$id-${n++}';
    final ingredientSections = [
      for (final s in body['ingredient_sections']! as List)
        BaseSection(
          id: sid((s as Map)['id']),
          title: s['title'] as String?,
          items: [
            for (final i in s['items'] as List)
              BaseIngredient(
                sid((i as Map)['id']),
                i['raw_text'] as String,
                name: i['name'] as String?,
                ingredient: switch (i['ingredient_id']) {
                  final String id => DraftIngredientLink(id: id, name: 'catalog $id'),
                  _ => null,
                },
                authorIngredientId: i['ingredient_id'] as String?,
                unlinked: i['unlinked'] == true,
              ),
          ],
        ),
    ];
    final stepSections = [
      for (final s in body['step_sections']! as List)
        BaseSection(
          id: sid((s as Map)['id']),
          title: s['title'] as String?,
          items: [
            for (final st in s['steps'] as List)
              BaseStep(id: sid((st as Map)['id']), text: st['text'] as String),
          ],
        ),
    ];
    final base = DraftBase(
      version: version,
      published: published,
      ingredientSections: ingredientSections,
      stepSections: stepSections,
    );
    final recipe = ServerRecipe(
      id: id,
      base: base,
      form: DraftForm(
        title: body['title'] as String,
        ingredients: ingredientsText(base),
        steps: stepsText(base),
      ),
    );
    recipes[id] = recipe;
    return recipe;
  }

  @override
  Future<List<ParsedLine>> parseIngredients(String text) async {
    if (offline) throw const SyncOffline();
    String? section;
    final lines = <ParsedLine>[];
    for (final raw in text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty)) {
      final header = sectionHeader(raw);
      if (header != null) {
        section = header;
      } else {
        lines.add(ParsedLine(rawText: raw, name: raw, section: section));
      }
    }
    return lines;
  }

  @override
  Future<List<int>> detectTimers(String text) async {
    if (offline) throw const SyncOffline();
    return text.contains('10') ? [600] : [];
  }

  @override
  Future<ServerRecipe> fetch(String id) async {
    if (offline) throw const SyncOffline();
    calls.add('fetch $id');
    return recipes[id]!;
  }

  @override
  Future<ServerRecipe> create(Map<String, Object?> body) async {
    _check();
    calls.add('create');
    bodies.add(body);
    await duringWrite?.call();
    return _store('r${++_ids}', body, 1);
  }

  @override
  Future<ServerRecipe> replace(String id, int version, Map<String, Object?> body) async {
    _check();
    calls.add('replace $id@$version');
    bodies.add(body);
    final current = recipes[id]!.base.version;
    if (current != version) throw SyncConflict(current);
    await duringWrite?.call();
    return _store(id, body, version + 1);
  }

  @override
  Future<ServerRecipe> publish(String id, int version) async {
    _check();
    calls.add('publish $id@$version');
    final r = recipes[id]!;
    if (r.base.version != version) throw SyncConflict(r.base.version);
    if (r.base.ingredientSections.isEmpty || r.base.stepSections.isEmpty) {
      throw const SyncRejected('validation_error');
    }
    final published = ServerRecipe(
      id: id,
      form: r.form,
      base: DraftBase(
        version: version + 1,
        published: true,
        ingredientSections: r.base.ingredientSections,
        stepSections: r.base.stepSections,
      ),
    );
    recipes[id] = published;
    return published;
  }

  @override
  Future<void> delete(String id) async {
    _check();
    calls.add('delete $id');
    recipes.remove(id);
  }

  /// Someone else saved [id] (bumps the server version).
  void editElsewhere(String id, String title) {
    final r = recipes[id]!;
    recipes[id] = ServerRecipe(
      id: id,
      form: r.form.copyWith(title: title),
      base: r.base.copyWith(version: r.base.version + 1),
    );
  }
}
