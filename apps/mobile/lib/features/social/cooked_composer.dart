import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/feedback.dart';
import '../../app/palette.dart';
import '../../app/toasts.dart';
import '../../core/media_upload.dart';
import '../../l10n/generated/app_localizations.dart';
import 'comments_screen.dart' show textDirectionOf;
import 'social_repository.dart';

/// How many photos one "I made this" post can carry (the API's limit).
const maxCookedPhotos = 4;

/// A photo picked for a post, before it is uploaded.
typedef PickedPhoto = ({Uint8List bytes, String contentType});

/// Picks up to [max] photos from the phone. Empty when the person backs out.
typedef CookedPhotoPicker = Future<List<PickedPhoto>> Function(int max);

final cookedPhotoPickerProvider = Provider<CookedPhotoPicker>((ref) => _pick);

Future<List<PickedPhoto>> _pick(int max) async {
  // Android's photo picker: no storage permission needed. Photos are scaled down on the phone,
  // so four of them upload quickly on a slow connection.
  final picker = ImagePicker();
  final files = max == 1
      ? [?await picker.pickImage(source: ImageSource.gallery, maxWidth: 2400, imageQuality: 90)]
      : await picker.pickMultiImage(limit: max, maxWidth: 2400, imageQuality: 90);
  return [for (final f in files.take(max)) (bytes: await f.readAsBytes(), contentType: _typeOf(f))];
}

String _typeOf(XFile f) {
  final type = f.mimeType;
  if (type != null && type.startsWith('image/')) return type;
  final name = f.name.toLowerCase();
  if (name.endsWith('.png')) return 'image/png';
  if (name.endsWith('.webp')) return 'image/webp';
  return 'image/jpeg';
}

/// "How did it turn out?": up to four photos, a few words and quick tags, shared as an "I made
/// this" post. [stars] is the viewer's rating from the card above, sent along when there is one.
class CookedComposer extends ConsumerStatefulWidget {
  const CookedComposer({
    super.key,
    required this.recipeId,
    this.stars,
    this.onPosted,
    this.autofocus = false,
  });

  final String recipeId;
  final int? stars;
  final ValueChanged<CookedPost>? onPosted;
  final bool autofocus;

  @override
  ConsumerState<CookedComposer> createState() => _CookedComposerState();
}

class _CookedComposerState extends ConsumerState<CookedComposer> {
  final _note = TextEditingController();
  final _photos = <PickedPhoto>[];
  String? _busy;

  @override
  void initState() {
    super.initState();
    _note.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final room = maxCookedPhotos - _photos.length;
    if (room <= 0) return;
    final picked = await ref.read(cookedPhotoPickerProvider)(room);
    if (!mounted || picked.isEmpty) return;
    setState(() => _photos.addAll(picked.take(room)));
  }

  void _tag(String text) {
    final note = _note.text.trim();
    if (note.contains(text)) return;
    _note.text = note.isEmpty ? text : '$note. $text';
  }

  bool get _empty => _photos.isEmpty && _note.text.trim().isEmpty && widget.stars == null;

  Future<void> _share() async {
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    try {
      final ids = <String>[];
      for (final (i, photo) in _photos.indexed) {
        setState(() => _busy = t.cookedUploading(i + 1, _photos.length));
        final uploaded = await ref
            .read(mediaUploaderProvider)
            .uploadImage(photo.bytes, contentType: photo.contentType);
        ids.add(uploaded.id);
      }
      setState(() => _busy = t.cookedSharing);
      final post = await ref
          .read(socialRepositoryProvider)
          .addCooked(widget.recipeId, note: _note.text, mediaIds: ids, stars: widget.stars);
      if (!mounted) return;
      AppFeedback.confirm();
      toaster.message(t.cookedThanks);
      setState(_photos.clear);
      _note.clear();
      widget.onPosted?.call(post);
    } catch (_) {
      AppFeedback.warning();
      toaster.error(t.errorGeneric);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    final tags = [t.cookedTagChanged, t.cookedTagEasy, t.cookedTagAgain];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 88,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final (i, photo) in _photos.indexed)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: _Thumb(
                    photo: photo,
                    label: t.cookedPhotoN(i + 1),
                    removeLabel: t.cookedRemovePhoto(i + 1),
                    onRemove: _busy != null ? null : () => setState(() => _photos.removeAt(i)),
                  ),
                ),
              if (_photos.length < maxCookedPhotos)
                Semantics(
                  button: true,
                  label: _photos.isEmpty ? t.cookedAddPhoto : t.cookedMorePhoto,
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: _busy != null ? null : _add,
                    borderRadius: BorderRadius.circular(16),
                    child: DottedBox(
                      color: p.lineStrong,
                      child: SizedBox(
                        width: 88,
                        height: 88,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AppIcon(TablerIcon.photo, size: 24, color: p.inkSoft),
                            const SizedBox(height: 4),
                            Text(
                              _photos.isEmpty ? t.cookedAddPhoto : t.cookedMorePhoto,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(color: p.inkSoft),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _note,
          autofocus: widget.autofocus,
          minLines: 2,
          maxLines: 5,
          maxLength: 1000,
          textDirection: _note.text.isEmpty ? null : textDirectionOf(_note.text),
          decoration: InputDecoration(
            hintText: t.cookedNotePlaceholder,
            filled: true,
            fillColor: p.surface,
            counterText: '',
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          container: true,
          label: t.cookedTags,
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final tag in tags)
                FilterChip(
                  label: Text(tag),
                  selected: _note.text.contains(tag),
                  showCheckmark: false,
                  onSelected: _busy != null ? null : (_) => _tag(tag),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ShadButton(
          height: 48,
          onPressed: _busy != null || _empty ? null : _share,
          child: Text(_busy ?? t.cookedShare),
        ),
      ],
    );
  }
}

/// A picked photo with a small round button to take it out again.
class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.photo,
    required this.label,
    required this.removeLabel,
    required this.onRemove,
  });

  final PickedPhoto photo;
  final String label;
  final String removeLabel;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 88,
      height: 88,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.memory(
              photo.bytes,
              fit: BoxFit.cover,
              semanticLabel: label,
              cacheWidth: 264,
              errorBuilder: (_, _, _) => const ColoredBox(color: Colors.black12),
            ),
          ),
          PositionedDirectional(
            top: 0,
            end: 0,
            child: Semantics(
              button: true,
              label: removeLabel,
              excludeSemantics: true,
              child: InkResponse(
                onTap: onRemove,
                radius: 24,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: Container(
                      margin: const EdgeInsets.all(4),
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: Color(0x99000000),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: AppIcon(TablerIcon.close, size: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A rounded box with a dashed border, for "add a photo".
class DottedBox extends StatelessWidget {
  const DottedBox({super.key, required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _DashedBorder(color), child: child);
}

class _DashedBorder extends CustomPainter {
  _DashedBorder(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(1),
      const Radius.circular(16),
    );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final metric in (Path()..addRRect(rrect)).computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 9) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}
