import 'dart:math' as math;
import 'dart:ui';

/// Geometry for cropping a photo inside a fixed frame, the same as the website's. The photo
/// always covers the frame: at zoom 1 its shorter side fits the frame exactly, and moving it
/// stops at its edges. Offsets move the photo's center from the frame's, in frame pixels.
const double minCropZoom = 1;
const double maxCropZoom = 4;

/// Frame pixels per photo pixel at this zoom.
double coverScale(Size image, Size frame, double zoom) =>
    math.max(frame.width / image.width, frame.height / image.height) * zoom;

/// Keeps the photo's edges outside the frame.
Offset clampCropOffset(Size image, Size frame, double zoom, Offset offset) {
  final scale = coverScale(image, frame, zoom);
  final maxX = math.max(0.0, (image.width * scale - frame.width) / 2);
  final maxY = math.max(0.0, (image.height * scale - frame.height) / 2);
  // `+ 0.0` turns -0.0 into 0.0, so a centered photo compares equal to Offset.zero.
  return Offset(offset.dx.clamp(-maxX, maxX) + 0.0, offset.dy.clamp(-maxY, maxY) + 0.0);
}

/// The part of the photo, in its own pixels, that shows in the frame.
Rect cropRect(Size image, Size frame, double zoom, Offset offset) {
  final scale = coverScale(image, frame, zoom);
  final o = clampCropOffset(image, frame, zoom, offset);
  final left = (frame.width - image.width * scale) / 2 + o.dx;
  final top = (frame.height - image.height * scale) / 2 + o.dy;
  return Rect.fromLTWH(
    -left / scale + 0.0,
    -top / scale + 0.0,
    frame.width / scale,
    frame.height / scale,
  );
}

/// A zoom that keeps the point under [focus] (frame pixels from its center) in place.
({double zoom, Offset offset}) zoomAround(
  Size image,
  Size frame, {
  required double fromZoom,
  required Offset fromOffset,
  required double zoom,
  Offset focus = Offset.zero,
}) {
  final next = zoom.clamp(minCropZoom, maxCropZoom);
  final ratio = next / fromZoom;
  final offset = focus - (focus - fromOffset) * ratio;
  return (zoom: next, offset: clampCropOffset(image, frame, next, offset));
}
