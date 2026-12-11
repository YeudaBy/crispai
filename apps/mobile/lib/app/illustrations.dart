import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'palette.dart';

/// The drawn line illustrations from the brand set (the same drawings as the website's empty
/// states): thin ink lines with one accent detail, drawn in the theme's colours so they work on
/// the light and the dark page. Decorative: the text next to them says what they mean.
enum Illustration {
  /// A serving dish with its lid lifted and steam rising: "nothing here yet", chef's tips.
  cloche(
    ink: [
      'M20 101H140',
      'M30 96a50 5 0 1 0 100 0a50 5 0 1 0 -100 0',
      '<g transform="translate(2 8) rotate(20 126 86)">',
      'M38 86C38 60 57 46 80 46C103 46 122 60 122 86',
      'M34 86H126',
      'M76 46V43Q76 40 80 40Q84 40 84 43V46',
      'M49 74C51 63 58 56 67 52.5',
      '</g>',
    ],
    accent: ['M48 91C45 86 51 83 48 78', 'M61 90C58 84 64 81 61 75', 'M74 91C71 86 77 83 74 79'],
  ),

  /// An open recipe book with a heart and a ribbon: saved recipes, collections.
  book(
    ink: [
      'M80 52C68 46 50 45 34 49V97C50 93 68 94 80 100Z',
      'M80 52C92 46 110 45 126 49V97C110 93 92 94 80 100Z',
      'M34 51.5L30 53V101C48 97 66 98 80 104C94 98 112 97 130 101V53L126 51.5',
      'M80 52V100',
      'M88 60Q100 57 112 57.5',
      'M88 67Q100 64 112 64.5',
      'M88 74Q97 72 104 72',
      'M44 86Q58 83 72 87',
    ],
    accent: [
      'M57 79C50 74 46 70 46 66C46 62 50 60 53 61C55 61.5 56.5 63 57 64.5C57.5 63 59 61.5 61 61C64 60 68 62 68 66C68 70 64 74 57 79Z',
      'M115 47.3V108L117.2 105.4L119.4 108V47.6',
    ],
  );

  const Illustration({required this.ink, required this.accent});

  /// Path data, or raw `<g>` tags that wrap the paths after them.
  final List<String> ink;
  final List<String> accent;

  /// The drawing as SVG in the given colours, on a 160 × 120 canvas.
  String svg({required Color ink, required Color accent, double stroke = 2}) {
    String hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    String paths(List<String> items) =>
        items.map((d) => d.startsWith('<') ? d : '<path d="$d"/>').join();
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 160 120" fill="none" '
        'stroke-linecap="round" stroke-linejoin="round" stroke-width="$stroke">'
        '<g stroke="${hex(ink)}">${paths(this.ink)}</g>'
        '<g stroke="${hex(accent)}">${paths(this.accent)}</g></svg>';
  }
}

/// Draws an [Illustration] in the current theme.
class IllustrationView extends StatelessWidget {
  const IllustrationView(this.illustration, {super.key, this.width = 160});

  final Illustration illustration;
  final double width;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    return ExcludeSemantics(
      child: SvgPicture.string(
        illustration.svg(ink: p.inkSoft, accent: p.accent, stroke: 2 * 160 / width),
        width: width,
        height: width * 120 / 160,
      ),
    );
  }
}
