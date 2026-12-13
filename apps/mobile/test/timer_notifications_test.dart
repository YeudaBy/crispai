import 'package:crispai/core/timer_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a timer keeps the same notification id on every run, and ids differ', () {
    expect(notificationId('s1:t1'), notificationId('s1:t1'));
    expect(notificationId('s1:t1'), isNot(notificationId('s2:t1')));
    expect(notificationId('s1:t1'), greaterThanOrEqualTo(0));
  });
}
