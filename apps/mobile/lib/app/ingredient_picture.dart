import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// A catalog ingredient's drawing on a light tile. The drawings are made for a light background,
/// so the tile stays light in dark mode too. Decorative: the ingredient's name is always next to
/// it, so it is hidden from screen readers.
class IngredientPicture extends StatelessWidget {
  const IngredientPicture({super.key, required this.url, this.size = 36});

  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.11),
        decoration: BoxDecoration(
          color: const Color(0xFFFBF4E6),
          borderRadius: BorderRadius.circular(size * 0.22),
          border: Border.all(color: const Color(0x14000000)),
        ),
        child: SvgPicture.network(
          url,
          width: size,
          height: size,
          placeholderBuilder: (_) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}
