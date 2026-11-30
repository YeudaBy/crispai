import 'package:crispai/features/cooking/timers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime(2026, 12, 1, 8);

  test('counts down from its start time', () {
    final timer = CookingTimer.start('a', 'Bake', const Duration(minutes: 25), t0);
    expect(timer.remaining(t0.add(const Duration(minutes: 5))), const Duration(minutes: 20));
    expect(timer.isDone(t0.add(const Duration(minutes: 30))), isTrue);
    expect(timer.remaining(t0.add(const Duration(hours: 1))), Duration.zero);
  });

  test('pause keeps the remaining time; resume continues from it', () {
    var timer = CookingTimer.start('a', 'Rest', const Duration(minutes: 10), t0);
    timer = timer.pause(t0.add(const Duration(minutes: 4)));
    expect(timer.isRunning, isFalse);
    expect(timer.remaining(t0.add(const Duration(hours: 2))), const Duration(minutes: 6));
    final later = t0.add(const Duration(hours: 2));
    timer = timer.resume(later);
    expect(timer.remaining(later.add(const Duration(minutes: 1))), const Duration(minutes: 5));
  });

  test('adds a minute while running or paused', () {
    final running = CookingTimer.start('a', 'x', const Duration(minutes: 1), t0);
    expect(running.addMinute(t0).remaining(t0), const Duration(minutes: 2));
    final paused = running.pause(t0).addMinute(t0);
    expect(paused.isRunning, isFalse);
    expect(paused.remaining(t0.add(const Duration(hours: 1))), const Duration(minutes: 2));
  });

  test('formats clocks and chips', () {
    expect(formatClock(const Duration(minutes: 4, seconds: 5)), '4:05');
    expect(formatClock(const Duration(hours: 1, minutes: 2, seconds: 3)), '1:02:03');
    expect(formatShort(45), '45 שנ׳');
    expect(formatShort(1500), '25 דק׳');
    expect(formatShort(5400), '1:30 ש׳');
    expect(formatShort(7200), '2 ש׳');
  });
}
