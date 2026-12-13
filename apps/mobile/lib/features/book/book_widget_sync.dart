import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/home_surfaces.dart';
import 'book_store.dart';

/// The book, as the "from my book" home-screen widget needs it: titles, times and the photos
/// kept on this phone, most recently changed first. At most [limit] recipes.
List<BookPick> bookPicks(List<BookEntry> entries, {int limit = 50}) => [
  for (final entry in entries.take(limit))
    BookPick(
      id: entry.id,
      title: entry.recipe.title,
      minutes: entry.recipe.totalMinutes,
      photoPath: localPhotoPath(entry.recipe.coverUrl),
    ),
];

/// The file behind a `file://` photo address; null for a photo on the web or none.
String? localPhotoPath(String? url) {
  if (url == null) return null;
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme != 'file') return null;
  return uri.toFilePath();
}

/// Keeps the "from my book" widget in step with the book while the app runs. Watch it once,
/// near the top of the app.
final bookWidgetSyncProvider = Provider<void>((ref) {
  final surfaces = ref.watch(homeSurfacesProvider);
  List<BookPick>? last;
  final sub = ref.watch(bookStoreProvider).watchAll().listen(
    (entries) {
      final picks = bookPicks(entries);
      if (last != null && _same(last!, picks)) return;
      last = picks;
      unawaited(surfaces.book(picks));
    },
    // The widget keeps what it last showed.
    onError: (Object _) {},
  );
  ref.onDispose(sub.cancel);
});

bool _same(List<BookPick> a, List<BookPick> b) => listEquals(
  [for (final p in a) p.toJson().toString()],
  [for (final p in b) p.toJson().toString()],
);
