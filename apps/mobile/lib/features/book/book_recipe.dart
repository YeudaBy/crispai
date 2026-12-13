import 'dart:math';

import '../editor/draft.dart';
import '../editor/recipe_in.dart' show sectionHeader, splitSteps;
import '../recipes/domain.dart';
import 'quantity_scale.dart';
import 'timer_detect.dart';

/// Recipes in the user's own book on this device. Pure functions: the book editor's text ⇄ the
/// `RecipeDetail` the recipe page and chef mode show, and local scaling.
///
/// Everything works at the JSON level of `RecipeDetail.toJson`, so fields this file does not
/// know about (a step's photo, its own time…) survive an edit of a copied cloud recipe.

const bookIdPrefix = 'b_';

bool isBookRecipeId(String id) => id.startsWith(bookIdPrefix);

String newBookId([Random? random]) {
  final r = random ?? Random.secure();
  return '$bookIdPrefix${List.generate(16, (_) => r.nextInt(16).toRadixString(16)).join()}';
}

final _bullet = RegExp(r'^\s*[-•*]\s+');
final _optional = RegExp(r'\(?\s*(?:optional|אופציונלי|לא חובה|רשות)\s*\)?', caseSensitive: false);
final _digits = RegExp(r'\d+');

int? _minutes(String text) {
  final m = _digits.firstMatch(text);
  if (m == null) return null;
  final value = int.parse(m[0]!);
  return value > 0 ? value : null;
}

/// Hands out the ids of an earlier version's lines to lines with the same text, so step links,
/// timers and photos stay with a line that did not change.
class _Reuse {
  _Reuse(Iterable<Map<String, Object?>> previous, String Function(Map<String, Object?>) key) {
    for (final item in previous) {
      _byText.putIfAbsent(key(item).trim(), () => []).add(item);
    }
  }
  final _byText = <String, List<Map<String, Object?>>>{};

  Map<String, Object?>? take(String text) {
    final list = _byText[text.trim()];
    if (list == null || list.isEmpty) return null;
    return list.removeAt(0);
  }
}

List<Map<String, Object?>> _maps(Object? value) => [
  for (final item in (value as List?) ?? const []) (item as Map).cast<String, Object?>(),
];

/// The recipe the book shows for [form]. [previous] is the entry's last `RecipeDetail` JSON:
/// unchanged lines keep their ids and everything attached to them.
Map<String, Object?> bookDetailFromForm({
  required String id,
  required DraftForm form,
  required Author author,
  Map<String, Object?>? previous,
}) {
  final before = previous ?? const <String, Object?>{};
  final oldIngredients = _Reuse([
    for (final g in _maps(before['ingredients'])) ..._maps(g['items']),
  ], (i) => i['display']! as String);
  final oldSteps = _Reuse(_maps(before['steps']), (s) => s['text']! as String);

  // Ingredients: one per line, a `Title:` line starts a section.
  final groups = <Map<String, Object?>>[];
  final used = <String>{};
  var counter = 0;
  String freshId(String prefix) {
    String id;
    do {
      id = '$prefix${++counter}';
    } while (used.contains(id));
    return id;
  }

  Map<String, Object?> group(String? title) => {'title': title, 'items': <Map<String, Object?>>[]};
  var current = group(null);
  groups.add(current);
  for (final raw in form.ingredients.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final header = sectionHeader(line);
    if (header != null) {
      current = group(header);
      groups.add(current);
      continue;
    }
    final display = line.replaceFirst(_bullet, '').trim();
    if (display.isEmpty) continue;
    final old = oldIngredients.take(display);
    final itemId = old != null && !used.contains(old['id']) ? old['id']! as String : freshId('i');
    used.add(itemId);
    (current['items']! as List<Map<String, Object?>>).add({
      ...?old,
      'id': itemId,
      'display': display,
      'optional': old?['optional'] as bool? ?? _optional.hasMatch(display),
    });
  }
  groups.removeWhere((g) => (g['items']! as List).isEmpty);

  // Steps: the editor's rules (numbering removed, `Title:` sections).
  final steps = <Map<String, Object?>>[];
  var number = 0;
  for (final section in splitSteps(form.steps)) {
    for (final text in section.steps) {
      number++;
      final old = oldSteps.take(text);
      if (old != null && !used.contains(old['id'])) {
        used.add(old['id']! as String);
        steps.add({...old, 'number': number, 'section': section.title});
        continue;
      }
      final stepId = freshId('s');
      used.add(stepId);
      steps.add({
        'id': stepId,
        'number': number,
        'text': text,
        'section': section.title,
        'ingredient_ids': const <String>[],
        'timers': [
          for (final (i, timer) in detectTimers(text).indexed)
            {'id': '$stepId-t${i + 1}', 'seconds': timer.seconds, 'label': timer.text},
        ],
      });
    }
  }

  // A step's link to an ingredient that is gone now would point at nothing.
  final ingredientIds = {
    for (final g in groups)
      for (final i in g['items']! as List<Map<String, Object?>>) i['id'],
  };
  for (final step in steps) {
    step['ingredient_ids'] = [
      for (final id in (step['ingredient_ids'] as List?) ?? const [])
        if (ingredientIds.contains(id)) id as String,
    ];
  }

  final prep = _minutes(form.prepMinutes);
  final cook = _minutes(form.cookMinutes);
  final rest = _minutes(form.restMinutes);
  final anyTime = prep != null || cook != null || rest != null;
  String? text(String value) => value.trim().isEmpty ? null : value.trim();

  return {
    ...before,
    'id': id,
    'title': form.title.trim(),
    'language': form.language,
    'description': text(form.description),
    'author': {
      'id': author.id,
      'handle': author.handle,
      'display_name': author.displayName,
      'avatar_url': author.avatarUrl,
      'default_avatar': author.defaultAvatar,
    },
    'servings': parseNumber(form.servings) ?? 4,
    'servings_unit': text(form.servingsUnit) ?? 'servings',
    'prep_minutes': prep,
    'cook_minutes': cook,
    'total_minutes': anyTime
        ? (prep ?? 0) + (cook ?? 0) + (rest ?? 0)
        : before['total_minutes'] as int?,
    'tips': text(form.tips),
    'ingredients': groups,
    'steps': steps,
    // Not on the network: no likes, saves or comments, and only the owner edits it.
    'likes': 0,
    'saves': 0,
    'liked': false,
    'saved': false,
    'can_edit': true,
    'published': false,
    'comment_count': 0,
    'cooked_count': 0,
    'rating_average': null,
    'rating_count': 0,
    'my_rating': null,
  };
}

