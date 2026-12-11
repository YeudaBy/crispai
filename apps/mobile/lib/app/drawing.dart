import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'drawings_data.dart';
import 'palette.dart';

export 'drawings_data.dart' show EmptyArt, kitchenAvatars;

/// One line of a drawing: SVG path data, sometimes moved by an SVG transform.
class DrawingPath {
  const DrawingPath(this.d, {this.transform});
  final String d;
  final String? transform;
}

/// A line drawing from the shared packages (packages/default-avatars, packages/empty-states):
/// ink lines, one accent detail and, for the avatars, filled dots for eyes.
class Drawing {
  const Drawing({
    required this.width,
    required this.height,
    required this.ink,
    required this.accent,
    this.dots = const [],
  });

  final double width;
  final double height;
  final List<DrawingPath> ink;
  final List<DrawingPath> accent;
  final List<DrawingPath> dots;

  /// The drawing as SVG in the given colours. [stroke] is in the drawing's own units.
  String svg({required Color ink, required Color accent, required double stroke}) {
    String hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    String paths(List<DrawingPath> items) => items
        .map(
          (p) => p.transform == null
              ? '<path d="${p.d}"/>'
              : '<path d="${p.d}" transform="${p.transform}"/>',
        )
        .join();
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 $width $height" fill="none" '
        'stroke-linecap="round" stroke-linejoin="round" stroke-width="$stroke">'
        '<g stroke="${hex(ink)}">${paths(this.ink)}</g>'
        '<g stroke="${hex(accent)}">${paths(this.accent)}</g>'
        '<g fill="${hex(ink)}" stroke="none">${paths(dots)}</g></svg>';
  }
}

/// Draws a [Drawing] in the theme's ink and accent with lines about 1.25 dp thick at any size,
/// as on the website. Decorative: the text beside it says what it means.
class DrawingView extends StatelessWidget {
  const DrawingView(this.drawing, {super.key, required this.width, this.lineWidth = 1.25});

  final Drawing drawing;
  final double width;
  final double lineWidth;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    final height = width * drawing.height / drawing.width;
    return ExcludeSemantics(
      child: SvgPicture.string(
        drawing.svg(ink: p.ink, accent: p.accent, stroke: lineWidth * drawing.width / width),
        width: width,
        height: height,
      ),
    );
  }
}

/// An empty-state picture at its usual size.
class EmptyArtView extends StatelessWidget {
  const EmptyArtView(this.art, {super.key, this.width = 160});

  final EmptyArt art;
  final double width;

  @override
  Widget build(BuildContext context) => DrawingView(art.drawing, width: width);
}
