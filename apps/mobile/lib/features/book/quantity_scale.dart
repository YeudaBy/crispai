import 'timer_detect.dart' show parseNumber;

/// Scales the quantity at the start of an ingredient line ("2-3 כוסות קמח", "1½ cups",
/// "חצי כוס סוכר") for recipes kept only on the device, where the server cannot scale them.
/// A line with no leading quantity ("מלח לפי הטעם") stays as written.

final _fractions = <double, String>{0.25: '¼', 0.5: '½', 0.75: '¾', 1 / 3: '⅓', 2 / 3: '⅔'};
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

/// "1.5" → "1½", "0.333" → "⅓", "2.4" → "2.4".
String formatQuantity(double value) {
  final whole = value.floor();
  final rest = value - whole;
  if (rest < 0.02) return '$whole';
  if (rest > 0.98) return '${whole + 1}';
  for (final MapEntry(key: f, value: glyph) in _fractions.entries) {
    if ((rest - f).abs() < 0.02) return whole == 0 ? glyph : '$whole$glyph';
  }
  final rounded = value >= 10 ? value.toStringAsFixed(0) : value.toStringAsFixed(2);
  return rounded.contains('.') ? rounded.replaceFirst(RegExp(r'\.?0+$'), '') : rounded;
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
