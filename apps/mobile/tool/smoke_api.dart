// Smoke-checks that the generated client can read real API responses.
// ignore_for_file: avoid_print -- a command-line tool: printing is its output.
// Usage: dart run tool/smoke_api.dart [https://api-origin]
import 'package:crispai_api/crispai_api.dart';
import 'package:dio/dio.dart';

Future<void> main(List<String> args) async {
  final base = args.isNotEmpty ? args.first : 'https://crispai.yeudaby.com:8443';
  final api = CrispaiApi(dio: Dio(BaseOptions(baseUrl: base)));
  final trending = (await api.getFeedApi().feedTrending()).data!;
  print('trending: ${trending.items.length} recipes');
  final raw = await api.dio.get<Object>('/v1/recipes', queryParameters: {'q': 'עוף'});
  final search = api.serializers.deserializeWith(PageRecipeSummary.serializer, raw.data)!;
  print('search: ${search.items.map((r) => r.title).join(', ')}');
  for (final summary in trending.items.take(5)) {
    final response = await api.dio.get<Object>(
      '/v1/recipes/${summary.id}',
      queryParameters: {'servings': '6'},
    );
    final doc = api.serializers.deserializeWith(RecipeDocument.serializer, response.data)!;
    final lines = doc.ingredientSections.expand((s) => s.items).length;
    final steps = doc.stepSections.expand((s) => s.steps).length;
    print('${doc.title}: $lines ingredients, $steps steps, scaled to ${doc.scaling?.servings}');
  }
  final comments = (await api.getSocialApi().commentsList(recipeId: trending.items.first.id)).data!;
  print('comments: ${comments.items.length}');
}
