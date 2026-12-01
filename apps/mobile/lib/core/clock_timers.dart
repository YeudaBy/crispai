import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Hands a cooking timer to the phone's own Clock app (Android), so it rings with the system
/// alarm sound even if CrispAI is closed or the phone is locked. The in-app timer still shows
/// the countdown.
abstract class ClockTimers {
  /// True when the system Clock app took the timer.
  Future<bool> start(Duration duration, String label);
}

class AndroidClockTimers implements ClockTimers {
  static const _channel = MethodChannel('app.crispai/clock');

  @override
  Future<bool> start(Duration duration, String label) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _channel.invokeMethod<bool>('setTimer', {
            'seconds': duration.inSeconds,
            'label': label,
          }) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}

final clockTimersProvider = Provider<ClockTimers>((ref) => AndroidClockTimers());
