import '../../l10n/generated/app_localizations.dart';

/// Search filters, mirroring the web's /search page.
enum Difficulty { easy, medium, hard }

String difficultyLabel(AppLocalizations t, Difficulty d) => switch (d) {
  Difficulty.easy => t.difficultyEasy,
  Difficulty.medium => t.difficultyMedium,
  Difficulty.hard => t.difficultyHard,
};

/// The result orders, with the names the API takes (`/v1/recipes?sort=`).
enum SortOrder {
  popular('popular'),
  rating('rating'),
  quick('quick'),
  newest('new'),
  trending('trending');

  const SortOrder(this.api);
  final String api;

  static SortOrder parse(String? value) =>
      values.where((s) => s.api == value).firstOrNull ?? SortOrder.popular;
}

String sortLabel(AppLocalizations t, SortOrder s) => switch (s) {
  SortOrder.popular => t.sortPopular,
  SortOrder.rating => t.sortRating,
  SortOrder.quick => t.sortQuick,
  SortOrder.newest => t.sortNewest,
  SortOrder.trending => t.sortTrending,
};

class SearchFilters {
  const SearchFilters({
    this.category,
    this.cuisine,
    this.diets = const {},
    this.difficulty,
    this.maxMinutes,
    this.sort = SortOrder.popular,
  });

  final String? category;

  /// A cuisine slug. Only links set it (a recipe's cuisine, the website's cuisine pages); the
  /// filter sheet has no cuisine control, so it shows as a removable chip.
  final String? cuisine;
  final Set<String> diets;
  final Difficulty? difficulty;
  final int? maxMinutes;
  final SortOrder sort;

  static const times = [15, 30, 45, 60, 120];

  /// The filters that are on. The order isn't one: it has its own pill above the results.
  int get activeCount =>
      (category != null ? 1 : 0) +
      (cuisine != null ? 1 : 0) +
      diets.length +
      (difficulty != null ? 1 : 0) +
      (maxMinutes != null ? 1 : 0);

  Map<String, Object> toQuery(String text) => {
    if (text.trim().isNotEmpty) 'q': text.trim(),
    'category': ?category,
    'cuisine': ?cuisine,
    if (diets.isNotEmpty) 'diet': diets.toList(),
    'difficulty': ?difficulty?.name,
    'max_minutes': ?maxMinutes,
    'sort': sort.api,
  };

  /// Filters from a link's query (`/search?category=soup&diet=vegan&max_minutes=30`), the same
  /// names the API and the website use. Null when the link sets no filter.
  static SearchFilters? fromQuery(Map<String, List<String>> query) {
    String? one(String key) {
      final values = query[key];
      return values == null || values.isEmpty || values.first.isEmpty ? null : values.first;
    }

    final filters = SearchFilters(
      category: one('category'),
      cuisine: one('cuisine'),
      diets: {...?query['diet']?.where((d) => d.isNotEmpty)},
      difficulty: Difficulty.values.where((d) => d.name == one('difficulty')).firstOrNull,
      maxMinutes: int.tryParse(one('max_minutes') ?? ''),
      sort: SortOrder.parse(one('sort')),
    );
    return filters == const SearchFilters() ? null : filters;
  }

  /// The search page's address with these filters, for links from other screens.
  String get link => Uri(
    path: '/search',
    queryParameters: {
      'category': ?category,
      'cuisine': ?cuisine,
      if (diets.isNotEmpty) 'diet': diets.toList(),
      'difficulty': ?difficulty?.name,
      if (maxMinutes != null) 'max_minutes': '$maxMinutes',
      if (sort != SortOrder.popular) 'sort': sort.api,
    },
  ).toString();

  SearchFilters copyWith({
    String? Function()? category,
    String? Function()? cuisine,
    Set<String>? diets,
    Difficulty? Function()? difficulty,
    int? Function()? maxMinutes,
    SortOrder? sort,
  }) => SearchFilters(
    category: category != null ? category() : this.category,
    cuisine: cuisine != null ? cuisine() : this.cuisine,
    diets: diets ?? this.diets,
    difficulty: difficulty != null ? difficulty() : this.difficulty,
    maxMinutes: maxMinutes != null ? maxMinutes() : this.maxMinutes,
    sort: sort ?? this.sort,
  );

  @override
  bool operator ==(Object other) =>
      other is SearchFilters &&
      other.category == category &&
      other.cuisine == cuisine &&
      other.diets.length == diets.length &&
      other.diets.containsAll(diets) &&
      other.difficulty == difficulty &&
      other.maxMinutes == maxMinutes &&
      other.sort == sort;

  @override
  int get hashCode =>
      Object.hash(category, cuisine, Object.hashAllUnordered(diets), difficulty, maxMinutes, sort);
}

/// "עגבניות, פסטה ואורז" -> ["עגבניות", "פסטה", "אורז"] (up to 12).
List<String> splitIngredients(String text) => text
    .split(RegExp(r'[,،\n]|\sו(?=\S)'))
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .take(12)
    .toList();
