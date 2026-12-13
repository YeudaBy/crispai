import 'dart:ui';

import 'package:crispai/app/crop_math.dart';
import 'package:flutter_test/flutter_test.dart';

const image = Size(2000, 1000);
const frame = Size(300, 300);

void main() {
  test('at zoom 1 the shorter side fills the frame', () {
    expect(coverScale(image, frame, 1), 0.3);
    expect(coverScale(image, frame, 2), 0.6);
  });

  test('the photo cannot be moved past its edges', () {
    // 2000 * 0.3 = 600 wide in a 300 frame: 150 to spare on each side, none up or down.
    expect(clampCropOffset(image, frame, 1, const Offset(500, 40)), const Offset(150, 0));
    expect(clampCropOffset(image, frame, 1, const Offset(-500, -40)), const Offset(-150, 0));
  });

  test('a centered photo crops its middle square', () {
    expect(cropRect(image, frame, 1, Offset.zero), const Rect.fromLTWH(500, 0, 1000, 1000));
  });

  test('moving the photo to the start shows its left edge', () {
    expect(cropRect(image, frame, 1, const Offset(150, 0)), const Rect.fromLTWH(0, 0, 1000, 1000));
  });

  test('zooming keeps the point under the fingers in place and stays in range', () {
    final z = zoomAround(image, frame, fromZoom: 1, fromOffset: Offset.zero, zoom: 2);
    expect(z.zoom, 2);
    expect(z.offset, Offset.zero);
    expect(cropRect(image, frame, z.zoom, z.offset), const Rect.fromLTWH(750, 250, 500, 500));
    final focused = zoomAround(
      image,
      frame,
      fromZoom: 1,
      fromOffset: Offset.zero,
      zoom: 2,
      focus: const Offset(100, 0),
    );
    expect(focused.offset, const Offset(-100, 0));
    final capped = zoomAround(image, frame, fromZoom: 1, fromOffset: Offset.zero, zoom: 9);
    expect(capped.zoom, maxCropZoom);
    final floor = zoomAround(image, frame, fromZoom: 2, fromOffset: Offset.zero, zoom: 0.2);
    expect(floor.zoom, minCropZoom);
  });
}
