import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What Google Play says about a newer version of the app.
enum UpdateAvailability { unknown, notAvailable, available, inProgress }

/// Where a downloaded (flexible) update stands.
enum InstallStatus {
  unknown,
  pending,
  downloading,
  downloaded,
  installing,
  installed,
  failed,
  canceled,
}

/// Flexible: downloads in the background while the app stays usable. Immediate: a full-screen
/// Play flow that blocks the app until the update is installed.
enum UpdateType { flexible, immediate }

/// How the person answered the Play update dialog.
enum UpdateFlowResult { accepted, declined, failed }

T _byName<T extends Enum>(List<T> values, Object? name, T fallback) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

@immutable
class UpdateInfo {
  const UpdateInfo({
    required this.availability,
    this.installStatus = InstallStatus.unknown,
    this.availableVersionCode = 0,
    this.priority = 0,
    this.stalenessDays,
    this.flexibleAllowed = false,
    this.immediateAllowed = false,
    this.declinedAt,
  });

  factory UpdateInfo.fromMap(Map<Object?, Object?> map) {
    final declined = map['declinedAtMillis'];
    return UpdateInfo(
      availability: _byName(
        UpdateAvailability.values,
        map['availability'],
        UpdateAvailability.unknown,
      ),
      installStatus: _byName(InstallStatus.values, map['installStatus'], InstallStatus.unknown),
      availableVersionCode: (map['availableVersionCode'] as int?) ?? 0,
      priority: (map['priority'] as int?) ?? 0,
      stalenessDays: map['stalenessDays'] as int?,
      flexibleAllowed: map['flexibleAllowed'] == true,
      immediateAllowed: map['immediateAllowed'] == true,
      declinedAt: declined is int ? DateTime.fromMillisecondsSinceEpoch(declined) : null,
    );
  }

  final UpdateAvailability availability;
  final InstallStatus installStatus;
  final int availableVersionCode;

  /// 0-5, set per release in the Play Developer API (`inAppUpdatePriority`). 0 when unset.
  final int priority;

  /// Days since Play learned about the update, or null when it doesn't know.
  final int? stalenessDays;
  final bool flexibleAllowed;
  final bool immediateAllowed;

  /// When the person last said "not now" to this same version, if they did.
  final DateTime? declinedAt;
}

@immutable
class InstallState {
  const InstallState(this.status, {this.bytesDownloaded = 0, this.totalBytes = 0});

  factory InstallState.fromMap(Map<Object?, Object?> map) => InstallState(
    _byName(InstallStatus.values, map['installStatus'], InstallStatus.unknown),
    bytesDownloaded: (map['bytesDownloaded'] as int?) ?? 0,
    totalBytes: (map['totalBytes'] as int?) ?? 0,
  );

  final InstallStatus status;
  final int bytesDownloaded;
  final int totalBytes;

  /// 0-1 while downloading, null when the size isn't known yet.
  double? get progress => totalBytes > 0 ? bytesDownloaded / totalBytes : null;
}

/// Google Play In-App Updates. On anything but an Android build installed from Play,
/// [check] returns null and nothing else happens.
abstract class AppUpdates {
  Future<UpdateInfo?> check();
  Future<UpdateFlowResult> start(UpdateType type);

  /// Installs a downloaded flexible update. Android restarts the app to do it.
  Future<void> complete();

  /// Progress of a flexible update.
  Stream<InstallState> get states;
}

class PlayAppUpdates implements AppUpdates {
  static const _methods = MethodChannel('app.crispai/updates');
  static const _events = EventChannel('app.crispai/updates/state');

  bool get _android => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<UpdateInfo?> check() async {
    if (!_android) return null;
    try {
      final map = await _methods.invokeMapMethod<Object?, Object?>('check');
      return map == null ? null : UpdateInfo.fromMap(map);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<UpdateFlowResult> start(UpdateType type) async {
    if (!_android) return UpdateFlowResult.failed;
    try {
      final name = await _methods.invokeMethod<String>('start', {'type': type.name});
      return _byName(UpdateFlowResult.values, name, UpdateFlowResult.failed);
    } on PlatformException {
      return UpdateFlowResult.failed;
    } on MissingPluginException {
      return UpdateFlowResult.failed;
    }
  }

  @override
  Future<void> complete() async {
    if (!_android) return;
    try {
      await _methods.invokeMethod<void>('complete');
    } on PlatformException {
      // Play couldn't install it now; the next launch offers it again.
    } on MissingPluginException {
      // Not an Android build.
    }
  }

  @override
  Stream<InstallState> get states => _android
      ? _events
            .receiveBroadcastStream()
            .where((e) => e is Map)
            .map((e) => InstallState.fromMap(e as Map<Object?, Object?>))
            .handleError((Object _) {})
      : const Stream.empty();
}

final appUpdatesProvider = Provider<AppUpdates>((ref) => PlayAppUpdates());
