import 'dart:convert';

import 'package:crispai_api/crispai_api.dart' as api;
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api.dart';
import '../../core/local_db.dart';
import '../auth/session.dart';
import '../book/book_recipe.dart' show isBookRecipeId;

/// A timer in saved progress, keyed by the recipe timer's id.
///
/// Running: [startedAt] is when it last started and [pausedRemaining] the seconds that were left
/// at that moment (null = the full duration). Paused: [startedAt] is null and [pausedRemaining]
/// is the seconds left. This is also how it is stored in `/v1/cooking-sessions`.
class SavedTimer {
  const SavedTimer({required this.timerId, this.startedAt, this.pausedRemaining});
  final String timerId;
  final DateTime? startedAt;
  final int? pausedRemaining;

  Map<String, Object?> toJson() => {
    'timer_id': timerId,
    'started_at': startedAt?.toUtc().toIso8601String(),
    'paused_remaining': pausedRemaining,
  };

  factory SavedTimer.fromJson(Map<String, Object?> json) => SavedTimer(
    timerId: json['timer_id']! as String,
    startedAt: json['started_at'] == null ? null : DateTime.parse(json['started_at']! as String),
    pausedRemaining: json['paused_remaining'] as int?,
  );
}

/// Where the cook is in a recipe: the current step and the timers.
class CookingProgress {
  const CookingProgress({this.currentStepId, this.timers = const [], required this.updatedAt});
  final String? currentStepId;
  final List<SavedTimer> timers;
  final DateTime updatedAt;

  bool get isEmpty => currentStepId == null && timers.isEmpty;

  Map<String, Object?> toJson() => {
    'current_step_id': currentStepId,
    'timers': [for (final t in timers) t.toJson()],
  };

  factory CookingProgress.fromJson(Map<String, Object?> json, DateTime updatedAt) =>
      CookingProgress(
        currentStepId: json['current_step_id'] as String?,
        timers: [
          for (final t in (json['timers'] as List?) ?? const [])
            SavedTimer.fromJson((t as Map).cast<String, Object?>()),
        ],
        updatedAt: updatedAt,
      );
}

/// The server side of cooking progress.
abstract class CookingSessionRemote {
  /// Null when there is none.
  Future<CookingProgress?> get(String recipeId);
  Future<void> put(String recipeId, CookingProgress progress);
  Future<void> delete(String recipeId);
}

class ApiCookingSessionRemote implements CookingSessionRemote {
  ApiCookingSessionRemote(this._api);
  final api.CrispaiApi _api;

  @override
  Future<CookingProgress?> get(String recipeId) async {
    try {
      final s = (await _api.getCookingApi().cookingSessionsGet(recipeId: recipeId)).data!;
      return CookingProgress(
        currentStepId: s.currentStepId,
        timers: [
          for (final t in s.timers)
            SavedTimer(
              timerId: t.timerId,
              startedAt: t.startedAt,
              pausedRemaining: t.pausedRemaining,
            ),
        ],
        updatedAt: s.updatedAt,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  // `servings` is anyOf(number, string) in the schema, which the generated builder cannot
  // express, so the body is sent as JSON. Servings and checked ingredients are not tracked yet.
  @override
  Future<void> put(String recipeId, CookingProgress progress) =>
      _api.dio.put<Object?>('/v1/cooking-sessions/$recipeId', data: progress.toJson());

  @override
  Future<void> delete(String recipeId) =>
      _api.getCookingApi().cookingSessionsDelete(recipeId: recipeId);
}

final cookingSessionRemoteProvider = Provider<CookingSessionRemote>(
  (ref) => ApiCookingSessionRemote(ref.watch(apiProvider)),
);

final cookingProgressStoreProvider = Provider<CookingProgressStore>(
  (ref) => CookingProgressStore(
    ref.watch(localDatabaseProvider),
    ref.watch(cookingSessionRemoteProvider),
    () => ref.read(sessionProvider).value?.id,
  ),
);

/// Cooking progress on the device first, mirrored to the server when signed in, so cooking
/// resumes offline on this device and online on any device.
class CookingProgressStore {
  CookingProgressStore(this._db, this._remote, this._ownerId, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final LocalDatabase _db;
  final CookingSessionRemote _remote;
  final String? Function() _ownerId;
  final DateTime Function() _now;

  /// Signed-out progress is kept on the device under this owner.
  static const _guest = '';

  String get _owner => _ownerId() ?? _guest;

  /// Progress is also kept on the server for a signed-in user, except in a recipe from the
  /// user's own book, which the server does not know.
  bool _synced(String recipeId) => _ownerId() != null && !isBookRecipeId(recipeId);

  /// The newer of the device copy and the server copy.
  Future<CookingProgress?> load(String recipeId) async {
    final row = await (_db.select(
      _db.cookingProgressEntries,
    )..where((r) => r.ownerId.equals(_owner) & r.recipeId.equals(recipeId))).getSingleOrNull();
    final local = row == null
        ? null
        : CookingProgress.fromJson(
            (jsonDecode(row.progress) as Map).cast<String, Object?>(),
            row.updatedAt,
          );
    if (!_synced(recipeId)) return local;
    CookingProgress? remote;
    try {
      remote = await _remote.get(recipeId);
    } catch (_) {
      return local; // offline
    }
    if (remote == null) return local;
    if (local == null || remote.updatedAt.isAfter(local.updatedAt)) return remote;
    return local;
  }

  Future<void> save(String recipeId, CookingProgress progress) async {
    final stamped = CookingProgress(
      currentStepId: progress.currentStepId,
      timers: progress.timers,
      updatedAt: _now(),
    );
    await _db
        .into(_db.cookingProgressEntries)
        .insertOnConflictUpdate(
          CookingProgressEntriesCompanion.insert(
            ownerId: _owner,
            recipeId: recipeId,
            progress: jsonEncode(stamped.toJson()),
            updatedAt: stamped.updatedAt,
          ),
        );
    if (!_synced(recipeId)) return;
    try {
      await _remote.put(recipeId, stamped);
    } catch (_) {
      // Offline: the device copy is enough here; the next save sends the full state again.
    }
  }

  Future<void> clear(String recipeId) async {
    await (_db.delete(
      _db.cookingProgressEntries,
    )..where((r) => r.ownerId.equals(_owner) & r.recipeId.equals(recipeId))).go();
    if (!_synced(recipeId)) return;
    try {
      await _remote.delete(recipeId);
    } catch (_) {
      // A stale server copy only offers to resume; the device copy is gone.
    }
  }
}
