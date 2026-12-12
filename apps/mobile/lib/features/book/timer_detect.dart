/// Finds durations in step text, on the device, so a recipe written offline still gets tappable
/// timers in chef mode. A Dart port of the API's `timer_parser.py`, kept to what people write:
///
///     "לאפות 25-30 דקות"      -> 25 min (ranges start at the lower bound)
///     "לבשל כשעה וחצי"         -> 90 min
///     "simmer 1 hr 15 min"     -> 75 min
///     "שעתיים במקרר"           -> 120 min
library;

const maxTimerSeconds = 48 * 3600;

class DetectedTimer {
  const DetectedTimer(this.seconds, this.text);
  final int seconds;

  /// The words the duration was read from ("כ-20 דקות").
  final String text;
}

const _unitSeconds = <String, int>{
  's': 1, 'sec': 1, 'secs': 1, 'second': 1, 'seconds': 1, //
  'שניה': 1, 'שנייה': 1, 'שניות': 1,
  'm': 60, 'min': 60, 'mins': 60, 'minute': 60, 'minutes': 60, //
  'דקה': 60, 'דקות': 60, "דק'": 60, 'דק׳': 60, 'דק': 60,
  'h': 3600, 'hr': 3600, 'hrs': 3600, 'hour': 3600, 'hours': 3600, //
  'שעה': 3600, 'שעות': 3600,
};

const _selfCounted = <String, int>{'שעתיים': 2 * 3600, 'דקותיים': 2 * 60, 'יומיים': 2 * 86400};

/// Units that mean "one" with no number in front ("an hour", "שעה").
const _bareSingular = {'hour', 'minute', 'second', 'שעה', 'דקה', 'שניה', 'שנייה'};

const _addends = <String, double>{'וחצי': 0.5, 'ורבע': 0.25};

const _words = <String, double>{
  'half': 0.5, 'one': 1, 'two': 2, 'three': 3, 'four': 4, 'five': 5, 'ten': 10, //
  'fifteen': 15, 'twenty': 20, 'thirty': 30, 'forty': 40, 'fifty': 50, 'an': 1, 'a': 1,
  'חצי': 0.5, 'רבע': 0.25, 'אחת': 1, 'שתי': 2, 'שתיים': 2, 'שלוש': 3, 'ארבע': 4, //
  'חמש': 5, 'שש': 6, 'שבע': 7, 'שמונה': 8, 'תשע': 9, 'עשר': 10, 'עשרים': 20, 'שלושים': 30,
  'ארבעים': 40,
};

const _unicodeFractions = <String, double>{'½': 0.5, '¼': 0.25, '¾': 0.75, '⅓': 1 / 3, '⅔': 2 / 3};

String _alt(Iterable<String> options) =>
    (options.toList()..sort((a, b) => b.length.compareTo(a.length))).map(RegExp.escape).join('|');

const _num = r'\d+\s*/\s*\d+|\d+(?:[.,]\d+)?(?:\s*[½¼¾⅓⅔])?|[½¼¾⅓⅔]';

final _component = RegExp(
  '(?<![\\p{L}\\d])'
  '(?:(?:about|approx\\.?|around|כ-?|כ־|בערך|עוד)\\s*)?'
  '(?:'
  '(?<self>${_alt(_selfCounted.keys)})'
  '|(?:'
  '(?:(?<num>$_num)(?:\\s*(?:-|–|—|to|עד)\\s*(?<max>$_num))?|(?<word>${_alt(_words.keys)})(?:\\s+an?)?)?'
  '\\s*-?\\s*'
  '(?<unit>${_alt(_unitSeconds.keys)})(?![\\p{L}\'׳])'
  ')'
  ')'
  '(?:\\s+(?<add>${_alt(_addends.keys)}))?',
  caseSensitive: false,
  unicode: true,
);

final _joiner = RegExp(r'\s*(?:,|and|ו)?\s*-?\s*', caseSensitive: false);

double? parseNumber(String text) {
  final s = text.replaceAll(' ', '').replaceAll(',', '.');
  if (s.isEmpty) return null;
  final fraction = RegExp(r'^(\d+)/(\d+)$').firstMatch(s);
  if (fraction != null) {
    final d = int.parse(fraction[2]!);
    return d == 0 ? null : int.parse(fraction[1]!) / d;
  }
  final last = s.substring(s.length - 1);
  final uni = _unicodeFractions[last];
  if (uni != null) {
    final whole = s.length == 1 ? 0.0 : double.tryParse(s.substring(0, s.length - 1));
    return whole == null ? null : whole + uni;
  }
  return double.tryParse(s);
}

double? _seconds(RegExpMatch m) {
  final self = m.namedGroup('self');
  if (self != null) return _selfCounted[self]!.toDouble();
  final unit = m.namedGroup('unit');
  if (unit == null) return null;
  final unitSeconds = _unitSeconds[unit] ?? _unitSeconds[unit.toLowerCase()];
  if (unitSeconds == null) return null;
  final num = m.namedGroup('num');
  final word = m.namedGroup('word');
  // One-letter units need a written number ("5 m"), never a bare word.
  if (unit.length == 1 && num == null) return null;
  double? amount;
  if (num != null) {
    amount = parseNumber(num);
  } else if (word != null) {
    amount = _words[word.toLowerCase()];
  } else if (_bareSingular.contains(unit.toLowerCase())) {
    amount = 1;
  }
  if (amount == null) return null;
  final add = _addends[m.namedGroup('add')] ?? 0;
  return (amount + add) * unitSeconds;
}

/// Every duration in [text], in order.
List<DetectedTimer> detectTimers(String text) {
  final found = <DetectedTimer>[];
  var pos = 0;
  while (pos <= text.length) {
    final m = _component.allMatches(text, pos).firstOrNull;
    if (m == null) break;
    final start = m.start;
    var end = m.end;
    var seconds = m.group(0)!.trim().isEmpty ? null : _seconds(m);
    if (seconds == null) {
      pos = end > start ? end : start + 1;
      continue;
    }
    final ranged = m.namedGroup('max') != null;
    // "1 hour 30 minutes", "שעה ו-20 דקות": larger unit first, then smaller ones.
    while (!ranged) {
      final joiner = _joiner.matchAsPrefix(text, end);
      final from = joiner?.end ?? end;
      final next = _component.matchAsPrefix(text, from) as RegExpMatch?;
      if (next == null || next.group(0)!.trim().isEmpty || next.namedGroup('max') != null) break;
      final extra = _seconds(next);
      if (extra == null || extra >= seconds!) break;
      seconds += extra;
      end = next.end;
    }
    final whole = seconds!.round();
    if (whole > 0 && whole <= maxTimerSeconds) {
      found.add(DetectedTimer(whole, text.substring(start, end).trim()));
    }
    pos = end > start ? end : start + 1;
  }
  return found;
}
