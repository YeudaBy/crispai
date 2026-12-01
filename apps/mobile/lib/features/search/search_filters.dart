/// Search filters, mirroring the web's /search page.
enum Difficulty { easy, medium, hard }

enum SortOrder { popular, newest, trending }

class SearchFilters {
  const SearchFilters({
    this.category,
    this.diets = const {},
    this.difficulty,
    this.maxMinutes,
    this.sort = SortOrder.popular,
  });

  final String? category;
  final Set<String> diets;
  final Difficulty? difficulty;
  final int? maxMinutes;
  final SortOrder sort;

  static const times = [15, 30, 45, 60, 120];

  int get activeCount =>
      (category != null ? 1 : 0) +
      diets.length +
      (difficulty != null ? 1 : 0) +
      (maxMinutes != null ? 1 : 0) +
      (sort != SortOrder.popular ? 1 : 0);

  Map<String, Object> toQuery(String text) => {
    if (text.trim().isNotEmpty) 'q': text.trim(),
    'category': ?category,
    if (diets.isNotEmpty) 'diet': diets.toList(),
    'difficulty': ?difficulty?.name,
    'max_minutes': ?maxMinutes,
    'sort': switch (sort) {
      SortOrder.popular => 'popular',
      SortOrder.newest => 'new',
      SortOrder.trending => 'trending',
    },
  };

  SearchFilters copyWith({
    String? Function()? category,
    Set<String>? diets,
    Difficulty? Function()? difficulty,
    int? Function()? maxMinutes,
    SortOrder? sort,
  }) => SearchFilters(
    category: category != null ? category() : this.category,
    diets: diets ?? this.diets,
    difficulty: difficulty != null ? difficulty() : this.difficulty,
    maxMinutes: maxMinutes != null ? maxMinutes() : this.maxMinutes,
    sort: sort ?? this.sort,
  );

  @override
  bool operator ==(Object other) =>
      other is SearchFilters &&
      other.category == category &&
      other.diets.length == diets.length &&
      other.diets.containsAll(diets) &&
      other.difficulty == difficulty &&
      other.maxMinutes == maxMinutes &&
      other.sort == sort;

  @override
  int get hashCode =>
      Object.hash(category, Object.hashAllUnordered(diets), difficulty, maxMinutes, sort);
}

/// "עגבניות, פסטה ואורז" -> ["עגבניות", "פסטה", "אורז"] (up to 12).
List<String> splitIngredients(String text) => text
    .split(RegExp(r'[,،\n]|\sו(?=\S)'))
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .take(12)
    .toList();
