import '../editor/draft.dart';

/// Shared text longer than this is cut, so a whole web page pasted into the share sheet can't
/// stall the editor.
const sharedTextLimit = 20000;

enum _Part { header, ingredients, steps, tips }

/// Turns text shared into the app from another app (a message, a note, a web page) into a new
/// book recipe. Lines under an "ingredients" heading become ingredients, lines under a
/// "preparation" heading become steps, and the lines above them the title and description.
/// Text with no headings is kept whole in the description, for the person to sort out in the
/// editor: guessing which line is an ingredient would put things in the wrong place.
///
/// [subject] is what the sending app called it (a page title, an email subject).
DraftForm sharedRecipeForm({String? subject, String? text}) {
  var body = (text ?? '').replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  if (body.length > sharedTextLimit) body = body.substring(0, sharedTextLimit);
  final title = _oneLine(subject ?? '');

  final parts = <_Part, List<String>>{for (final p in _Part.values) p: []};
  var part = _Part.header;
  var sawHeading = false;
  for (final raw in body.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final heading = _headingOf(line);
    if (heading != null) {
      part = heading;
      sawHeading = true;
      continue;
    }
    parts[part]!.add(line);
  }

  final header = parts[_Part.header]!;
  var recipeTitle = title;
  if (recipeTitle.isEmpty && header.isNotEmpty) {
    // A short first line reads as the name; a long one is the start of the text.
    final first = header.first;
    if (first.length <= 80 && (header.length > 1 || sawHeading || !_isLink(first))) {
      recipeTitle = _unmark(first);
      header.removeAt(0);
    }
  }

  return DraftForm(
    title: recipeTitle,
    language: _languageOf('$recipeTitle\n$body'),
    description: header.join('\n'),
    ingredients: parts[_Part.ingredients]!.map(_unbullet).join('\n'),
    steps: _steps(parts[_Part.steps]!).join('\n'),
    tips: parts[_Part.tips]!.map(_unbullet).join('\n'),
  );
}

const _headings = <_Part, Set<String>>{
  _Part.ingredients: {
    'מצרכים',
    'המצרכים',
    'רכיבים',
    'הרכיבים',
    'מרכיבים',
    'המרכיבים',
    'חומרים',
    'החומרים',
    'ingredients',
  },
  _Part.steps: {
    'אופן הכנה',
    'אופן ההכנה',
    'הוראות הכנה',
    'הוראות',
    'הכנה',
    'ההכנה',
    'שלבי הכנה',
    'שלבי ההכנה',
    'דרך ההכנה',
    'instructions',
    'directions',
    'method',
    'preparation',
    'steps',
  },
  _Part.tips: {'טיפים', 'טיפ', 'הערות', 'tips', 'notes'},
};

/// The part a heading line starts, or null for any other line. A heading may carry a
/// parenthetical ("Ingredients (for 4)") and markdown or a colon around it.
_Part? _headingOf(String line) {
  var text = _unmark(line).toLowerCase();
  if (text.endsWith(':')) text = text.substring(0, text.length - 1).trim();
  final paren = text.indexOf('(');
  if (paren > 0) text = text.substring(0, paren).trim();
  if (text.isEmpty || text.length > 30) return null;
  for (final entry in _headings.entries) {
    if (entry.value.contains(text)) return entry.key;
  }
  return null;
}

/// Without markdown emphasis or heading marks around it.
String _unmark(String line) =>
    line.replaceAll(RegExp(r'^[#*_\s]+'), '').replaceAll(RegExp(r'[*_\s]+$'), '');

final _bullet = RegExp(r'^(?:[-•*–·▪◦○●]+|\d{1,2}[.)])\s+');
final _numbered = RegExp(
  r'^(?:\d{1,2}[.)]|שלב\s+\d{1,2}[.:)]?|step\s+\d{1,2}[.:)]?)\s+',
  caseSensitive: false,
);

String _unbullet(String line) => line.replaceFirst(_bullet, '');

/// One step per line. When the steps are numbered, a line without a number goes on with the
/// step above it, since that is how long steps wrap in messages.
List<String> _steps(List<String> lines) {
  final numbered = lines.any(_numbered.hasMatch);
  if (!numbered) return lines.map(_unbullet).toList();
  final steps = <String>[];
  for (final line in lines) {
    if (_numbered.hasMatch(line)) {
      steps.add(line.replaceFirst(_numbered, ''));
    } else if (steps.isEmpty || line.endsWith(':')) {
      steps.add(_unbullet(line));
    } else {
      steps[steps.length - 1] = '${steps.last} ${_unbullet(line)}';
    }
  }
  return steps;
}

String _oneLine(String text) => text.replaceAll(RegExp(r'\s+'), ' ').trim();

bool _isLink(String line) => RegExp(r'^https?://\S+$').hasMatch(line);

/// `he` when the text is mostly Hebrew, `en` when it is written in Latin letters. Links don't
/// count, since a Hebrew recipe often comes with an English address.
String _languageOf(String text) {
  final words = text.replaceAll(RegExp(r'https?://\S+'), ' ');
  final hebrew = RegExp(r'[א-ת]').allMatches(words).length;
  final latin = RegExp(r'[A-Za-z]').allMatches(words).length;
  if (hebrew == 0 && latin > 0) return 'en';
  return latin > hebrew * 3 ? 'en' : 'he';
}
