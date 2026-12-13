import 'package:crispai/features/book/shared_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a recipe with headings is split into its parts', () {
    final form = sharedRecipeForm(
      text: '''
עוגת שוקולד של אמא
בחושה, בלי מיקסר

*מצרכים:*
- 2 ביצים
• 1.5 כוסות קמח
לציפוי:
100 גרם שוקולד

אופן ההכנה:
1. מחממים תנור ל־180 מעלות.
2. מערבבים את כל המצרכים
עד שמתקבלת בלילה חלקה.
3. אופים 35 דקות.

טיפים
- אפשר להחליף בקמח מלא
''',
    );
    expect(form.title, 'עוגת שוקולד של אמא');
    expect(form.language, 'he');
    expect(form.description, 'בחושה, בלי מיקסר');
    expect(form.ingredients, '2 ביצים\n1.5 כוסות קמח\nלציפוי:\n100 גרם שוקולד');
    expect(
      form.steps,
      'מחממים תנור ל־180 מעלות.\n'
      'מערבבים את כל המצרכים עד שמתקבלת בלילה חלקה.\n'
      'אופים 35 דקות.',
    );
    expect(form.tips, 'אפשר להחליף בקמח מלא');
  });

  test('English headings and the share subject as the title', () {
    final form = sharedRecipeForm(
      subject: 'Pancakes',
      text: 'Ingredients (for 4)\n1 cup flour\n2 eggs\n\nMethod\nMix.\nFry.',
    );
    expect(form.title, 'Pancakes');
    expect(form.language, 'en');
    expect(form.ingredients, '1 cup flour\n2 eggs');
    expect(form.steps, 'Mix.\nFry.');
    expect(form.description, isEmpty);
  });

  test('text with no headings stays whole in the description', () {
    final form = sharedRecipeForm(text: 'שקשוקה\nמטגנים בצל, מוסיפים עגבניות וביצים');
    expect(form.title, 'שקשוקה');
    expect(form.description, 'מטגנים בצל, מוסיפים עגבניות וביצים');
    expect(form.ingredients, isEmpty);
    expect(form.steps, isEmpty);
  });

  test('a shared web page keeps its title and link', () {
    final form = sharedRecipeForm(
      subject: 'פסטה ברוטב עגבניות | אתר מתכונים',
      text: 'https://example.com/pasta',
    );
    expect(form.title, 'פסטה ברוטב עגבניות | אתר מתכונים');
    expect(form.description, 'https://example.com/pasta');
    expect(form.language, 'he');
  });

  test('a bare link is not taken for a title', () {
    final form = sharedRecipeForm(text: 'https://example.com/pasta');
    expect(form.title, isEmpty);
    expect(form.description, 'https://example.com/pasta');
  });

  test('a long first line is not taken for a title', () {
    final line = 'א' * 120;
    final form = sharedRecipeForm(text: line);
    expect(form.title, isEmpty);
    expect(form.description, line);
  });

  test('an ingredient that starts like a heading word is still an ingredient', () {
    final form = sharedRecipeForm(text: 'מצרכים\nהכנה של בצק עלים קנוי\nאופן הכנה\nאופים');
    expect(form.ingredients, 'הכנה של בצק עלים קנוי');
    expect(form.steps, 'אופים');
  });

  test('very long shared text is cut', () {
    final form = sharedRecipeForm(text: 'מצרכים\n${'ק' * (sharedTextLimit * 2)}');
    expect(form.ingredients.length, lessThan(sharedTextLimit));
  });

  test('nothing shared gives an empty form', () {
    final form = sharedRecipeForm();
    expect(form.title, isEmpty);
    expect(form.description, isEmpty);
  });
}
