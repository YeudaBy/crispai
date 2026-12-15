import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'floating_bar.dart';
import 'palette.dart';

/// A page that opens on a photo with a round-cornered sheet sliding up over it, the photo fading
/// as it goes (docs/design.md, "Recipe page"). The recipe page and profiles share these pieces.

/// How far the sheet starts up over the bottom of the photo.
const photoSheetOverlap = 40.0;

/// The sheet's corner radius at the top of the page.
const photoSheetRadius = 28.0;

/// How far the page has scrolled, from 0.
double scrollOffset(ScrollController scroll) => scroll.hasClients ? math.max(0, scroll.offset) : 0;

/// The photo behind a page: it drifts up at a third of the scroll speed and fades out as the
/// sheet covers it, with a soft shade at the top so the status bar reads on any picture.
class FadingPhoto extends StatelessWidget {
  const FadingPhoto({super.key, required this.scroll, required this.height, required this.child});

  final ScrollController scroll;
  final double height;

  /// The picture itself, filling the photo's box.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final photo = Stack(
      fit: StackFit.expand,
      children: [
        child,
        Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: MediaQuery.paddingOf(context).top + 96,
            width: double.infinity,
            child: const PhotoScrim(),
          ),
        ),
      ],
    );
    return ListenableBuilder(
      listenable: scroll,
      child: photo,
      builder: (context, child) {
        final s = scrollOffset(scroll);
        final opacity = 1 - (s / (height * 0.82)).clamp(0.0, 1.0);
        return Transform.translate(
          offset: Offset(0, -s * 0.35),
          child: Opacity(opacity: opacity, child: child),
        );
      },
    );
  }
}

/// The page's sheet over the photo: round top corners and a soft shadow on the photo, both gone
/// by the time the sheet reaches the top of the screen.
class PhotoSheet extends StatelessWidget {
  const PhotoSheet({super.key, required this.scroll, required this.height, required this.slivers});

  final ScrollController scroll;
  final double height;
  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    return ListenableBuilder(
      listenable: scroll,
      child: SliverMainAxisGroup(
        slivers: [
          const SliverToBoxAdapter(child: SizedBox(height: 22)),
          ...slivers,
        ],
      ),
      builder: (context, child) {
        final left = 1 - (scrollOffset(scroll) / (height * 0.76)).clamp(0.0, 1.0);
        final radius = Radius.circular(photoSheetRadius * left);
        return DecoratedSliver(
          decoration: BoxDecoration(
            color: p.bg,
            borderRadius: BorderRadius.only(topLeft: radius, topRight: radius),
            boxShadow: [
              if (left > 0)
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12 * left),
                  offset: const Offset(0, -6),
                  blurRadius: 20,
                ),
            ],
          ),
          sliver: child!,
        );
      },
    );
  }
}

/// A plain bar with the page's title that fades in once the photo is gone.
class PhotoSheetTitleBar extends StatelessWidget {
  const PhotoSheetTitleBar({
    super.key,
    required this.scroll,
    required this.height,
    required this.title,
    required this.direction,
    required this.backRoom,
    required this.menuRoom,
  });

  final ScrollController scroll;
  final double height;
  final String title;
  final TextDirection direction;

  /// Leave room at the start for the back button and at the end for the ⋮ menu.
  final bool backRoom;
  final bool menuRoom;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    final top = MediaQuery.paddingOf(context).top;
    final bar = Container(
      height: top + floatingBarHeight + 4,
      padding: EdgeInsetsDirectional.only(
        top: top + 8,
        bottom: 8,
        start: backRoom ? 72 : 16,
        end: menuRoom ? 72 : 16,
      ),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(bottom: BorderSide(color: p.line)),
      ),
      alignment: AlignmentDirectional.centerStart,
      child: Directionality(
        textDirection: direction,
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
    return ListenableBuilder(
      listenable: scroll,
      child: bar,
      builder: (context, child) {
        final shown = ((scrollOffset(scroll) - height * 0.68) / (height * 0.14)).clamp(0.0, 1.0);
        return IgnorePointer(
          ignoring: shown < 0.5,
          child: ExcludeSemantics(
            excluding: shown < 0.5,
            child: Opacity(opacity: shown, child: child),
          ),
        );
      },
    );
  }
}

/// A soft shade from the top of the cover photo, so the status bar and back button read on any
/// picture without a hard edge.
class PhotoScrim extends StatelessWidget {
  const PhotoScrim({super.key});

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x73000000), Color(0x00000000)],
          ),
        ),
        child: SizedBox.expand(),
      ),
    );
  }
}
