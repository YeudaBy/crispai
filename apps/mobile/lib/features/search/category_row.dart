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

  /// Round tiles, as on home; the filter sheet keeps rounded squares.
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
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.round = false,
  });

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
                      color: selected ? p.accentSoft : p.surface2,
                      borderRadius: BorderRadius.circular(round ? 28 : 16),
                      border: Border.all(color: selected ? p.accent : Colors.transparent, width: 2),
                    ),
                    child: AppIcon(icon, size: 26, color: selected ? p.accent : p.inkSoft),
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
