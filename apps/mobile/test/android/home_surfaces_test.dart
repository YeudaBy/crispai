import 'package:crispai/app/router.dart';
import 'package:crispai/features/book/book_widget_sync.dart';
import 'package:crispai/features/cooking/cooking_screen.dart';
import 'package:crispai/features/cooking/timers.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('inAppLocation', () {
    test('keeps the path and query of a shortcut link', () {
      expect(inAppLocation(Uri.parse('crispai://open/search')), '/search');
      expect(inAppLocation(Uri.parse('crispai://open/saved?view=book')), '/saved?view=book');
      expect(inAppLocation(Uri.parse('crispai://open/r/b_12/cook')), '/r/b_12/cook');
      expect(inAppLocation(Uri.parse('crispai://open')), '/');
    });

    test('leaves a plain location alone', () {
      expect(inAppLocation(Uri.parse('/r/abc')), isNull);
    });
  });

  group('localPhotoPath', () {
    test('only file addresses', () {
      expect(
        localPhotoPath('file:///data/user/0/app/files/book-photos/b_1.img'),
        '/data/user/0/app/files/book-photos/b_1.img',
      );
      expect(localPhotoPath('https://example.com/a.jpg'), isNull);
      expect(localPhotoPath(null), isNull);
    });
  });

  group('cookingNow', () {
    final recipe = RecipeDetail(
      id: 'b_1',
      title: 'שקשוקה',
      language: 'he',
      author: const Author(id: '', handle: '', displayName: ''),
      servings: 2,
      servingsUnit: '',
      ingredients: const [],
      steps: const [
        RecipeStep(id: 's1', number: 1, text: 'מחממים שמן'),
        RecipeStep(id: 's2', number: 2, text: 'מוסיפים ביצים'),
      ],
    );
    final now = DateTime(2026, 12, 13, 20);

    test('describes the step and the timers still going', () {
      final timers = [
        CookingTimer.start('s2:t1', 'ביצים', const Duration(minutes: 8), now),
        const CookingTimer(
          id: 's1:t1',
          label: 'בצל',
          duration: Duration(minutes: 5),
          pausedRemaining: Duration(minutes: 2),
        ),
        CookingTimer.start(
          's1:t2',
          'גמור',
          const Duration(minutes: 1),
          now,
        ).pause(now.add(const Duration(minutes: 2))),
      ];
      final state = cookingNow(recipe, 1, timers, now)!;
      expect(state.stepNumber, 2);
      expect(state.stepCount, 2);
      expect(state.stepText, 'מוסיפים ביצים');
      expect(state.rtl, isTrue);
      expect(state.timers.map((t) => t.label), ['ביצים', 'בצל']);
      expect(state.timers.first.endsAt, now.add(const Duration(minutes: 8)));
      expect(state.timers.last.endsAt, isNull);
      expect(state.timers.last.remaining, const Duration(minutes: 2));
    });

    test('is null once every step is done', () {
      expect(cookingNow(recipe, 2, const [], now), isNull);
    });
  });
}
