import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';

import '../../app/router.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../profile/photo_cropper.dart';
import 'book_screen.dart' show bookAuthor;
import 'book_store.dart';
import 'shared_text.dart';

/// Text or a photo another app shared with Crispai from Android's share sheet.
@immutable
class SharedItem {
  const SharedItem({this.subject, this.text, this.photo});

  final String? subject;
  final String? text;

  /// JPEG, already scaled down and without its metadata (Android side).
  final Uint8List? photo;

  bool get isEmpty =>
      (text ?? '').trim().isEmpty && (subject ?? '').trim().isEmpty && photo == null;

  static SharedItem? fromMap(Object? value) {
    if (value is! Map) return null;
    final photo = value['photo'];
    final item = SharedItem(
      subject: value['subject'] as String?,
      text: value['text'] as String?,
      photo: photo is Uint8List ? photo : null,
    );
    return item.isEmpty ? null : item;
  }
}

/// Where shared items come from. Android keeps one waiting until the app asks for it, and
/// calls [onShared] when another arrives while the app is open.
abstract class ShareSource {
  Future<SharedItem?> take();
  void listen(VoidCallback onShared);
  void dispose();
}

class AndroidShareSource implements ShareSource {
  static const _channel = MethodChannel('app.crispai/share');

  @override
  Future<SharedItem?> take() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      return SharedItem.fromMap(await _channel.invokeMethod<Object?>('take'));
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  void listen(VoidCallback onShared) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'shared') onShared();
    });
  }

  @override
  void dispose() => _channel.setMethodCallHandler(null);
}

final shareSourceProvider = Provider<ShareSource>((ref) => AndroidShareSource());

/// Turns what is shared into a new recipe in the book and opens it in the editor, with the book
/// underneath so that Back lands there. A shared photo first goes through the same cropper as
/// a photo picked in the editor. Watch it once, near the top of the app.
final shareInboxProvider = Provider<void>((ref) {
  final source = ref.watch(shareSourceProvider);
  var busy = false;
  Future<void> next() async {
    if (busy) return;
    busy = true;
    try {
      SharedItem? item;
      while ((item = await source.take()) != null) {
        await openShared(ref, item!);
      }
    } finally {
      busy = false;
    }
  }

  source.listen(() => unawaited(next()));
  unawaited(next());
  ref.onDispose(source.dispose);
});

/// Adds [item] to the book as a new recipe and opens it.
Future<BookEntry> openShared(Ref ref, SharedItem item) async {
  // At a cold start the session may still be loading; the recipe is credited to whoever it
  // turns out to be.
  final viewer = await ref.read(sessionProvider.future).catchError((Object _) => null);
  final store = ref.read(bookStoreProvider);
  final entry = await store.create(
    form: sharedRecipeForm(subject: item.subject, text: item.text),
    author: bookAuthor(viewer),
  );
  final router = ref.read(routerProvider);
  router.go('/saved?view=book');
  unawaited(router.push('/book/${entry.id}?new=1'));
  final photo = item.photo;
  if (photo != null) {
    // Wait for the editor to be on screen, so the cropper opens over it.
    await WidgetsBinding.instance.endOfFrame;
    final context = router.routerDelegate.navigatorKey.currentContext;
    if (context != null && context.mounted) {
      final t = AppLocalizations.of(context);
      final cropped = await cropPhoto(
        context,
        photo: photo,
        shape: CropShape.photo,
        title: t.bookPhotoTitle,
      );
      if (cropped != null) await store.setPhoto(entry.id, cropped);
    }
  }
  return entry;
}
