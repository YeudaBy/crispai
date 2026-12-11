import 'package:crispai/app/durations.dart';
import 'package:crispai/l10n/generated/app_localizations_he.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t = AppLocalizationsHe();

  test('under an hour stays in minutes', () {
    expect(formatMinutes(t, 45), '45 דק׳');
  });

  test('an hour and more reads as hours and minutes', () {
    expect(formatMinutes(t, 60), 'שעה');
    expect(formatMinutes(t, 90), 'שעה ו־30 דק׳');
    expect(formatMinutes(t, 120), 'שעתיים');
    expect(formatMinutes(t, 135), 'שעתיים ו־15 דק׳');
    expect(formatMinutes(t, 180), '3 שעות');
  });

  test('filter chips say "up to" with the same wording', () {
    expect(t.upTo(formatMinutes(t, 120)), 'עד שעתיים');
  });
}
