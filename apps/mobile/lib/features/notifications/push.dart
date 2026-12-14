import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crispai_api/crispai_api.dart' as api;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../app/app_links.dart';
import '../../app/router.dart';
import '../../app/toasts.dart';
import '../../core/api.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';

/// Push notifications on Android, through Firebase Cloud Messaging.
///
/// The server sends a push for the same things that land in the website's notification list
/// (follows, comments, replies, likes, cooks, versions, mentions), on the types each person
/// chose. This phone takes part once the user is signed in, the build carries the Firebase
/// config (android/app/build.gradle.kts) and the server has its Firebase key
/// (`GET /v1/push/config`). Android shows a push by itself while the app is closed or in the
/// background; while it is open, a toast shows it instead. Tapping either opens the recipe or
/// profile it is about.

/// The Android channel pushes are shown in. The server sends the same id (fcm.py).
const pushChannelId = 'crispai_default';

/// One push, as the server sends it (texts.py): a title, a line and the website path it is about.
@immutable
class PushMessage {
  const PushMessage({required this.title, required this.body, required this.path, this.tag});

  final String title;
  final String body;

  /// The website path, e.g. `/r/{id}` or `/@dana`.
  final String path;

  /// `{type}:{subject}`, e.g. `comment:{recipe id}`.
  final String? tag;

  /// What kind of notification it is (`comment`, `follow`…), from the tag.
  String? get type => tag?.split(':').first;
}

/// Where tapping [message] goes in the app. Comments and cooks open the recipe's comments;
/// anything the app has no screen for (the website's notification list) opens home.
String pushLocation(PushMessage message) {
  final path = message.path.startsWith('/') ? message.path : '/${message.path}';
  final location = webLinkLocation(Uri.parse('https://app$path')) ?? '/';
  if (RegExp(r'^/r/[0-9a-f-]{36}$').hasMatch(location)) {
    switch (message.type) {
      case 'comment' || 'reply' || 'mention':
        return '$location/comments';
      case 'cooked':
        return '$location/comments?tab=cooked';
    }
  }
  return location;
}

/// The phone's side of push: Firebase on Android, nothing elsewhere. Tests use a fake.
abstract class PushSource {
  /// Sets Firebase up. False when this build or device can't get pushes.
  Future<bool> start();

  /// Asks for the notification permission (Android 13+). False when it is refused.
  Future<bool> requestPermission();

  /// This phone's address for pushes, or null when there is none yet.
  Future<String?> token();

  Stream<String> get tokenRefresh;

  /// Pushes that arrive while the app is open.
  Stream<PushMessage> get foreground;

  /// Pushes tapped while the app was in the background.
  Stream<PushMessage> get opened;

  /// The push that started the app, if it was opened by tapping one.
  Future<PushMessage?> initial();
}

PushMessage? _fromRemote(RemoteMessage message) {
  final path = message.data['path'];
  if (path is! String || path.isEmpty) return null;
  return PushMessage(
    title: message.notification?.title ?? '',
    body: message.notification?.body ?? '',
    path: path,
    tag: message.data['tag'] as String?,
  );
}

class FirebasePushSource implements PushSource {
  Future<bool>? _started;

  bool get _android => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<bool> start() => _started ??= () async {
    if (!_android) return false;
    try {
      // The values come from the build (string resources made from google-services.json).
      // Without them this throws, and the app goes on without push.
      await Firebase.initializeApp();
      // The channel Android shows pushes in, named in the app's language.
      final t = lookupAppLocalizations(const Locale('he'));
      await FlutterLocalNotificationsPlugin()
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(
            AndroidNotificationChannel(
              pushChannelId,
              t.pushChannelName,
              description: t.pushChannelDescription,
              importance: Importance.high,
            ),
          );
      return true;
    } catch (error) {
      debugPrint('push: not available ($error)');
      return false;
    }
  }();

