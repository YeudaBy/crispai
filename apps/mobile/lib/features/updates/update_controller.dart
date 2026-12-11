import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_updates.dart';
import 'update_policy.dart';

@immutable
class UpdateState {
  const UpdateState(this.status, {this.progress, this.prompt = 0});

  final InstallStatus status;

  /// Goes up each time a check finds the downloaded update still waiting, so listeners can
  /// show the install prompt again after it was dismissed.
  final int prompt;

  /// 0-1 while a flexible update downloads.
  final double? progress;

  bool get readyToInstall => status == InstallStatus.downloaded;
}

/// Asks Google Play for updates when the app starts and each time it comes back to the
/// foreground, then runs the flow [decideUpdate] picks.
class UpdateController extends Notifier<UpdateState> {
  StreamSubscription<InstallState>? _states;
  bool _checking = false;

  /// We offer a new update at most once per launch; Play's own dialog is enough of a nudge.
  bool _offeredThisLaunch = false;

  /// For tests.
  @visibleForTesting
  DateTime Function() now = DateTime.now;

  @override
  UpdateState build() {
    ref.onDispose(() => _states?.cancel());
    return const UpdateState(InstallStatus.unknown);
  }

  AppUpdates get _updates => ref.read(appUpdatesProvider);

  Future<void> check() async {
    if (_checking) return;
    _checking = true;
    try {
      final info = await _updates.check();
      if (info == null || !ref.mounted) return;
      switch (decideUpdate(info, now: now())) {
        case UpdateAction.none:
          return;
        case UpdateAction.promptInstall:
          state = UpdateState(InstallStatus.downloaded, prompt: state.prompt + 1);
        case UpdateAction.followDownload:
          _follow();
          state = UpdateState(info.installStatus);
        case UpdateAction.resumeImmediate:
          await _updates.start(UpdateType.immediate);
        case UpdateAction.startImmediate:
          if (_offeredThisLaunch) return;
          _offeredThisLaunch = true;
          await _updates.start(UpdateType.immediate);
        case UpdateAction.startFlexible:
          if (_offeredThisLaunch) return;
          _offeredThisLaunch = true;
          _follow();
          await _updates.start(UpdateType.flexible);
      }
    } finally {
      _checking = false;
    }
  }

  /// Installs the downloaded update. Android closes and reopens the app.
  Future<void> install() => _updates.complete();

  void _follow() {
    _states ??= _updates.states.listen((s) {
      if (!ref.mounted) return;
      state = UpdateState(s.status, progress: s.progress);
    });
  }
}

final updateControllerProvider = NotifierProvider<UpdateController, UpdateState>(
  UpdateController.new,
);
