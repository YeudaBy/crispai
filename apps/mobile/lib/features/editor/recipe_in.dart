import 'draft.dart';

/// Draft form ⇄ `RecipeIn` request body. Pure functions, mirrored from the web editor
/// (`apps/web/src/features/editor/model.ts`) so both clients save recipes the same way.
///
/// Ingredients and steps are edited as text. On save the ingredient text is parsed by the API
/// (`POST /v1/parse/ingredients`) and new step text gets timer detection
/// (`POST /v1/parse/timers`). Lines whose text did not change keep their ids.

final _section = RegExp(r'^(.{1,60}):\s*$');
final _numbering = RegExp(r'^\s*(?:\d{1,2}[.)]|[-•*])\s+');

/// The section title of a `Title:` line, or null for an ordinary line.
String? sectionHeader(String line) {
  final match = _section.firstMatch(line.trim());
  if (match == null) return null;
  return match.group(1)!.replaceFirst(RegExp(r'^#+\s*'), '').trim();
}

typedef StepGroup = ({String? title, List<String> steps});

/// A step line as the editor keys it: trimmed, without its "1." numbering, at most 2000 chars.
String stepKey(String line) => _clip(line.trim().replaceFirst(_numbering, '').trim(), 2000);

/// Keeps each step's photo or video with it while the steps text is edited: when the number of
/// steps stays the same, a step whose wording changed takes its media along.
Map<String, DraftStepMedia?> moveStepMedia(
  String before,
  String after,
  Map<String, DraftStepMedia?> media,
) {
  if (media.isEmpty) return media;
  List<String> keys(String text) => [for (final s in splitSteps(text)) ...s.steps];
  final old = keys(before);
  final now = keys(after);
  if (old.length != now.length) return media;
  final moved = Map<String, DraftStepMedia?>.of(media);
  for (var i = 0; i < old.length; i++) {
    if (old[i] == now[i] || !media.containsKey(old[i]) || now.contains(old[i])) continue;
    moved[now[i]] = media[old[i]];
    moved.remove(old[i]);
  }
  return moved;
}

/// Step lines grouped by section, numbering ("1.", "2)", "-") removed.
List<StepGroup> splitSteps(String text) {
  final sections = <StepGroup>[(title: null, steps: <String>[])];
  for (final raw in text.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final header = sectionHeader(line);
    if (header != null) {
      sections.add((title: header, steps: <String>[]));
      continue;
    }
    final step = stepKey(line);
    if (step.isNotEmpty) sections.last.steps.add(step);
  }
  return [
    for (final (i, s) in sections.indexed)
      if (s.steps.isNotEmpty || (i > 0 && s.title != null)) s,
  ];
}

String _joinSections<T>(List<BaseSection<T>> sections, String Function(T) line) {
  final out = <String>[];
  final filled = sections.where((s) => s.items.isNotEmpty).toList();
  for (final (i, section) in filled.indexed) {
    if (section.title != null && section.title!.isNotEmpty) {
      if (i > 0) out.add('');
      out.add('${section.title}:');
    }
    out.addAll(section.items.map(line));
  }
  return out.join('\n');
}

String ingredientsText(DraftBase base) => _joinSections(base.ingredientSections, (i) => i.rawText);

String stepsText(DraftBase base) =>
    _joinSections(base.stepSections, (s) => s.text.replaceAll(RegExp(r'\s*\n\s*'), ' '));

/// One ingredient line as the parse endpoint returned it.
class ParsedLine {
  const ParsedLine({
    required this.rawText,
    required this.name,
    this.section,
    this.quantityMin,
    this.quantityMax,
    this.unitCode,
    this.note,
    this.optional = false,
    this.confidence = 1,
  });

  final String rawText;
  final String name;
  final String? section;
  final String? quantityMin;
  final String? quantityMax;
  final String? unitCode;
  final String? note;
  final bool optional;
  final double confidence;
}

