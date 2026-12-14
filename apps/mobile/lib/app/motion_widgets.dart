import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// Plays a short 0.9 → 1.0 scale whenever [on] turns true (like, save, a ticked item).
/// The website does the same over 180 ms. Nothing moves when the phone asks for less motion.
class PopOnToggle extends StatefulWidget {
  const PopOnToggle({super.key, required this.on, required this.child});

  final bool on;
  final Widget child;

  @override
  State<PopOnToggle> createState() => _PopOnToggleState();
}

class _PopOnToggleState extends State<PopOnToggle> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Motion.base,
    value: 1,
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 0.9,
    end: 1,
  ).animate(CurvedAnimation(parent: _controller, curve: Motion.curve));

  @override
  void didUpdateWidget(PopOnToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.on && !oldWidget.on && !Motion.reduced(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(scale: _scale, child: widget.child);
}

/// A number that rolls up when it grows and down when it shrinks, like the website's counts.
/// With less motion asked for, the new number simply fades in.
class RollingCount extends StatefulWidget {
  const RollingCount(this.value, {super.key, this.style});

  final int value;
  final TextStyle? style;

  @override
  State<RollingCount> createState() => _RollingCountState();
}

class _RollingCountState extends State<RollingCount> {
  bool _growing = true;

  @override
  void didUpdateWidget(RollingCount oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) _growing = widget.value > oldWidget.value;
  }

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reduced(context);
    final growing = _growing;
    return AnimatedSwitcher(
      duration: Motion.base,
      switchInCurve: Motion.curve,
      switchOutCurve: Motion.curve,
      layoutBuilder: (current, previous) =>
          Stack(alignment: Alignment.center, children: [...previous, ?current]),
      transitionBuilder: (child, animation) {
        final fade = FadeTransition(opacity: animation, child: child);
        if (reduced) return fade;
        // Growing: the new number comes up from below and the old one leaves upward.
        // An outgoing child runs its animation backwards, so its start is where it ends up.
        final incoming = child.key == ValueKey(widget.value);
        final below = incoming == growing;
        return ClipRect(
          child: SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, below ? 0.7 : -0.7),
              end: Offset.zero,
            ).animate(animation),
            child: fade,
          ),
        );
      },
      child: Text('${widget.value}', key: ValueKey(widget.value), style: widget.style),
    );
  }
}

/// Fades [child] in once, with a small rise, the first time it is built: new cards in a feed,
/// content that replaces a loader. Less motion asked for means a plain fade.
class FadeInOnce extends StatefulWidget {
  const FadeInOnce({super.key, required this.child, this.animate = true});

  final Widget child;

  /// False shows [child] at once (it has faded in before).
  final bool animate;

  @override
  State<FadeInOnce> createState() => _FadeInOnceState();
}

class _FadeInOnceState extends State<FadeInOnce> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Motion.slow,
    value: widget.animate ? 0 : 1,
  )..forward();
  late final Animation<double> _curve = CurvedAnimation(parent: _controller, curve: Motion.curve);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fade = FadeTransition(opacity: _curve, child: widget.child);
    if (Motion.reduced(context)) return fade;
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(_curve),
      child: fade,
    );
  }
}

/// Shrinks [child] to 97 % while a finger is on it, as docs/motion.md asks of cards and
/// buttons, then springs back. The tap itself is [onTap]'s; this only adds the feel.
/// Less motion asked for means no scale.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child, required this.onTap, this.borderRadius});

  final Widget child;
  final VoidCallback onTap;
  final BorderRadius? borderRadius;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _down && !Motion.reduced(context) ? 0.97 : 1,
      duration: Motion.fast,
      curve: Motion.curve,
      // A Material of its own, so an Ink background in [child] is painted here and moves with
      // the tile. Without it the ink lands on the page's Material and stays put when the content
      // above it grows (the home rows load one by one), so backgrounds drift off their tiles.
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: _set,
          borderRadius: widget.borderRadius,
          child: widget.child,
        ),
      ),
    );
  }
}