/// The book editor's text for a recipe that has none yet (a copy of a cloud recipe).
DraftForm bookFormFromDetail(RecipeDetail recipe) {
  final ingredients = <String>[];
  for (final (i, group) in recipe.ingredients.indexed) {
    final title = group.title?.trim();
    if (title != null && title.isNotEmpty) {
      if (i > 0) ingredients.add('');
      ingredients.add('$title:');
    }
    ingredients.addAll(group.items.map((item) => item.display));
  }
  final steps = <String>[];
  String? section;
  for (final step in recipe.steps) {
    final title = step.section?.trim();
    if (title != null && title.isNotEmpty && title != section) {
      if (steps.isNotEmpty) steps.add('');
      steps.add('$title:');
    }
    section = title;
    steps.add(step.text.replaceAll(RegExp(r'\s*\n\s*'), ' '));
  }
  final prep = recipe.prepMinutes;
  final cook = recipe.cookMinutes;
  final total = recipe.totalMinutes;
  final rest = (prep != null || cook != null) && total != null
      ? total - (prep ?? 0) - (cook ?? 0)
      : null;
  return DraftForm(
    title: recipe.title,
    language: recipe.language == 'en' ? 'en' : 'he',
    description: recipe.description ?? '',
    servings: formatServings(recipe.servings),
    servingsUnit: recipe.servingsUnit,
    prepMinutes: prep?.toString() ?? '',
    cookMinutes: cook?.toString() ?? '',
    restMinutes: rest != null && rest > 0 ? '$rest' : '',
    ingredients: ingredients.join('\n'),
    steps: steps.join('\n'),
    tips: recipe.tips ?? '',
  );
}

/// [recipe] for [servings] instead of its own amount: each ingredient's leading quantity is
/// multiplied, the rest of the line kept as written.
RecipeDetail scaleBookRecipe(RecipeDetail recipe, double servings) {
  if (servings <= 0 || recipe.servings <= 0 || servings == recipe.servings) return recipe;
  final factor = servings / recipe.servings;
  final json = recipe.toJson();
  json['servings'] = servings;
  json['ingredients'] = [
    for (final g in _maps(json['ingredients']))
      {
        ...g,
        'items': [
          for (final i in _maps(g['items']))
            {...i, 'display': scaleIngredientLine(i['display']! as String, factor)},
        ],
      },
  ];
  return RecipeDetail.fromJson(json);
}

/// A cloud recipe as it goes into the book: the same content and credit, under a book id,
/// without the network's counts.
Map<String, Object?> bookCopyOf(RecipeDetail recipe, {required String id, String? coverUrl}) {
  final json = recipe.toJson();
  return {
    ...json,
    'id': id,
    'cover_url': coverUrl,
    'likes': 0,
    'saves': 0,
    'liked': false,
    'saved': false,
    'can_edit': true,
    'published': false,
    'comment_count': 0,
    'cooked_count': 0,
    'rating_average': null,
    'rating_count': 0,
    'my_rating': null,
  };
}
