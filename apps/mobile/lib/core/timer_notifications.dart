import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'image_cache.dart';
import 'image_files.dart';

/// The words a timer notification shows, in the app's language.
typedef TimerNotificationText = ({String channel, String recipe, String label, String doneTitle});

/// A running cooking timer in the phone's notification shade (Android): a countdown with the
/// recipe's photo, so the cook can see what is on the stove without opening the app. The
/// Clock app still does the ringing (see `clock_timers.dart`).
abstract class TimerNotifications {
  /// Shows (or updates) the countdown for timer [id], ending at [endsAt].
  Future<void> running(
    String id, {
    required TimerNotificationText text,
    required DateTime endsAt,
    Uint8List? picture,
  });

  /// Replaces the countdown with a quiet "done" note.
  Future<void> done(String id, {required TimerNotificationText text, Uint8List? picture});

  Future<void> cancel(String id);
}

/// A stable notification id for a timer id ("s1:t1"), the same on every run of the app.
int notificationId(String timerId) {
  var hash = 0x811c9dc5;
  for (final unit in timerId.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

class AndroidTimerNotifications implements TimerNotifications {
  AndroidTimerNotifications([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  Future<bool>? _ready;

  static const _icon = 'ic_stat_timer';

  bool get _supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Sets the plugin up once and asks for the notification permission (Android 13+) the first
  /// time a timer starts. False when notifications are off for the app.
  Future<bool> _prepare() => _ready ??= () async {
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(android: AndroidInitializationSettings(_icon)),
      );
      final android = _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestNotificationsPermission() ?? true;
    } catch (_) {
      return false;
    }
  }();

  AndroidNotificationDetails _details(
    TimerNotificationText text,
    Uint8List? picture, {
    DateTime? endsAt,
  }) => AndroidNotificationDetails(
    'cooking-timers',
    text.channel,
    icon: _icon,
    importance: Importance.low,
    priority: Priority.low,
    playSound: false,
    enableVibration: false,
    onlyAlertOnce: true,
    category: AndroidNotificationCategory.stopwatch,
    ongoing: endsAt != null,
    autoCancel: endsAt == null,
    showWhen: endsAt != null,
    when: endsAt?.millisecondsSinceEpoch,
    usesChronometer: endsAt != null,
    chronometerCountDown: endsAt != null,
    // Gone by itself once it reaches zero, if the app is not there to replace it.
    timeoutAfter: endsAt?.difference(DateTime.now()).inMilliseconds,
    largeIcon: picture == null ? null : ByteArrayAndroidBitmap(picture),
    styleInformation: picture == null
        ? null
        : BigPictureStyleInformation(ByteArrayAndroidBitmap(picture), hideExpandedLargeIcon: true),
  );

  @override
  Future<void> running(
    String id, {
    required TimerNotificationText text,
    required DateTime endsAt,
    Uint8List? picture,
  }) async {
    if (!_supported || !await _prepare()) return;
    try {
      await _plugin.show(
        id: notificationId(id),
        title: text.label,
        body: text.recipe,
        notificationDetails: NotificationDetails(android: _details(text, picture, endsAt: endsAt)),
      );
    } catch (_) {
      // A notification is a nice extra: the timer itself keeps running in the app.
    }
  }

  @override
  Future<void> done(String id, {required TimerNotificationText text, Uint8List? picture}) async {
    if (!_supported || !await _prepare()) return;
    try {
      await _plugin.show(
        id: notificationId(id),
        title: '${text.doneTitle} ${text.label}',
        body: text.recipe,
        notificationDetails: NotificationDetails(android: _details(text, picture)),
      );
    } catch (_) {}
  }

  @override
  Future<void> cancel(String id) async {
    if (!_supported || _ready == null) return;
    try {
      await _plugin.cancel(id: notificationId(id));
    } catch (_) {}
  }
}

final timerNotificationsProvider = Provider<TimerNotifications>(
  (ref) => AndroidTimerNotifications(),
);

/// The recipe photo for a timer notification: the copy on the device if there is one,
/// otherwise downloaded once. Null when there is no photo or it can't be read in time.
class TimerPictures {
  TimerPictures(this._files, {Dio? dio})
    : _dio = dio ?? Dio(BaseOptions(receiveTimeout: const Duration(seconds: 10)));

  final ImageFiles _files;
  final Dio _dio;
  final _cache = <String, Uint8List?>{};

  /// Big pictures above this are skipped: Android drops oversized notification bitmaps.
  static const maxBytes = 1500000;

  Future<Uint8List?> load(String? url) async {
    if (url == null) return null;
    if (_cache.containsKey(url)) return _cache[url];
    Uint8List? bytes;
    try {
      final File? file = url.startsWith('file://')
          ? File.fromUri(Uri.parse(url))
          : _files.localFile(url);
      if (file != null && file.existsSync()) {
        bytes = await file.readAsBytes();
      } else if (url.startsWith('http')) {
        // A notification picture is at most about 1000 px wide on any phone.
        final response = await _dio.get<List<int>>(
          sizedImageUrl(url, 1000),
          options: Options(responseType: ResponseType.bytes),
        );
        final data = response.data;
        if (data != null) bytes = Uint8List.fromList(data);
      }
    } catch (_) {
      bytes = null;
    }
    if (bytes != null && bytes.length > maxBytes) bytes = null;
    return _cache[url] = bytes;
  }
}

final timerPicturesProvider = Provider<TimerPictures>(
  (ref) => TimerPictures(ref.watch(imageFilesProvider)),
);
