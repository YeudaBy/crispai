import 'package:crispai/app/app_links.dart';
import 'package:crispai/app/router.dart';
import 'package:flutter_test/flutter_test.dart';

const _id = '0b9f3c2e-5d1a-4c8e-9f00-1234567890ab';

String? _open(String link) => inAppLocation(Uri.parse(link));

void main() {
  group('website links (App Links)', () {
    test('a recipe opens its screen, with or without the slug', () {
      expect(_open('https://app.crispai.yeudaby.com/r/$_id'), '/r/$_id');
      expect(_open('https://app.crispai.yeudaby.com/r/$_id-shakshuka'), '/r/$_id');
      expect(
        _open('https://app.crispai.yeudaby.com/r/$_id-%D7%A9%D7%A7%D7%A9%D7%95%D7%A7%D7%94'),
        '/r/$_id',
      );
      expect(_open('https://crispai.yeudaby.com/r/${_id.toUpperCase()}'), '/r/$_id');
    });

    test('cooking mode keeps the servings', () {
      expect(_open('https://app.crispai.yeudaby.com/r/$_id-soup/cook'), '/r/$_id/cook');
      expect(
        _open('https://app.crispai.yeudaby.com/r/$_id/cook?servings=6&x=1'),
        '/r/$_id/cook?servings=6',
      );
    });

    test("the website's editor opens the recipe", () {
      expect(_open('https://app.crispai.yeudaby.com/r/$_id-soup/edit'), '/r/$_id');
    });

    test('a profile is /@handle on the website and /u/handle in the app', () {
      expect(_open('https://app.crispai.yeudaby.com/@dana'), '/u/dana');
      expect(_open('https://staging.crispai.yeudaby.com/@dana?tab=collections'), '/u/dana');
    });

    test('search keeps its words and filters', () {
      expect(_open('https://app.crispai.yeudaby.com/search'), '/search');
      expect(
        _open('https://app.crispai.yeudaby.com/search?q=soup&diet=vegan&diet=gluten_free&sort=new'),
        '/search?q=soup&diet=vegan&diet=gluten_free',
      );
    });

    test('browse pages become search filters', () {
      expect(_open('https://app.crispai.yeudaby.com/recipes'), '/search');
      expect(
        _open('https://app.crispai.yeudaby.com/recipes/main-dishes'),
        '/search?category=main_dishes',
      );
      expect(
        _open('https://app.crispai.yeudaby.com/diets/gluten-free'),
        '/search?diet=gluten_free',
      );
      expect(_open('https://app.crispai.yeudaby.com/cuisines/italian'), '/search?cuisine=italian');
    });

    test('pages with the same path in both', () {
      expect(_open('https://app.crispai.yeudaby.com/'), '/');
      expect(_open('https://app.crispai.yeudaby.com'), '/');
      expect(_open('https://app.crispai.yeudaby.com/saved'), '/saved');
      expect(_open('https://app.crispai.yeudaby.com/saved?view=book'), '/saved?view=book');
      expect(_open('https://app.crispai.yeudaby.com/new'), '/new');
      expect(_open('https://app.crispai.yeudaby.com/settings'), '/settings');
      expect(_open('https://app.crispai.yeudaby.com/settings/profile'), '/settings/profile');
      expect(_open('https://app.crispai.yeudaby.com/feed'), '/activity');
    });

    test('a page the app has no screen for opens home', () {
      expect(webLinkLocation(Uri.parse('https://app.crispai.yeudaby.com/terms')), isNull);
      expect(webLinkLocation(Uri.parse('https://app.crispai.yeudaby.com/r/not-an-id')), isNull);
      expect(webLinkLocation(Uri.parse('https://app.crispai.yeudaby.com/@')), isNull);
      expect(_open('https://app.crispai.yeudaby.com/collections/7'), '/');
    });

    test('shortcut links are unchanged', () {
      expect(_open('crispai://open/saved?view=book'), '/saved?view=book');
      expect(_open('/u/dana'), isNull);
    });
  });
}
