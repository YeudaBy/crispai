import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Tabler icons (https://tabler.io/icons) with thin 1.5 strokes, the same set as the web.
/// The SVGs live in assets/icons (tool/sync_icons.sh). Never use emoji in the UI.
enum TablerIcon {
  home('home'),
  homeFilled('home-filled'),
  search('search'),
  bookmark('bookmark'),
  bookmarkFilled('bookmark-filled'),
  user('user'),
  userFilled('user-filled'),
  heart('heart'),
  heartFilled('heart-filled'),
  clock('clock'),
  chefHat('chef-hat'),
  soup('soup'),
  star('star'),
  starFilled('star-filled'),
  close('x'),
  plus('plus'),
  minus('minus'),
  play('player-play'),
  pause('player-pause'),
  alarmPlus('alarm-plus'),
  confetti('confetti'),
  logout('logout'),
  settings('settings'),
  share('share'),
  instagram('brand-instagram'),
  tiktok('brand-tiktok'),
  youtube('brand-youtube'),
  facebook('brand-facebook'),
  x('brand-x'),
  website('world'),
  link('link'),
  verified('rosette-discount-check'),
  check('circle-check'),
  filter('adjustments-horizontal'),
  sort('arrows-sort'),
  pantry('tools-kitchen-2'),
  pencil('pencil'),
  photo('photo'),
  video('video'),
  trash('trash'),
  notes('notes'),
  offline('cloud-off'),
  flag('flag'),
  more('dots-vertical'),
  block('ban'),
  alert('alert-circle'),
  sun('sun'),
  moon('moon'),
  device('device-mobile'),
  chevronDown('chevron-down'),
  tick('check'),
  eye('eye'),
  eyeOff('eye-off'),
  arrowRight('arrow-right'),
  arrowLeft('arrow-left'),
  flame('flame'),
  bell('bell'),
  cart('shopping-cart'),
  cartPlus('shopping-cart-plus'),
  archive('archive'),
  fork('git-fork'),
  folders('folders'),
  lock('lock'),
  comment('message-circle'),
  newRecipe('square-rounded-plus'),
  arrowNarrowLeft('arrow-narrow-left'),
  arrowNarrowRight('arrow-narrow-right'),
  // Home section titles.
  quick('clock-bolt'),
  following('users'),
  people('users'),
  difficulty('chart-bar'),
  trending('trending-up'),
  newest('sparkles'),
  moodPlus('mood-plus'),
  // Recipe categories, matching the website's category row.
  breakfast('egg-fried'),
  meat('meat'),
  salad('salad'),
  bowl('bowl'),
  bread('bread'),
  cake('cake'),
  cookie('cookie'),
  drink('glass-full'),
  bottle('bottle'),
  allCategories('layout-grid');

  const TablerIcon(this.file);
  final String file;
}

class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.size, this.color, this.semanticLabel});

  final TablerIcon icon;
  final double? size;
  final Color? color;

  /// Only for icons that carry meaning on their own; most icons sit next to a label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final side = size ?? theme.size ?? 24;
    return SvgPicture.asset(
      'assets/icons/${icon.file}.svg',
      width: side,
      height: side,
      colorFilter: ColorFilter.mode(
        color ?? theme.color ?? Theme.of(context).colorScheme.onSurface,
        BlendMode.srcIn,
      ),
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
