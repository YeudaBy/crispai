import 'package:built_collection/built_collection.dart';
import 'package:crispai/features/editor/draft.dart';
import 'package:crispai/features/editor/recipe_in.dart';
import 'package:crispai/features/editor/recipe_remote.dart';
import 'package:crispai/features/editor/step_media_editor.dart';
import 'package:crispai_api/crispai_api.dart' as api;
import 'package:flutter_test/flutter_test.dart';

List<ParsedLine> parsedFrom(List<String> lines, [String? section]) => [
  for (final raw in lines) ParsedLine(rawText: raw, name: raw, section: section),
];

const base = DraftBase(
  version: 3,
  visibility: 'unlisted',
  extra: {
    'tags': ['eggs'],
    'cover_media_id': 'm1',
  },
  ingredientSections: [
    BaseSection(
      id: 'is1',
      items: [BaseIngredient('i1', '2 כפות שמן זית'), BaseIngredient('i2', '6 ביצים')],
    ),
  ],
  stepSections: [
    BaseSection(
      id: 'ss1',
      items: [
        BaseStep(
          id: 'st1',
          text: 'מחממים שמן ומבשלים 10 דקות.',
          timers: [BaseTimer(id: 't1', seconds: 600)],
          ingredientIds: ['i1', 'i2'],
          minutes: 10,
          timeKind: 'cook',
        ),
      ],
    ),
    BaseSection(
      id: 'ss2',
      title: 'להגשה',
      items: [BaseStep(id: 'st2', text: 'מפזרים פטרוזיליה.')],
    ),
  ],
);

