import 'package:material_ui/material_ui.dart';

/// Motion from docs/interaction-feedback.md: short (120–240 ms), one easing, nothing bounces,
/// and no movement at all when the phone asks for less of it.
abstract final class Motion {
  static const fast = Duration(milliseconds: 120);
  static const base = Duration(milliseconds: 180);
  static const slow = Duration(milliseconds: 240);

  /// cubic-bezier(.2, .8, .2, 1), the website's easing.
  static const curve = Cubic(0.2, 0.8, 0.2, 1);

  /// [duration], or zero when the phone's "remove animations" setting is on.
  static Duration of(BuildContext context, [Duration duration = base]) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;

  /// Whether to skip slides and scales (cross-fades only).
  static bool reduced(BuildContext context) => MediaQuery.disableAnimationsOf(context);
}
