/// Cooking timers stored as `started_at + duration`, never as a ticking counter, so they stay
/// correct if the app is paused or the device sleeps.
class CookingTimer {
  const CookingTimer({
    required this.id,
    required this.label,
    required this.duration,
    this.startedAt,
    this.pausedRemaining,
  });

  final String id;
  final String label;
  final Duration duration;

  /// When it last started running (null while paused).
  final DateTime? startedAt;

  /// Time left when paused. Null means "not paused" (or never started).
  final Duration? pausedRemaining;

  factory CookingTimer.start(String id, String label, Duration duration, DateTime now) =>
      CookingTimer(id: id, label: label, duration: duration, startedAt: now);

  bool get isRunning => startedAt != null;

  Duration remaining(DateTime now) {
    if (startedAt == null) return pausedRemaining ?? duration;
    final left = (pausedRemaining ?? duration) - now.difference(startedAt!);
    return left.isNegative ? Duration.zero : left;
  }

  bool isDone(DateTime now) => remaining(now) == Duration.zero;

  CookingTimer pause(DateTime now) =>
      CookingTimer(id: id, label: label, duration: duration, pausedRemaining: remaining(now));

  CookingTimer resume(DateTime now) => CookingTimer(
    id: id,
    label: label,
    duration: duration,
    startedAt: now,
    pausedRemaining: pausedRemaining,
  );

  CookingTimer addMinute(DateTime now) {
    final left = remaining(now) + const Duration(minutes: 1);
    return CookingTimer(
      id: id,
      label: label,
      duration: duration,
      startedAt: isRunning ? now : null,
      pausedRemaining: left,
    );
  }
}

/// "4:05" or "1:02:03".
String formatClock(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60).toString().padLeft(h > 0 ? 2 : 1, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:$m:$s' : '$m:$s';
}

/// Short human duration for chips: "25 דק׳", "1:30 ש׳", "45 שנ׳".
String formatShort(int seconds) {
  if (seconds < 60) return '$seconds שנ׳';
  if (seconds < 3600) return '${(seconds / 60).round()} דק׳';
  final h = seconds ~/ 3600;
  final m = ((seconds % 3600) / 60).round();
  return m == 0 ? '$h ש׳' : '$h:${m.toString().padLeft(2, '0')} ש׳';
}
