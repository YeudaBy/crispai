import '../l10n/generated/app_localizations.dart';

/// A recipe time as people say it: under an hour in minutes, from an hour up in hours and
/// minutes ("שעה ו־30 דק׳"), never "90 דק׳".
String formatMinutes(AppLocalizations t, int minutes) {
  if (minutes < 60) return t.minutes(minutes);
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  final h = t.hours(hours);
  return rest == 0 ? h : t.hoursAndMinutes(h, rest);
}