/// The `ingredient_id` and `unlinked` fields of one line: the pick made in this editor first,
/// then the author's earlier pick for the same line. With neither, the server matches the line.
Map<String, Object?> ingredientChoice(DraftForm form, String rawText, BaseIngredient? previous) {
  final key = rawText.trim();
  if (form.ingredientLinks.containsKey(key)) {
    final link = form.ingredientLinks[key];
    return {'ingredient_id': ?link?.id, 'unlinked': link == null};
  }
  return {'ingredient_id': ?previous?.authorIngredientId, 'unlinked': previous?.unlinked ?? false};
}

/// The ingredient lines of the ingredients text, trimmed, without section titles. Each line's
/// text is its key in [DraftForm.ingredientLinks].
List<String> ingredientLineKeys(String text) => [
  for (final raw in text.split('\n'))
    if (raw.trim() case final line when line.isNotEmpty && !_isIngredientHeader(line)) line,
];

/// A section title line as the API reads ingredients: `# Title`, or a short line that ends in a
/// colon and has no digits.
bool _isIngredientHeader(String line) {
  if (line.startsWith('#')) return line.replaceAll(RegExp(r'[#:׃\s]'), '').isNotEmpty;
  if (!(line.endsWith(':') || line.endsWith('׃')) || line.length > 60) return false;
  final title = line.replaceFirst(RegExp(r'[:׃]+$'), '').trim();
  return title.isNotEmpty && !RegExp(r'\d').hasMatch(title);
}

/// Step texts that are new or changed since [base], and so need timer detection.
List<String> stepsNeedingTimers(DraftForm form, DraftBase? base) {
  final known = {
    for (final s in base?.stepSections ?? const <BaseSection<BaseStep>>[])
      for (final st in s.items) st.text,
  };
  return [
    for (final s in splitSteps(form.steps))
      for (final text in s.steps)
        if (!known.contains(text)) text,
  ];
}

String _clip(String value, int max) => value.length <= max ? value : value.substring(0, max);

int? _minutes(String value) {
  final n = num.tryParse(value.trim())?.round();
  return n != null && n >= 0 && n <= 10080 ? n : null;
}

String _positive(String value, num fallback) {
  final n = num.tryParse(value.trim());
  final v = n != null && n > 0 ? (n > 100000 ? 100000 : n) : fallback;
  return v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}

/// Hands out each id of a previous section with the given title once.
String? Function(String?) _sectionIds<T>(List<BaseSection<T>> previous) {
  final pool = <String, List<String>>{};
  for (final s in previous) {
    (pool[s.title ?? ''] ??= []).add(s.id);
  }
  return (title) {
    final ids = pool[title ?? ''];
    return ids == null || ids.isEmpty ? null : ids.removeAt(0);
  };
}

