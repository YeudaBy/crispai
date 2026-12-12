import 'dart:typed_data';

import 'package:crispai/core/local_db.dart';
import 'package:crispai/features/book/book_repository.dart';
import 'package:crispai/features/book/book_store.dart';
import 'package:crispai/features/editor/draft.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

void main() {
  late LocalDatabase db;
  late FakeBookPhotos photos;
  late BookStore book;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = LocalDatabase(NativeDatabase.memory());
    photos = FakeBookPhotos();
    book = BookStore(db, photos);
  });
  tearDown(() => db.close());

  const me = Author(id: '', handle: '', displayName: '');

  test('a recipe written on the device is stored and can be edited', () async {
    final entry = await book.create(
      form: const DraftForm(title: 'פסטה', ingredients: '200 גרם פסטה', steps: 'מבשלים 8 דקות'),
      author: me,
    );
    expect(entry.ownRecipe, isTrue);
    expect(entry.recipe.title, 'פסטה');
    expect(entry.recipe.steps.single.timers.single.seconds, 480);

    await book.edit(entry.id, entry.editableForm.copyWith(title: 'פסטה ברוטב'));
    final edited = await book.get(entry.id);
    expect(edited!.recipe.title, 'פסטה ברוטב');
    expect((await book.watchAll().first).map((e) => e.id), [entry.id]);
  });

  test('a cloud recipe is copied once, with its photo, and keeps its source', () async {
    final cloud = RecipeDetail.fromJson(
      sampleRecipe.toJson()..['cover_url'] = 'https://cdn.example/r1.webp',
    );
    final copy = await book.saveFromCloud(cloud);
    expect(copy.sourceId, 'r1');
    expect(copy.ownRecipe, isFalse);
    expect(copy.recipe.id, isNot('r1'));
    expect(copy.recipe.title, cloud.title);
    expect(copy.recipe.author.displayName, cloud.author.displayName);
    expect(copy.recipe.coverUrl, startsWith('mem://'));
    expect(photos.downloaded, ['https://cdn.example/r1.webp']);

    final again = await book.saveFromCloud(cloud);
    expect(again.id, copy.id);
    expect(await book.watchAll().first, hasLength(1));
  });

  test('a photo can be set and removed, and deleting a recipe removes its photo', () async {
    final entry = await book.create(
      form: const DraftForm(title: 'סלט'),
      author: me,
    );
    await book.setPhoto(entry.id, Uint8List.fromList([1, 2]));
    final withPhoto = await book.get(entry.id);
    expect(photos.files.keys, [withPhoto!.recipe.coverUrl]);
    await book.delete(entry.id);
    expect(photos.files, isEmpty);
    expect(await book.get(entry.id), isNull);
  });

  test('the repository serves book recipes from the device and scales them', () async {
    final remote = FakeRecipeRepository();
    final repo = BookFirstRecipeRepository(remote, book);
    final entry = await book.create(
      form: const DraftForm(servings: '2', ingredients: '1 כוס אורז'),
      author: me,
    );
    final scaled = await repo.recipe(entry.id, servings: 4);
    expect(scaled.ingredients.single.items.single.display, '2 כוס אורז');
    expect((await repo.recipe('r1')).id, 'r1');
    await book.delete(entry.id);
    expect(repo.recipe(entry.id), throwsA(isA<BookRecipeMissing>()));
  });
}
