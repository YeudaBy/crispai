import 'dart:io';

import 'package:crispai/core/image_files.dart';
import 'package:crispai/core/local_db.dart';
import 'package:crispai/features/library/offline_library.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

const owner = 'u1';

/// A repository whose network can be switched off.
class SwitchableRepository extends FakeRecipeRepository {
  bool offline = false;
  final savedIds = <String>{'r1'};
  final recipes = {
    'r1': sampleRecipe,
    'r2': RecipeDetail(
      id: 'r2',
      title: 'Pancakes',
      language: 'en',
      author: sampleRecipe.author,
      servings: 2,
      servingsUnit: 'servings',
      coverUrl: 'https://cdn.example/r2.webp?sig=abc',
      ingredients: const [],
      steps: const [],
    ),
  };

  Never _down() => throw DioException(
    requestOptions: RequestOptions(path: '/'),
    type: DioExceptionType.connectionError,
  );

  @override
  Future<RecipeDetail> recipe(String id, {double? servings}) async =>
      offline ? _down() : recipes[id]!;

  @override
  Future<Paged<RecipeCardData>> saved({String? cursor}) async =>
      offline ? _down() : Paged([for (final id in savedIds) recipes[id]!.toCard()], null);

  @override
  Future<({bool saved, int saves})> setSaved(String id, bool saved) async {
    if (offline) _down();
    saved ? savedIds.add(id) : savedIds.remove(id);
    return (saved: saved, saves: saved ? 1 : 0);
  }
}

void main() {
  late LocalDatabase db;
  late FakeImageFiles images;
  late OfflineLibrary library;
  late SwitchableRepository remote;
  late OfflineFirstRecipeRepository repo;

  setUp(() {
    db = LocalDatabase(NativeDatabase.memory());
    images = FakeImageFiles();
    library = OfflineLibrary(db, images);
    remote = SwitchableRepository();
    repo = OfflineFirstRecipeRepository(remote, library, () => owner);
  });

  tearDown(() => db.close());

  test('recipe JSON round-trips', () {
    final again = RecipeDetail.fromJson(sampleRecipe.toJson());
    expect(again.toJson(), sampleRecipe.toJson());
    expect(again.steps.first.timers.single.seconds, 600);
  });

  test('refresh keeps saved recipes and their covers, and drops unsaved ones', () async {
    remote.savedIds.add('r2');
    await library.refresh(owner, remote);
    expect((await library.all(owner)).map((r) => r.id).toSet(), {'r1', 'r2'});
    expect(images.stored, {'https://cdn.example/r2.webp?sig=abc'});

    remote.savedIds.remove('r2');
    await library.refresh(owner, remote);
    expect((await library.all(owner)).map((r) => r.id), ['r1']);
    expect(images.stored, isEmpty);
  });

  test('a failed refresh leaves the device copy as it was', () async {
    await library.refresh(owner, remote);
    remote.offline = true;
    await expectLater(library.refresh(owner, remote), throwsA(isA<DioException>()));
    expect((await library.all(owner)).map((r) => r.id), ['r1']);
  });

  test('offline, saved recipes open from the device and others still fail', () async {
    await library.refresh(owner, remote);
    remote.offline = true;

    final recipe = await repo.recipe('r1');
    expect(recipe.title, sampleRecipe.title);
    expect(recipe.fromDevice, isTrue);
    expect(recipe.steps, hasLength(2)); // enough to cook

    await expectLater(repo.recipe('r2'), throwsA(isA<DioException>()));
    final saved = await repo.saved();
    expect(saved.items.map((c) => c.id), ['r1']);
  });

  test('saving keeps a copy right away; unsaving removes it', () async {
    await repo.setSaved('r2', true);
    expect(await library.has(owner, 'r2'), isTrue);
    await repo.setSaved('r2', false);
    expect(await library.has(owner, 'r2'), isFalse);
  });

  test('opening a saved recipe online updates the device copy', () async {
    await library.refresh(owner, remote);
    remote.recipes['r1'] = sampleRecipe.copyWith(likes: 42);
    final online = await repo.recipe('r1');
    expect(online.fromDevice, isFalse);
    expect((await library.get(owner, 'r1'))!.likes, 42);
  });

  test('image files are keyed by URL without the signature', () {
    expect(
      imageKey('https://cdn.example/a.webp?sig=1'),
      imageKey('https://cdn.example/a.webp?sig=2'),
    );
    expect(imageKey('https://cdn.example/a.webp'), isNot(imageKey('https://cdn.example/b.webp')));
    expect(imageKey('https://cdn.example/a.webp'), hasLength(16));
  });

  test('disk image files survive a restart', () async {
    final dir = await Directory.systemTemp.createTemp('crispai-images');
    addTearDown(() => dir.delete(recursive: true));
    final source = File('${dir.path}/source.webp')..writeAsBytesSync([1, 2, 3]);
    final dio = Dio()..httpClientAdapter = _FileAdapter(source);
    final first = DiskImageFiles(root: () async => dir, dio: dio);
    await first.init();
    await first.download('https://cdn.example/a.webp?sig=1');

    final second = DiskImageFiles(root: () async => dir, dio: dio);
    expect(second.localFile('https://cdn.example/a.webp?sig=2'), isNull); // not loaded yet
    await second.init();
    expect(second.localFile('https://cdn.example/a.webp?sig=2')!.readAsBytesSync(), [1, 2, 3]);
    await second.remove('https://cdn.example/a.webp');
    expect(second.localFile('https://cdn.example/a.webp'), isNull);
  });
}

/// Serves one file's bytes for every request.
class _FileAdapter implements HttpClientAdapter {
  _FileAdapter(this.file);
  final File file;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? body,
    Future<void>? cancel,
  ) async => ResponseBody.fromBytes(file.readAsBytesSync(), 200);

  @override
  void close({bool force = false}) {}
}
