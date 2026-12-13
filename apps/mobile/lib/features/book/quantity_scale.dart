import 'timer_detect.dart' show parseNumber;

/// Scales the quantity at the start of an ingredient line ("2-3 כוסות קמח", "1½ cups",
/// "חצי כוס סוכר") for recipes kept only on the device, where the server cannot scale them.
/// A line with no leading quantity ("מלח לפי הטעם") stays as written.

const _words = <String, double>{'חצי': 0.5, 'רבע': 0.25, 'half': 0.5};

const _number = r'\d+\s+\d+\s*/\s*\d+|\d+\s*/\s*\d+|\d+(?:[.,]\d+)?(?:\s*[½¼¾⅓⅔])?|[½¼¾⅓⅔]';
final _leading = RegExp(
  '^(?<lead>\\s*(?:[-•*]\\s*)?)'
  '(?:(?<num>$_number)(?:(?<dash>\\s*(?:-|–|עד|to)\\s*)(?<max>$_number))?'
  '|(?<word>${_words.keys.join('|')})(?=\\s))',
  unicode: true,
);

double? _amount(String text) {
  final mixed = RegExp(r'^(\d+)\s+(\d+\s*/\s*\d+)$').firstMatch(text.trim());
  if (mixed != null) {
    final part = parseNumber(mixed[2]!);
    return part == null ? null : int.parse(mixed[1]!) + part;
  }
  return parseNumber(text);
}

/// The way the server writes amounts: halves keep their glyph, everything else is a decimal.
/// "½", "1½", "0.25", "0.3" for a third (thirds get one place), "0.13" for an eighth.
String formatQuantity(double value) {
  final whole = value.truncate();
  final rest = value - whole;
  if ((rest - 0.5).abs() < 0.005) return whole == 0 ? '½' : '$whole½';
  final third = [1 / 3, 2 / 3].any((t) => (rest - t).abs() < 0.01);
  final factor = third ? 10 : 100;
  final rounded = (value * factor + 1e-9).round() / factor;
  final text = rounded.toStringAsFixed(third ? 1 : 2);
  return text.contains('.') ? text.replaceFirst(RegExp(r'\.?0+$'), '') : text;
}

String scaleIngredientLine(String line, double factor) {
  if ((factor - 1).abs() < 1e-9) return line;
  final m = _leading.firstMatch(line);
  if (m == null) return line;
  final lead = m.namedGroup('lead') ?? '';
  final word = m.namedGroup('word');
  final low = word != null ? _words[word] : _amount(m.namedGroup('num')!);
  if (low == null) return line;
  final max = m.namedGroup('max');
  final high = max == null ? null : _amount(max);
  final scaled = high == null
      ? formatQuantity(low * factor)
      : '${formatQuantity(low * factor)}${m.namedGroup('dash')}${formatQuantity(high * factor)}';
  return '$lead$scaled${line.substring(m.end)}';
}
