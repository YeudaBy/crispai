/// Website links that open in the app (Android App Links, docs/deep-links.md).
///
/// The website and the app mostly share paths (/r/…, /search, /saved, /settings), but a few
/// differ: a profile is /@handle on the website and /u/handle here, a recipe link may carry its
/// slug (/r/{id}-{slug}), and the website's browse pages are search filters here. This turns a
/// website path into the app's location.
///
/// Android only hands the app the paths its manifest claims, and DeepLinks.kt checks them again,
/// so every path listed there has a case here. Keep the three in step.
library;

final _uuid = RegExp(
  r'^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})',
);

/// The app location for a website link such as `https://app.crispai.yeudaby.com/@dana`, or null
/// when the app has no screen for it (the link should then open in the browser).
String? webLinkLocation(Uri uri) {
  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  if (segments.isEmpty) return '/';
  final first = segments.first;
  final query = uri.queryParameters;

  // A profile: /@dana → /u/dana.
  if (first.startsWith('@') && first.length > 1 && segments.length == 1) {
    return Uri(path: '/u/${first.substring(1)}').toString();
  }

  switch (segments) {
    // A recipe: /r/{id} or /r/{id}-{slug}, and its cooking mode /r/{id}/cook.
    case ['r', final param, ...final rest]:
      final id = _uuid.firstMatch(param)?.group(1);
      if (id == null || (param.length > 36 && param[36] != '-')) return null;
      final recipe = '/r/${id.toLowerCase()}';
      if (rest case ['cook']) {
        return Uri(path: '$recipe/cook', queryParameters: _only(query, ['servings'])).toString();
      }
      // Other recipe pages (the website's editor) open the recipe itself.
      return recipe;
    case ['search']:
      final kept = <String, Object>{
        ...?_only(query, ['q', 'category', 'cuisine', 'difficulty', 'max_minutes']),
        if (uri.queryParametersAll['diet']?.where((d) => d.isNotEmpty).toList() case final diets?
            when diets.isNotEmpty)
          'diet': diets,
      };
      return Uri(path: '/search', queryParameters: kept.isEmpty ? null : kept).toString();
    // The website's browse pages: all recipes, one category, one dietary flag, one cuisine.
    case ['recipes']:
      return '/search';
    case ['recipes', final slug]:
      return Uri(path: '/search', queryParameters: {'category': _code(slug)}).toString();
    case ['diets', final slug]:
      return Uri(path: '/search', queryParameters: {'diet': _code(slug)}).toString();
    case ['cuisines', final slug]:
      return Uri(path: '/search', queryParameters: {'cuisine': slug}).toString();
    case ['collections', final param]:
      final id = _uuid.firstMatch(param)?.group(1);
      return id == null || param.length != 36 ? null : '/collections/${id.toLowerCase()}';
    case ['saved']:
      return Uri(path: '/saved', queryParameters: _only(query, ['view'])).toString();
    // "What's cooking" is /feed on the website and the activity screen here.
    case ['feed']:
      return '/activity';
    case ['new']:
      return '/new';
    case ['notifications']:
      return '/notifications';
    case ['shopping']:
      return '/shopping';
    case ['settings']:
      return '/settings';
    case ['settings', 'profile']:
      return '/settings/profile';
  }
  return null;
}

/// Website slugs use hyphens where taxonomy codes use underscores (gluten-free → gluten_free).
String _code(String slug) => slug.replaceAll('-', '_');

Map<String, String>? _only(Map<String, String> query, List<String> keys) {
  final kept = {
    for (final key in keys)
      if (query[key] case final value? when value.isNotEmpty) key: value,
  };
  return kept.isEmpty ? null : kept;
}
