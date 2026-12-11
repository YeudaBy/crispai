import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/controls.dart';
import '../../app/crop_math.dart';
import '../../app/feedback.dart';
import '../../app/palette.dart';
import '../../l10n/generated/app_localizations.dart';

/// A round profile photo, a wide 3:1 banner, or a 4:3 recipe photo.
enum CropShape {
  circle(Size(640, 640)),
  wide(Size(1800, 600)),
  recipe(Size(1440, 1080));

  const CropShape(this.output);

  /// The size saved, never more than the photo's own pixels.
  final Size output;
  double get aspect => output.width / output.height;
}

/// Opens the cropper over the app and returns the cropped photo as PNG bytes, or null when the
/// person backs out.
Future<Uint8List?> cropPhoto(
  BuildContext context, {
  required Uint8List photo,
  required CropShape shape,
  required String title,
}) => Navigator.of(context).push<Uint8List>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => PhotoCropper(photo: photo, shape: shape, title: title),
  ),
);

/// Drag to place the photo in the frame and pinch (or use the slider) to zoom, as on the
/// website. The photo always fills the frame.
class PhotoCropper extends StatefulWidget {
  const PhotoCropper({super.key, required this.photo, required this.shape, required this.title});

  final Uint8List photo;
  final CropShape shape;
  final String title;

  @override
  State<PhotoCropper> createState() => _PhotoCropperState();
}

class _PhotoCropperState extends State<PhotoCropper> {
  ui.Image? _image;
  bool _failed = false;
  bool _busy = false;
  double _zoom = minCropZoom;
  Offset _offset = Offset.zero;
  Size _frame = Size.zero;

  // Where a pinch or drag started.
  double _startZoom = minCropZoom;
  Offset _startOffset = Offset.zero;
  Offset _startFocus = Offset.zero;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  Future<void> _decode() async {
    try {
      final codec = await ui.instantiateImageCodec(widget.photo);
      final frame = await codec.getNextFrame();
      codec.dispose();
      if (!mounted) {
        frame.image.dispose();
        return;
      }
      setState(() => _image = frame.image);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  Size get _imageSize => Size(_image!.width.toDouble(), _image!.height.toDouble());

  /// Frame pixels from its center.
  Offset _fromCenter(Offset local) => local - _frame.center(Offset.zero);

  void _setZoom(double zoom, [Offset focus = Offset.zero]) {
    final next = zoomAround(
      _imageSize,
      _frame,
      fromZoom: _zoom,
      fromOffset: _offset,
      zoom: zoom,
      focus: focus,
    );
    setState(() {
      _zoom = next.zoom;
      _offset = next.offset;
    });
  }

  void _onScaleStart(ScaleStartDetails d) {
    _startZoom = _zoom;
    _startOffset = _offset;
    _startFocus = _fromCenter(d.localFocalPoint);
  }

  void _onScaleUpdate(ScaleUpdateDetails d) {
    if (_image == null) return;
    final focus = _fromCenter(d.localFocalPoint);
    // Zoom around where the pinch started, then follow the fingers as they move.
    final zoomed = zoomAround(
      _imageSize,
      _frame,
      fromZoom: _startZoom,
      fromOffset: _startOffset,
      zoom: _startZoom * d.scale,
      focus: _startFocus,
    );
    setState(() {
      _zoom = zoomed.zoom;
      _offset = clampCropOffset(_imageSize, _frame, _zoom, zoomed.offset + focus - _startFocus);
    });
  }

  Future<void> _save() async {
    final image = _image;
    if (image == null || _busy) return;
    setState(() => _busy = true);
    try {
      final bytes = await renderCrop(
        image,
        cropRect(_imageSize, _frame, _zoom, _offset),
        widget.shape,
      );
      if (!mounted) return;
      AppFeedback.confirm();
      Navigator.of(context).pop(bytes);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    final image = _image;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.cropHint, style: theme.textTheme.bodyMedium?.copyWith(color: p.inkSoft)),
              const SizedBox(height: 16),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final width = widget.shape == CropShape.circle
                        ? math.min(box.maxWidth, math.min(box.maxHeight, 360.0))
                        : math.min(box.maxWidth, box.maxHeight * widget.shape.aspect);
                    _frame = Size(width, width / widget.shape.aspect);
                    return Center(
                      child: Semantics(
                        label: t.cropFrame,
                        image: true,
                        child: SizedBox.fromSize(
                          size: _frame,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: p.surface2,
                              border: Border.all(color: p.line),
                            ),
                            child: image == null
                                ? Center(
                                    child: _failed
                                        ? Text(t.cropFailed, textAlign: TextAlign.center)
                                        : const CircularProgressIndicator(),
                                  )
                                : GestureDetector(
                                    onScaleStart: _onScaleStart,
                                    onScaleUpdate: _onScaleUpdate,
                                    child: ClipRect(
                                      child: CustomPaint(
                                        size: _frame,
                                        painter: _CropPainter(
                                          image: image,
                                          crop: cropRect(_imageSize, _frame, _zoom, _offset),
                                          circle: widget.shape == CropShape.circle,
                                          shade: Colors.black.withValues(alpha: 0.55),
                                          edge: Colors.white.withValues(alpha: 0.85),
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(t.cropZoom, style: theme.textTheme.bodyMedium),
                  Expanded(
                    child: Slider(
                      value: _zoom,
                      min: minCropZoom,
                      max: maxCropZoom,
                      label: '${(_zoom * 100).round()}%',
                      semanticFormatterCallback: (v) => '${(v * 100).round()}%',
                      onChanged: image == null ? null : (v) => _setZoom(v),
                    ),
                  ),
                ],
              ),
              if (_failed && image != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(t.cropFailed, style: TextStyle(color: theme.colorScheme.error)),
                ),
              Row(
                children: [
                  Expanded(
                    child: ShadButton.outline(
                      width: double.infinity,
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(t.cancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ShadButton(
                      width: double.infinity,
                      enabled: image != null && !_busy,
                      onPressed: image != null && !_busy ? _save : null,
                      leading: _busy ? const ButtonSpinner() : null,
                      child: Text(t.cropSave),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Draws [crop] of the photo into a PNG of the shape's size, never enlarging a small photo past
/// its own pixels.
Future<Uint8List> renderCrop(ui.Image image, Rect crop, CropShape shape) async {
  final factor = math.min(1.0, crop.width / shape.output.width);
  final width = math.max(1, (shape.output.width * factor).round());
  final height = math.max(1, (shape.output.height * factor).round());
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawImageRect(
    image,
    crop,
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..filterQuality = FilterQuality.high,
  );
  final picture = recorder.endRecording();
  final out = await picture.toImage(width, height);
  picture.dispose();
  try {
    final data = await out.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) throw StateError('could not encode the photo');
    return data.buffer.asUint8List();
  } finally {
    out.dispose();
  }
}

class _CropPainter extends CustomPainter {
  _CropPainter({
    required this.image,
    required this.crop,
    required this.circle,
    required this.shade,
    required this.edge,
  });

  final ui.Image image;
  final Rect crop;
  final bool circle;
  final Color shade;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = Offset.zero & size;
    canvas.drawImageRect(image, crop, frame, Paint()..filterQuality = FilterQuality.medium);
    if (!circle) return;
    // Shade the corners outside the round photo.
    final ring = Path()..addOval(frame);
    canvas.drawPath(
      Path.combine(PathOperation.difference, Path()..addRect(frame), ring),
      Paint()..color = shade,
    );
    canvas.drawPath(
      ring,
      Paint()
        ..color = edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_CropPainter old) =>
      old.image != image || old.crop != crop || old.circle != circle;
}