/// Builds the full-document `RecipeIn` body for `POST /v1/recipes` or `PUT /v1/recipes/{id}`.
///
/// [detected] maps new step text to detected timer durations in seconds. [tmpId] makes the
/// temporary `tmp_…` ids the API expects for new lines.
Map<String, Object?> buildRecipeIn({
  required DraftForm form,
  required DraftBase? base,
  required List<ParsedLine> parsed,
  required Map<String, List<int>> detected,
  required String Function() tmpId,
}) {
  // Ingredients: an unchanged line (same raw text) keeps its id, each id at most once.
  final pool = <String, List<BaseIngredient>>{};
  for (final s in base?.ingredientSections ?? const <BaseSection<BaseIngredient>>[]) {
    for (final item in s.items) {
      (pool[item.rawText.trim()] ??= []).add(item);
    }
  }
  final ingredientSectionId = _sectionIds(base?.ingredientSections ?? const []);
  final ingredientSections = <Map<String, Object?>>[];
  final kept = <String>{};
  for (final line in parsed) {
    final title = line.section;
    if (ingredientSections.isEmpty || ingredientSections.last['title'] != title) {
      final id = ingredientSectionId(title);
      ingredientSections.add({'id': ?id, 'title': title, 'items': <Map<String, Object?>>[]});
    }
    final same = pool[line.rawText.trim()];
    final reused = same == null || same.isEmpty ? null : same.removeAt(0);
    final reuse = reused?.id;
    if (reuse != null) kept.add(reuse);
    final name = _clip(line.name.trim(), 120);
    (ingredientSections.last['items']! as List<Map<String, Object?>>).add({
      'id': reuse ?? tmpId(),
      'quantity': line.quantityMin == null
          ? null
          : {'min': line.quantityMin, 'max': line.quantityMax},
      'unit_code': line.unitCode,
      'name': name.isEmpty ? _clip(line.rawText, 120) : name,
      'note': line.note == null ? null : _clip(line.note!, 200),
      'optional': line.optional,
      'raw_text': _clip(line.rawText, 300),
      ...ingredientChoice(form, line.rawText, reused),
      'parse_confidence': line.confidence.clamp(0, 1),
    });
  }

  // Steps: an unchanged step keeps its id, timers and (still existing) ingredient links.
  final previousSteps = <String, List<BaseStep>>{};
  for (final s in base?.stepSections ?? const <BaseSection<BaseStep>>[]) {
    for (final step in s.items) {
      (previousSteps[step.text] ??= []).add(step);
    }
  }
  final stepSectionId = _sectionIds(base?.stepSections ?? const []);
  final stepSections = [
    for (final section in splitSteps(form.steps))
      {
        'id': ?stepSectionId(section.title),
        'title': section.title,
        'steps': [
          for (final text in section.steps)
            _step(text, previousSteps, kept, detected, form.stepMedia),
        ],
      },
  ];

  final title = _clip(form.title.trim(), 120);
  return {
    ...?base?.extra,
    if (form.coverMediaId case final cover?) 'cover_media_id': cover.isEmpty ? null : cover,
    'title': title.isEmpty ? '—' : title,
    'description': form.description.trim().isEmpty ? null : form.description.trim(),
    'language': form.language == 'en' ? 'en' : 'he',
    'servings': {
      'amount': _positive(form.servings, 4),
      'unit': form.servingsUnit.trim().isEmpty ? 'servings' : _clip(form.servingsUnit.trim(), 40),
    },
    'times': {
      'prep_minutes': _minutes(form.prepMinutes),
      'cook_minutes': _minutes(form.cookMinutes),
      'rest_minutes': _minutes(form.restMinutes),
    },
    'ingredient_sections': ingredientSections,
    'step_sections': stepSections,
    'tips': form.tips.trim().isEmpty ? null : _clip(form.tips.trim(), 4000),
    'visibility': base?.visibility ?? 'public',
  };
}

Map<String, Object?> _step(
  String text,
  Map<String, List<BaseStep>> previous,
  Set<String> keptIngredients,
  Map<String, List<int>> detected,
  Map<String, DraftStepMedia?> media,
) {
  // A step listed in the form's media uses that (null: removed); otherwise it keeps its own.
  final picked = media.containsKey(text);
  final olds = previous[text];
  final old = olds == null || olds.isEmpty ? null : olds.removeAt(0);
  if (old != null) {
    return {
      'id': old.id,
      'text': text,
      'temperature_c': old.temperatureC,
      'media_id': picked ? media[text]?.id : old.mediaId,
      // Both or neither, as the API requires.
      'minutes': old.timeKind == null ? null : old.minutes,
      'time_kind': old.minutes == null ? null : old.timeKind,
      'timers': [
        for (final t in old.timers) {'id': t.id, 'label': t.label, 'duration_seconds': t.seconds},
      ],
      'ingredient_ids': [
        for (final id in old.ingredientIds)
          if (keptIngredients.contains(id)) id,
      ],
    };
  }
  return {
    'text': text,
    'media_id': media[text]?.id,
    'timers': [
      for (final seconds in (detected[text] ?? const <int>[]).take(5))
        {'label': null, 'duration_seconds': seconds.clamp(1, 172800)},
    ],
    'ingredient_ids': <String>[],
  };
}