  @override
  Future<bool> requestPermission() async {
    try {
      final settings = await FirebaseMessaging.instance.requestPermission();
      return settings.authorizationStatus != AuthorizationStatus.denied;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<String?> token() async {
    try {
      // The registration token, which the server's FCM HTTP v1 sender addresses
      // (`message.token`). Its replacement, register(), yields a Firebase Installation ID for
      // FCM's newer direct-send API, which the server does not use.
      // ignore: deprecated_member_use
      return await FirebaseMessaging.instance.getToken();
    } catch (error) {
      debugPrint('push: no token ($error)');
      return null;
    }
  }

  // The registration token's replacement, as for token() above.
  @override
  // ignore: deprecated_member_use
  Stream<String> get tokenRefresh => FirebaseMessaging.instance.onTokenRefresh;

  @override
  Stream<PushMessage> get foreground =>
      FirebaseMessaging.onMessage.map(_fromRemote).where((m) => m != null).cast<PushMessage>();

  @override
  Stream<PushMessage> get opened => FirebaseMessaging.onMessageOpenedApp
      .map(_fromRemote)
      .where((m) => m != null)
      .cast<PushMessage>();

  @override
  Future<PushMessage?> initial() async {
    try {
      final message = await FirebaseMessaging.instance.getInitialMessage();
      return message == null ? null : _fromRemote(message);
    } catch (_) {
      return null;
    }
  }
}

final pushSourceProvider = Provider<PushSource>((ref) => FirebasePushSource());

/// Whether pushes are wanted on this phone (the switch in settings). Kept on the device: each
/// phone and browser decides for itself, like on the website.
abstract class PushPreferenceStore {
  Future<bool> load();
  Future<void> save(bool on);
}

class FilePushPreferenceStore implements PushPreferenceStore {
  Future<File> get _file async =>
      File('${(await getApplicationSupportDirectory()).path}/push.json');

  @override
  Future<bool> load() async {
    try {
      final file = await _file;
      if (!await file.exists()) return true;
      final json = jsonDecode(await file.readAsString()) as Map<String, Object?>;
      return json['on'] != false;
    } catch (_) {
      return true;
    }
  }

  @override
  Future<void> save(bool on) async {
    try {
      await (await _file).writeAsString(jsonEncode({'on': on}));
    } catch (error) {
      debugPrint('push: could not save the choice ($error)');
    }
  }
}

final pushPreferenceStoreProvider = Provider<PushPreferenceStore>(
  (ref) => FilePushPreferenceStore(),
);

/// Where push stands on this phone, for the settings screen.
enum PushStatus {
  /// No push here: signed out, a build without Firebase, or the server can't send yet.
  unavailable,

  /// Turned off on this phone.
  off,

  /// Android's notification permission is refused.
  blocked,

  /// This phone gets pushes.
  on,
}

/// The token this phone last registered with the server. Kept apart from [PushController] so
/// signing out can remove it without depending on the session-watching controller.
class PushRegistration {
  PushRegistration(this._api);

  final api.CrispaiApi Function() _api;
  String? token;

  /// Stops pushes to this phone on the server. Called before signing out, while the session
  /// still works.
  Future<void> forget() async {
    final registered = token;
    if (registered == null) return;
    token = null;
    try {
      await _api().getNotificationsApi().pushDevicesRemove(
        pushDeviceRemoveIn: api.PushDeviceRemoveIn((b) => b.token = registered),
      );
    } catch (_) {
      // The server also forgets a phone once pushes to it bounce.
    }
  }
}

final pushRegistrationProvider = Provider<PushRegistration>(
  (ref) => PushRegistration(() => ref.read(apiProvider)),
);

/// Registers this phone with the server while the user is signed in and wants pushes, and keeps
/// the registration current when Firebase changes the token.
class PushController extends AsyncNotifier<PushStatus> {
  StreamSubscription<String>? _refresh;

  @override
  Future<PushStatus> build() async {
    ref.onDispose(() => _refresh?.cancel());
    final viewer = await ref.watch(sessionProvider.future).catchError((Object _) => null);
    if (viewer == null) return PushStatus.unavailable;
    final source = ref.read(pushSourceProvider);
    if (!await source.start()) return PushStatus.unavailable;
    try {
      final config = await ref.read(apiProvider).getNotificationsApi().pushConfig();
      if (config.data?.android != true) return PushStatus.unavailable;
    } catch (_) {
      return PushStatus.unavailable;
    }
    if (!await ref.read(pushPreferenceStoreProvider).load()) return PushStatus.off;
    if (!await source.requestPermission()) return PushStatus.blocked;
    final token = await source.token();
    if (token == null) return PushStatus.unavailable;
    await _register(token);
    _refresh = source.tokenRefresh.listen((token) => unawaited(_register(token)));
    return PushStatus.on;
  }

  Future<void> _register(String token) async {
    try {
      await ref
          .read(apiProvider)
          .getNotificationsApi()
          .pushDevicesRegister(
            pushDeviceIn: api.PushDeviceIn(
              (b) => b
                ..platform = api.PushPlatform.android
                ..token = token,
            ),
          );
      ref.read(pushRegistrationProvider).token = token;
    } catch (error) {
      // Tried again on the next start or token change.
      debugPrint('push: could not register this phone ($error)');
    }
  }

  /// The switch in settings.
  Future<void> setOn(bool on) async {
    await ref.read(pushPreferenceStoreProvider).save(on);
    if (!on) {
      unawaited(_refresh?.cancel());
      _refresh = null;
      await ref.read(pushRegistrationProvider).forget();
      state = const AsyncData(PushStatus.off);
      return;
    }
    ref.invalidateSelf();
    await future;
  }
}

final pushControllerProvider = AsyncNotifierProvider<PushController, PushStatus>(
  PushController.new,
);

/// Opens what a tapped push is about, and shows pushes that arrive while the app is open as a
/// toast. Watch it once, near the top of the app.
final pushMessagesProvider = Provider<void>((ref) {
  // Registers this phone (and keeps doing so as the session changes).
  ref.listen(pushControllerProvider, (_, _) {}, fireImmediately: true);
  final source = ref.read(pushSourceProvider);
  final subscriptions = <StreamSubscription<PushMessage>>[];
  ref.onDispose(() {
    for (final s in subscriptions) {
      unawaited(s.cancel());
    }
  });

  void open(PushMessage message) => ref.read(routerProvider).push(pushLocation(message));

  void show(PushMessage message) {
    final context = ref.read(routerProvider).routerDelegate.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    final t = AppLocalizations.of(context);
    final text = message.body.isNotEmpty ? message.body : message.title;
    AppToaster.of(context).message(text, action: t.pushOpen, onAction: () => open(message));
  }

  unawaited(() async {
    if (!await source.start()) return;
    subscriptions
      ..add(source.opened.listen(open))
      ..add(source.foreground.listen(show));
    final first = await source.initial();
    if (first != null) open(first);
  }());
});
