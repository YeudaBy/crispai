import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import 'palette.dart';

/// The loading indicator: a small bowl with wisps of steam rising from it in a loop. With the
/// phone's "remove animations" setting on, the steam stands still.
class SteamLoader extends StatefulWidget {
  const SteamLoader({super.key, this.size = 56});

  final double size;

  @override
  State<SteamLoader> createState() => _SteamLoaderState();
}

class _SteamLoaderState extends State<SteamLoader> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    return Semantics(
      label: AppLocalizations.of(context).loading,
      liveRegion: true,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: widget.size,
          child: CustomPaint(
            painter: _SteamPainter(
              progress: _controller,
              bowl: p.inkSoft,
              steam: p.inkMuted,
              still: MediaQuery.disableAnimationsOf(context),
            ),
          ),
        ),
      ),
    );
  }
}

class _SteamPainter extends CustomPainter {
  _SteamPainter({
    required this.progress,
    required this.bowl,
    required this.steam,
    required this.still,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color bowl;
  final Color steam;
  final bool still;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 48 × 48 grid, like the Tabler icons, then scaled.
    final k = size.shortestSide / 48;
    canvas.scale(k);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2.2
      ..color = bowl;

    // The bowl: a rim, a round body and a foot.
    canvas.drawLine(const Offset(9, 28), const Offset(39, 28), line);
    canvas.drawPath(
      Path()
        ..moveTo(10.5, 28)
        ..cubicTo(11.5, 36.5, 17, 41, 24, 41)
        ..cubicTo(31, 41, 36.5, 36.5, 37.5, 28),
      line,
    );
    canvas.drawLine(const Offset(19.5, 43.5), const Offset(28.5, 43.5), line);

    // Three wisps, a third of a cycle apart: each rises from the rim, sways, and fades.
    final t = progress.value;
    for (var i = 0; i < 3; i++) {
      final phase = still ? 0.45 : (t + i / 3) % 1;
      final opacity = math.sin(phase * math.pi).clamp(0.0, 1.0);
      if (opacity <= 0.01) continue;
      final x0 = 17.0 + i * 7;
      final bottom = 24.5 - phase * 9;
      const length = 10.0;
      final path = Path();
      for (var s = 0; s <= 12; s++) {
        final y = bottom - length * s / 12;
        final sway = 1.8 * math.sin(y * 0.55 + phase * 2 * math.pi + i);
        if (s == 0) {
          path.moveTo(x0 + sway, y);
        } else {
          path.lineTo(x0 + sway, y);
        }
      }
      canvas.drawPath(
        path,
        line
          ..strokeWidth = 1.8
          ..color = steam.withValues(alpha: steam.a * opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_SteamPainter old) =>
      old.bowl != bowl || old.steam != steam || old.still != still;
}

/// [SteamLoader] centred in the space it is given, for whole screens and sections that load.
class CenteredLoader extends StatelessWidget {
  const CenteredLoader({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: SteamLoader());
}
