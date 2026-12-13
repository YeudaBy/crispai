import 'package:crispai/features/book/book_recipe.dart';
import 'package:crispai/features/book/quantity_scale.dart';
import 'package:crispai/features/book/timer_detect.dart';
import 'package:crispai/features/editor/draft.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:flutter_test/flutter_test.dart';

const _me = Author(id: '', handle: '', displayName: '');

void main() {
  group('detectTimers', () {
    test('finds minutes and hours in Hebrew and English', () {
      expect(detectTimers('מבשלים 10 דקות').map((t) => t.seconds), [600]);
      expect(detectTimers('bake for 1 hour').map((t) => t.seconds), [3600]);
      expect(detectTimers('אופים כשעה').map((t) => t.seconds), [3600]);
    });

    test('joins compound durations and starts a range at its lower bound', () {
      expect(detectTimers('bake 1 hour 30 minutes').map((t) => t.seconds), [5400]);
      expect(detectTimers('מבשלים 10-15 דקות').map((t) => t.seconds), [600]);
    });

    test('ignores text with no duration', () {
      expect(detectTimers('מוסיפים 2 ביצים'), isEmpty);
    });
  });

  group('scaleIngredientLine', () {
    test('scales whole numbers, fractions and ranges', () {
      expect(scaleIngredientLine('2 כוסות קמח', 2), '4 כוסות קמח');
      expect(scaleIngredientLine('1/2 cup sugar', 2), '1 cup sugar');
      expect(scaleIngredientLine('2-3 שיני שום', 2), '4-6 שיני שום');
      expect(scaleIngredientLine('1 1/2 cups milk', 2), '3 cups milk');
    });

    test('scales words and leaves lines without a quantity alone', () {
      expect(scaleIngredientLine('חצי כוס שמן', 2), '1 כוס שמן');
      expect(scaleIngredientLine('מלח לפי הטעם', 3), 'מלח לפי הטעם');
    });

    test('keeps halves as ½ and writes other amounts as decimals', () {
      expect(formatQuantity(1.5), '1½');
      expect(formatQuantity(0.5), '½');
      expect(formatQuantity(0.25), '0.25');
      expect(formatQuantity(1 / 3), '0.3');
      expect(formatQuantity(2 / 3), '0.7');
      expect(formatQuantity(0.125), '0.13');
      expect(formatQuantity(3), '3');
    });
  });

  group('book recipes', () {
    const form = DraftForm(
      title: 'עוגת שמרים',
      servings: '8',
      prepMinutes: '20',
      cookMinutes: '40',
      restMinutes: '60',
      ingredients: 'בצק:\n500 גרם קמח\n2 ביצים\nאגוזים (אופציונלי)',
      steps: 'לשים את הבצק\nאופים 40 דקות',
    );

    test('a form becomes a recipe with sections, times and timers', () {
      final json = bookDetailFromForm(id: 'b_1', form: form, author: _me);
      final recipe = RecipeDetail.fromJson(json);
      expect(recipe.title, 'עוגת שמרים');
      expect(recipe.servings, 8);
      expect(recipe.totalMinutes, 120);
      expect(recipe.ingredients.single.title, 'בצק');
      expect(recipe.ingredients.single.items.map((i) => i.display), [
        '500 גרם קמח',
        '2 ביצים',
        'אגוזים (אופציונלי)',
      ]);
      expect(recipe.steps.map((s) => s.text), ['לשים את הבצק', 'אופים 40 דקות']);
      expect(recipe.steps.last.timers.single.seconds, 2400);
      expect(recipe.canEdit, isTrue);
    });

    test('the form comes back from the recipe', () {
      final recipe = RecipeDetail.fromJson(bookDetailFromForm(id: 'b_1', form: form, author: _me));
      final back = bookFormFromDetail(recipe);
      expect(back.title, form.title);
      expect(back.restMinutes, '60');
      expect(back.steps, contains('אופים 40 דקות'));
    });

    test('an edit keeps the ids of lines that did not change', () {
      final first = bookDetailFromForm(id: 'b_1', form: form, author: _me);
      final edited = bookDetailFromForm(
        id: 'b_1',
        form: form.copyWith(ingredients: 'בצק:\n2 ביצים\n600 גרם קמח'),
        author: _me,
        previous: first,
      );
      String idOf(Map<String, Object?> json, String text) =>
          RecipeDetail.fromJson(json).ingredients
              .expand((g) => g.items)
              .firstWhere((i) => i.display == text)
              .id;
      expect(idOf(edited, '2 ביצים'), idOf(first, '2 ביצים'));
    });

    test('scaling works on the device', () {
      final recipe = RecipeDetail.fromJson(bookDetailFromForm(id: 'b_1', form: form, author: _me));
      final scaled = scaleBookRecipe(recipe, 16);
      expect(scaled.servings, 16);
      expect(scaled.ingredients.single.items.first.display, '1000 גרם קמח');
    });

    test('book ids are recognised', () {
      expect(isBookRecipeId(newBookId()), isTrue);
      expect(isBookRecipeId('r1'), isFalse);
    });
  });
}
