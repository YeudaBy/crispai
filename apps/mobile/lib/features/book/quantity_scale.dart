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

/// Plain decimals, the way the server writes them: "1.5", "0.5", "0.33" for a third,
/// "0.125" (eighths keep three places).
String formatQuantity(double value) {
  final eighths = value * 8;
  final places = (eighths - eighths.roundToDouble()).abs() < 1e-9 ? 3 : 2;
  final text = value.toStringAsFixed(places);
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
