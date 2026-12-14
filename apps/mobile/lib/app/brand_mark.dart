import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'palette.dart';

/// Crispi's logo mark: a chef hat with a spoon and a green leaf, the same drawing as the
/// website's (apps/web/src/components/brand-mark.tsx), in the theme's colours. The leaf is cut
/// out of the hat with [behind], the colour the mark sits on. Decorative.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 32, required this.behind});

  final double size;
  final Color behind;

  static const _hat =
      'M178 330L178 281.4A56 56 0 0 1 185.8 170A72 72 0 0 1 326.2 170A56 56 0 0 1 334 281.4L334 330Q334 344 320 344L192 344Q178 344 178 330Z';
  static const _spoon = [
    'M0 -74A28 38 0 1 1 0 2A28 38 0 1 1 0 -74Z',
    'M-10 -6C-9 30 -8 52 -7 70Q0 82 7 70C8 52 9 30 10 -6Z',
  ];
  static const _leaf = 'M0 0C-50 -30 -50 -92 0 -128C50 -92 50 -30 0 0Z';
  static const _rib = 'M0 -14C-6 -48 -5 -78 0 -98';

  static String _hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  /// The mark as SVG in the given colours.
  static String svg({required Color accent, required Color leaf, required Color behind}) {
    final a = _hex(accent), l = _hex(leaf), b = _hex(behind);
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="95 102 310 310">'
        '<g transform="translate(-8 14)">'
        '<path d="$_hat" fill="none" stroke="$a" stroke-width="30" stroke-linejoin="round"/>'
        '<g transform="translate(250 262) rotate(28)" fill="$a">'
        '${_spoon.map((d) => '<path d="$d"/>').join()}</g>'
        '<g transform="translate(312 384) rotate(40)">'
        '<path d="$_leaf" fill="$b" stroke="$b" stroke-width="22.5" stroke-linejoin="round"/>'
        '<path d="$_leaf" fill="$l"/>'
        '<path d="$_rib" fill="none" stroke="$b" stroke-width="9" stroke-linecap="round"/>'
        '</g></g></svg>';
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    return ExcludeSemantics(
      child: SvgPicture.string(
        svg(accent: p.accent, leaf: p.fresh, behind: behind),
        width: size,
        height: size,
      ),
    );
  }
}
