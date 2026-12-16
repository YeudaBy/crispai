import 'package:material_ui/material_ui.dart';

import '../../app/app_icon.dart';
import '../../app/feedback.dart';
import '../../app/motion.dart';
import '../../app/palette.dart';

/// One quiet icon per recipe category (by slug), the same set as the website's category row.
const categoryIcons = <String, TablerIcon>{
  'breakfast': TablerIcon.breakfast,
  'main': TablerIcon.meat,
  'soup': TablerIcon.soup,
  'salad': TablerIcon.salad,
  'side': TablerIcon.bowl,
  'baking': TablerIcon.bread,
  'dessert': TablerIcon.cake,
  'snack': TablerIcon.cookie,
  'drink': TablerIcon.drink,
  'sauce': TablerIcon.bottle,
};

/// Each category's own color, the same set as the website (features/discover/category-hue.ts).
/// A tile mixes it into the surface for its background and into the ink for its icon, so one
/// value suits light and dark; a picked tile is filled with it.
const categoryHues = <String, Color>{
  'breakfast': Color(0xFFB8800F),
  'main': Color(0xFFB5381F),
  'soup': Color(0xFFC4622D),
  'salad': Color(0xFF5E7F2E),
  'baking': Color(0xFFA9772E),
  'dessert': Color(0xFFB2456E),
  'side': Color(0xFF7D7A2A),
  'snack': Color(0xFF8A5A9E),
  'sauce': Color(0xFFC0392B),
  'drink': Color(0xFF2F7F86),
};
const _allHue = Color(0xFFB5381F);
const _fallbackHue = Color(0xFF8A6A4A);

Color categoryHue(String? slug) => slug == null ? _allHue : categoryHues[slug] ?? _fallbackHue;

/// Categories as a row of icon tiles that scrolls sideways, like the category row in food
/// ordering apps and on the website. The first tile is "all categories" (no filter). One tile is
/// chosen at a time; screen readers hear them as a group of selectable items.
class CategoryRow extends StatelessWidget {
  const CategoryRow({
    super.key,
    required this.options,
    required this.value,
    required this.anyLabel,
    required this.onChanged,
    this.bleed = 0,
    this.round = false,
  });

  /// Softer, rounder corners, as on home; the filter sheet keeps tighter ones.
  final bool round;

  /// (slug, label) pairs, in the order the API gives them.
  final List<(String, String)> options;
  final String? value;
  final String anyLabel;
  final ValueChanged<String?> onChanged;

  /// How far the row runs past its box on each side (the page's side padding), so tiles
  /// scroll to the screen edges while the first one still lines up with the content around it.
  final double bleed;

  @override
  Widget build(BuildContext context) {
    final tiles = <(String?, String, TablerIcon)>[
      (null, anyLabel, TablerIcon.allCategories),
      for (final (slug, label) in options) (slug, label, categoryIcons[slug] ?? TablerIcon.chefHat),
    ];
    // Two lines of label at the phone's text size under the 56 px tile, and 2 px for the
    // rounding of large text.
    final height = 56 + 6 + 8 + 2 * MediaQuery.textScalerOf(context).scale(12) * 1.2 + 2;
    final row = ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: bleed),
      itemCount: tiles.length,
      separatorBuilder: (_, _) => const SizedBox(width: 4),
      itemBuilder: (context, i) {
        final (slug, label, icon) = tiles[i];
        return _Tile(
          hue: categoryHue(slug),
          label: label,
          icon: icon,
          selected: slug == value,
          round: round,
          onTap: () {
            if (slug == value) return;
            AppFeedback.tick();
            onChanged(slug);
          },
        );
      },
    );
    return SizedBox(
      height: height,
      child: bleed == 0
          ? row
          : LayoutBuilder(
              builder: (context, box) => OverflowBox(
                minWidth: box.maxWidth + 2 * bleed,
                maxWidth: box.maxWidth + 2 * bleed,
                child: row,
              ),
            ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.hue,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.round = false,
  });

  final Color hue;
  final String label;
  final TablerIcon icon;
  final bool selected;
  final bool round;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    final duration = Motion.of(context);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: 76,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                // The picked tile grows a little; with reduced motion it only changes colour.
                AnimatedScale(
                  scale: selected && !Motion.reduced(context) ? 1.06 : 1,
                  duration: duration,
                  curve: Motion.curve,
                  child: AnimatedContainer(
                    duration: duration,
                    curve: Motion.curve,
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? hue : Color.lerp(p.surface, hue, 0.14),
                      borderRadius: BorderRadius.circular(round ? 22 : 18),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: hue.withValues(alpha: 0.35),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: AppIcon(
                      icon,
                      size: 26,
                      color: selected ? Colors.white : Color.lerp(p.ink, hue, 0.72),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Heebo',
                    fontSize: 12,
                    height: 1.2,
                    fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                    color: selected ? p.ink : p.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
