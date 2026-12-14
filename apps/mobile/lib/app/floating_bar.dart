import 'package:material_ui/material_ui.dart';

import 'palette.dart';

/// How tall the floating bar is, with its top margin, below the status bar. Screens whose
/// content would sit under the buttons pad their top by this much.
const floatingBarHeight = 60.0;

/// The look of a floating round button: a 48 dp circle on a slightly see-through surface, with
/// a hairline and a soft shadow so it reads on photos and on the page alike.
ButtonStyle floatingRoundStyle(BuildContext context) {
  final p = AppPalette.of(Theme.of(context).brightness);
  return IconButton.styleFrom(
    minimumSize: const Size.square(48),
    fixedSize: const Size.square(48),
    backgroundColor: p.surface.withValues(alpha: 0.88),
    foregroundColor: p.ink,
    elevation: 2,
    shadowColor: Colors.black.withValues(alpha: 0.3),
    shape: CircleBorder(side: BorderSide(color: p.line)),
  );
}

/// In place of a top bar that only holds a back arrow: a round back button floating at the
/// start and, when given, a round ⋮ menu level with it at the end. Put it last in a [Stack]
/// over the screen's content; it keeps clear of the status bar and follows the reading
/// direction.
class FloatingTopBar extends StatelessWidget {
  const FloatingTopBar({super.key, this.menu, this.inset = 12, this.top = 8});

  /// The screen's menu, usually a [PopupMenuButton] styled with [floatingRoundStyle].
  final Widget? menu;

  /// How far the buttons sit from the sides of the screen.
  final double inset;

  /// How far below the status bar they sit.
  final double top;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    if (!canPop && menu == null) return const SizedBox.shrink();
    return PositionedDirectional(
      top: 0,
      start: 0,
      end: 0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(inset, top, inset, 0),
          child: Row(
            children: [
              if (canPop) BackButton(style: floatingRoundStyle(context)),
              const Spacer(),
              ?menu,
            ],
          ),
        ),
      ),
    );
  }
}

/// A strip the color of the page behind the status bar, so content that scrolls up under the
/// floating buttons doesn't run into the clock and icons. Hidden while a photo sits there.
class StatusBarShade extends StatelessWidget {
  const StatusBarShade({super.key, this.visible = true});
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.paddingOf(context).top;
    return PositionedDirectional(
      top: 0,
      start: 0,
      end: 0,
      height: height,
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: const Duration(milliseconds: 150),
          child: ColoredBox(color: Theme.of(context).scaffoldBackgroundColor),
        ),
      ),
    );
  }
}