void main() {
  test('section headers in Hebrew and English', () {
    expect(sectionHeader('לרוטב:'), 'לרוטב');
    expect(sectionHeader('# Glaze:'), 'Glaze');
    expect(sectionHeader('2 cups flour'), isNull);
  });

  test('steps split into sections with numbering removed', () {
    final groups = splitSteps('1. Mix\n2) Bake\n\nלהגשה:\n- לפזר');
    expect(groups.map((g) => g.title), [null, 'להגשה']);
    expect(groups.map((g) => g.steps), [
      ['Mix', 'Bake'],
      ['לפזר'],
    ]);
  });

  test('the base renders as editable text with section headers', () {
    expect(ingredientsText(base), '2 כפות שמן זית\n6 ביצים');
    expect(stepsText(base), 'מחממים שמן ומבשלים 10 דקות.\n\nלהגשה:\nמפזרים פטרוזיליה.');
  });

  test('only new or changed steps need timer detection', () {
    final form = DraftForm(steps: '${stepsText(base)}\nאוכלים חם.');
    expect(stepsNeedingTimers(form, base), ['אוכלים חם.']);
    expect(stepsNeedingTimers(form, null), hasLength(3));
  });

  test('unchanged lines keep ids, timers and links; new lines get tmp ids', () {
    var n = 0;
    final form = DraftForm(
      title: '  שקשוקה ',
      ingredients: '2 כפות שמן זית\n4 עגבניות',
      steps: 'מחממים שמן ומבשלים 10 דקות.\nשוברים ביצים ומבשלים 6 דקות.',
      servings: 'abc',
      prepMinutes: '15',
    );
    final body = buildRecipeIn(
      form: form,
      base: base,
      parsed: parsedFrom(['2 כפות שמן זית', '4 עגבניות']),
      detected: {
        'שוברים ביצים ומבשלים 6 דקות.': [360],
      },
      tmpId: () => 'tmp_${n++}',
    );

    expect(body['title'], 'שקשוקה');
    expect(body['visibility'], 'unlisted');
    expect(body['tags'], ['eggs']); // fields the mobile editor does not show are kept
    expect(body['cover_media_id'], 'm1');
    expect(body['servings'], {'amount': '4', 'unit': 'servings'});
    expect((body['times']! as Map)['prep_minutes'], 15);

    final ingredientSections = body['ingredient_sections']! as List;
    final items = (ingredientSections.single as Map)['items'] as List;
    expect((ingredientSections.single as Map)['id'], 'is1');
    expect(items.map((i) => (i as Map)['id']), ['i1', 'tmp_0']);

    final steps = ((body['step_sections']! as List).single as Map)['steps'] as List;
    final kept = steps[0] as Map;
    expect(kept['id'], 'st1');
    expect(kept['ingredient_ids'], ['i1']); // i2 was removed
    expect((kept['timers'] as List).single, {'id': 't1', 'label': null, 'duration_seconds': 600});
    // The step's own time, set on the website, survives a save from the app.
    expect((kept['minutes'], kept['time_kind']), (10, 'cook'));
    final added = steps[1] as Map;
    expect(added.containsKey('id'), isFalse);
    expect(added.containsKey('minutes'), isFalse);
    expect(added['timers'], [
      {'label': null, 'duration_seconds': 360},
    ]);
  });

  test('a brand-new draft builds a valid create body', () {
    final body = buildRecipeIn(
      form: const DraftForm(language: 'en'),
      base: null,
      parsed: const [],
      detected: const {},
      tmpId: () => 'tmp_x',
    );
    expect(body['title'], '—');
    expect(body['language'], 'en');
    expect(body['visibility'], 'public');
    expect(body['ingredient_sections'], isEmpty);
    expect(body['step_sections'], isEmpty);
  });

  test('the recipe photo picked in the editor wins over the one the server had', () {
    Map<String, Object?> body(DraftForm form) => buildRecipeIn(
      form: form,
      base: base,
      parsed: const [],
      detected: const {},
      tmpId: () => 'tmp',
    );
    // A draft saved before the editor had a photo keeps the server's.
    expect(body(const DraftForm())['cover_media_id'], 'm1');
    expect(body(const DraftForm(coverMediaId: 'm2'))['cover_media_id'], 'm2');
    final removed = body(const DraftForm(coverMediaId: ''));
    expect(removed.containsKey('cover_media_id'), isTrue);
    expect(removed['cover_media_id'], isNull);
  });

  group('step photos and videos', () {
    const withMedia = DraftBase(
      version: 1,
      stepSections: [
        BaseSection(
          id: 'ss1',
          items: [
            BaseStep(id: 'st1', text: 'לשים בתבנית.', mediaId: 'v1'),
            BaseStep(id: 'st2', text: 'לאפות.', mediaId: 'p1'),
            BaseStep(id: 'st3', text: 'לצנן.'),
          ],
        ),
      ],
    );
    const video = DraftStepMedia(id: 'v2', isVideo: true, durationMs: 24000);

    List<Object?> mediaIds(DraftForm form) {
      final body = buildRecipeIn(
        form: form,
        base: withMedia,
        parsed: const [],
        detected: const {},
        tmpId: () => 'tmp',
      );
      final sections = body['step_sections']! as List;
      return [
        for (final s in sections)
          for (final st in (s as Map)['steps'] as List) (st as Map)['media_id'],
      ];
    }

    test('steps the editor did not touch keep what the server had', () {
      expect(mediaIds(DraftForm(steps: stepsText(withMedia))), ['v1', 'p1', null]);
    });

    test('a picked, replaced or removed photo or video goes into the save', () {
      final form = DraftForm(
        steps: '${stepsText(withMedia)}\nלהגיש.',
        stepMedia: const {
          'לשים בתבנית.': null,
          'לאפות.': DraftStepMedia(id: 'p2'),
          'לצנן.': video,
          'להגיש.': DraftStepMedia(id: 'p3'),
        },
      );
      expect(mediaIds(form), [null, 'p2', 'v2', 'p3']);
    });

    test('a step keeps its photo when its wording changes', () {
      const before = '1. לשים בתבנית.\n2. לאפות.';
      const media = {'לאפות.': DraftStepMedia(id: 'p1')};
      expect(moveStepMedia(before, '1. לשים בתבנית.\n2. לאפות 40 דקות.', media).keys, [
        'לאפות 40 דקות.',
      ]);
      // Adding or removing a step leaves the media where it is, keyed by text.
      expect(moveStepMedia(before, 'לאפות.', media), media);
      // Reordering keeps each photo on its own step.
      expect(moveStepMedia(before, 'לאפות.\nלשים בתבנית.', media), media);
    });

    test('the editor lists every step with its number', () {
      expect(stepEntries('1. לשים\n\nלהגשה:\n2. לאכול'), [
        (number: 1, key: 'לשים'),
        (number: 2, key: 'לאכול'),
      ]);
    });

    test('the server document gives the editor each step’s photo or video', () {
      final photo = api.MediaRef(
        (b) => b
          ..mediaId = 'p1'
          ..kind = api.MediaKind.image
          ..url = 'https://media.test/p1'
          ..urls = MapBuilder({'thumb': 'https://media.test/p1-thumb'}),
      );
      expect(draftStepMedia(photo)?.posterUrl, 'https://media.test/p1-thumb');
      expect(draftStepMedia(photo)?.isVideo, isFalse);
      final clip = api.MediaRef(
        (b) => b
          ..mediaId = 'v1'
          ..kind = api.MediaKind.video
          ..url = 'https://media.test/v1-poster'
          ..videoUrl = 'https://media.test/v1.mp4'
          ..durationMs = 24000,
      );
      final out = draftStepMedia(clip)!;
      expect(
        (out.id, out.isVideo, out.posterUrl, out.durationMs),
        ('v1', true, 'https://media.test/v1-poster', 24000),
      );
      // Still being prepared: the editor leaves it to the server.
      expect(draftStepMedia(clip.rebuild((b) => b.videoUrl = null)), isNull);
    });

    test('a picked video gets its type from the picker or its extension', () {
      expect(videoContentType('video/mp4', 'x'), 'video/mp4');
      expect(videoContentType(null, 'clip.MOV'), 'video/quicktime');
      expect(videoContentType('application/octet-stream', 'a.webm'), 'video/webm');
      expect(videoContentType(null, 'a.3gp'), isNull);
    });
  });

  test('the author\'s catalog choice stays with an unchanged line and goes when it changes', () {
    var n = 0;
    const picked = DraftBase(
      version: 1,
      ingredientSections: [
        BaseSection(
          id: 'is1',
          items: [
            BaseIngredient('i1', '2 כוסות קמח', authorIngredientId: 'cat-flour'),
            BaseIngredient('i2', 'מלח', unlinked: true),
            BaseIngredient('i3', '3 ביצים', authorIngredientId: 'cat-egg'),
          ],
        ),
      ],
      stepSections: [],
    );
    expect(DraftBase.fromJson(picked.toJson()).toJson(), picked.toJson());
    final body = buildRecipeIn(
      form: const DraftForm(ingredients: '2 כוסות קמח\nמלח\n4 ביצים'),
      base: picked,
      parsed: parsedFrom(['2 כוסות קמח', 'מלח', '4 ביצים']),
      detected: const {},
      tmpId: () => 'tmp_${n++}',
    );
    final items = ((body['ingredient_sections']! as List).single as Map)['items']! as List;
    expect(
      [for (final i in items) ((i as Map)['ingredient_id'], i['unlinked'])],
      [('cat-flour', false), (null, true), (null, false)],
    );
  });

  test('a pick made in the editor wins over the earlier one, and null means none', () {
    var n = 0;
    const picked = DraftBase(
      version: 1,
      ingredientSections: [
        BaseSection(
          id: 'is1',
          items: [
            BaseIngredient('i1', '2 כוסות קמח', authorIngredientId: 'cat-flour'),
            BaseIngredient(
              'i2',
              'מלח',
              name: 'מלח',
              ingredient: DraftIngredientLink(id: 'cat-salt', name: 'מלח', imageUrl: 'u'),
            ),
            BaseIngredient('i3', 'סוכר', unlinked: true),
          ],
        ),
      ],
      stepSections: [],
    );
    expect(DraftBase.fromJson(picked.toJson()).toJson(), picked.toJson());
    const form = DraftForm(
      ingredients: '2 כוסות קמח\nמלח\nסוכר',
      ingredientLinks: {
        '2 כוסות קמח': DraftIngredientLink(id: 'cat-bread-flour', name: 'קמח לחם'),
        'מלח': null,
        'סוכר': DraftIngredientLink(id: 'cat-sugar', name: 'סוכר'),
      },
    );
    expect(DraftForm.fromJson(form.toJson()), form);
    final body = buildRecipeIn(
      form: form,
      base: picked,
      parsed: parsedFrom(['2 כוסות קמח', 'מלח', 'סוכר']),
      detected: const {},
      tmpId: () => 'tmp_${n++}',
    );
    final items = ((body['ingredient_sections']! as List).single as Map)['items']! as List;
    expect(
      [for (final i in items) ((i as Map)['ingredient_id'], i['unlinked'])],
      [('cat-bread-flour', false), (null, true), ('cat-sugar', false)],
    );
  });

  test('ingredient line keys skip blank lines and section titles', () {
    expect(ingredientLineKeys('לבצק:\n  2 כוסות קמח \n\n# לרוטב\n3 ביצים:\nמלח'), [
      '2 כוסות קמח',
      '3 ביצים:',
      'מלח',
    ]);
  });

  test('draft JSON round-trips', () {
    final again = DraftBase.fromJson(base.toJson());
    expect(again.toJson(), base.toJson());
    const form = DraftForm(title: 'x', steps: 'a\nb');
    expect(DraftForm.fromJson(form.toJson()), form);
    const withPhoto = DraftForm(title: 'x', coverMediaId: 'm2', coverUrl: 'https://media.test/m2');
    final photoAgain = DraftForm.fromJson(withPhoto.toJson());
    expect(photoAgain.coverMediaId, 'm2');
    expect(photoAgain.coverUrl, 'https://media.test/m2');
    expect(DraftForm.fromJson(form.toJson()).coverMediaId, isNull);
    const withMedia = DraftForm(
      steps: 'a\nb',
      stepMedia: {
        'a': DraftStepMedia(
          id: 'v1',
          isVideo: true,
          posterUrl: 'https://media.test/v1',
          durationMs: 5,
        ),
        'b': null,
      },
    );
    final mediaAgain = DraftForm.fromJson(withMedia.toJson());
    expect(mediaAgain, withMedia);
    expect(mediaAgain.stepMedia['a']?.isVideo, isTrue);
    expect(mediaAgain.stepMedia.containsKey('b'), isTrue);
  });
}
