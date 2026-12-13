import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/local_db.dart';
import '../editor/draft.dart';
import '../recipes/domain.dart';
import 'book_recipe.dart';

final bookPhotosProvider = Provider<BookPhotos>((ref) => DiskBookPhotos());

final bookStoreProvider = Provider<BookStore>(
  (ref) => BookStore(ref.watch(localDatabaseProvider), ref.watch(bookPhotosProvider)),
);

/// One recipe in the book.
class BookEntry {
  const BookEntry({
    required this.recipe,
    required this.createdAt,
    required this.updatedAt,
    this.form,
    this.sourceId,
  });

  final RecipeDetail recipe;

  /// The text last typed in the book editor; null for a copy that was never edited.
  final DraftForm? form;

  /// The cloud recipe this is a copy of.
  final String? sourceId;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get id => recipe.id;

  /// Written on this device (not copied from the cloud): the user may publish it.
  bool get ownRecipe => sourceId == null;

  /// What the editor opens with.
  DraftForm get editableForm => form ?? bookFormFromDetail(recipe);
}

/// The book's photos: files under the app's own folder, kept until the recipe is deleted
/// (unlike the offline library's cache). A photo's address in `cover_url` is a `file://` URI.
abstract class BookPhotos {
  /// Downloads [url] for the book recipe [id]. Returns the file's URI.
  Future<String> download(String id, String url);

  /// Stores [bytes] (an image the user picked) for the book recipe [id]. Returns its URI.
  Future<String> write(String id, Uint8List bytes);
  Future<void> remove(String uri);
}

class DiskBookPhotos implements BookPhotos {
  DiskBookPhotos({Future<Directory> Function()? root, Dio? dio})
    : _root = root ?? getApplicationSupportDirectory,
      _dio = dio ?? Dio(BaseOptions(receiveTimeout: const Duration(seconds: 30)));

  final Future<Directory> Function() _root;
  final Dio _dio;

  Future<File> _file(String id) async {
    final dir = Directory('${(await _root()).path}/book-photos');
    if (!dir.existsSync()) await dir.create(recursive: true);
    // A new name on every change, so an image already on screen is not served from the cache.
    return File('${dir.path}/$id-${DateTime.now().microsecondsSinceEpoch}.img');
  }

  @override
  Future<String> download(String id, String url) async {
    final file = await _file(id);
    final part = '${file.path}.part';
    await _dio.download(url, part);
    await File(part).rename(file.path);
    return file.uri.toString();
  }

  @override
  Future<String> write(String id, Uint8List bytes) async {
    final file = await _file(id);
    await file.writeAsBytes(bytes, flush: true);
    return file.uri.toString();
  }

  @override
  Future<void> remove(String uri) async {
    final parsed = Uri.tryParse(uri);
    if (parsed == null || parsed.scheme != 'file') return;
    final file = File.fromUri(parsed);
    if (file.existsSync()) await file.delete();
  }
}

/// The user's own recipe book on this device. Needs no account and no network.
class BookStore {
  BookStore(this._db, this._photos, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final LocalDatabase _db;
  final BookPhotos _photos;
  final DateTime Function() _now;

  /// Every recipe in the book, most recently changed first.
  Stream<List<BookEntry>> watchAll() =>
      (_db.select(_db.bookRecipes)..orderBy([(r) => OrderingTerm.desc(r.updatedAt)])).watch().map(
        (rows) => rows.map(_fromRow).toList(),
      );

  Stream<BookEntry?> watch(String id) => (_db.select(
    _db.bookRecipes,
  )..where((r) => r.id.equals(id))).watchSingleOrNull().map((r) => r == null ? null : _fromRow(r));

  Future<BookEntry?> get(String id) async {
    final row = await (_db.select(
      _db.bookRecipes,
    )..where((r) => r.id.equals(id))).getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  /// The book's copy of the cloud recipe [sourceId], if there is one.
  Future<BookEntry?> bySource(String sourceId) async {
    final row =
        await (_db.select(_db.bookRecipes)
              ..where((r) => r.sourceId.equals(sourceId))
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  /// A new recipe written on the device.
  Future<BookEntry> create({required DraftForm form, required Author author}) async {
    final id = newBookId();
    final now = _now();
    await _db
        .into(_db.bookRecipes)
        .insert(
          BookRecipesCompanion.insert(
            id: id,
            detail: jsonEncode(bookDetailFromForm(id: id, form: form, author: author)),
            form: Value(jsonEncode(form.toJson())),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return (await get(id))!;
  }

  /// Stores an edit from the book editor.
  Future<void> edit(String id, DraftForm form) => _db.transaction(() async {
    final entry = await get(id);
    if (entry == null || entry.form == form) return;
    final detail = bookDetailFromForm(
      id: id,
      form: form,
      author: entry.recipe.author,
      previous: entry.recipe.toJson(),
    );
    await _update(
      id,
      BookRecipesCompanion(
        detail: Value(jsonEncode(detail)),
        form: Value(jsonEncode(form.toJson())),
        updatedAt: Value(_now()),
      ),
    );
  });

  /// Copies a cloud recipe into the book, with its photo, and returns the copy. A recipe that
  /// is already in the book is not copied again, so edits to the copy are never overwritten.
  Future<BookEntry> saveFromCloud(RecipeDetail recipe) async {
    final existing = await bySource(recipe.id);
    if (existing != null) return existing;
    final id = newBookId();
    String? cover;
    final url = recipe.coverUrl;
    if (url != null) {
      try {
        cover = await _photos.download(id, url);
      } catch (_) {
        // The recipe matters more than its photo: keep it without one.
      }
    }
    final now = _now();
    await _db
        .into(_db.bookRecipes)
        .insert(
          BookRecipesCompanion.insert(
            id: id,
            detail: jsonEncode(bookCopyOf(recipe, id: id, coverUrl: cover)),
            sourceId: Value(recipe.id),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return (await get(id))!;
  }

  /// Sets or clears (null [bytes]) the recipe's photo.
  Future<void> setPhoto(String id, Uint8List? bytes) async {
    final entry = await get(id);
    if (entry == null) return;
    final uri = bytes == null ? null : await _photos.write(id, bytes);
    final json = entry.recipe.toJson()..['cover_url'] = uri;
    await _update(
      id,
      BookRecipesCompanion(detail: Value(jsonEncode(json)), updatedAt: Value(_now())),
    );
    final old = entry.recipe.coverUrl;
    if (old != null) await _photos.remove(old);
  }

  Future<void> delete(String id) async {
    final entry = await get(id);
    await (_db.delete(_db.bookRecipes)..where((r) => r.id.equals(id))).go();
    final cover = entry?.recipe.coverUrl;
    if (cover != null) await _photos.remove(cover);
  }

  Future<void> _update(String id, BookRecipesCompanion values) =>
      (_db.update(_db.bookRecipes)..where((r) => r.id.equals(id))).write(values);

  BookEntry _fromRow(BookRecipeRow row) => BookEntry(
    recipe: RecipeDetail.fromJson((jsonDecode(row.detail) as Map).cast<String, Object?>()),
    form: row.form == null
        ? null
        : DraftForm.fromJson((jsonDecode(row.form!) as Map).cast<String, Object?>()),
    sourceId: row.sourceId,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}
