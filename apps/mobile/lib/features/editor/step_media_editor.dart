import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_icon.dart';
import '../../app/palette.dart';
import '../../app/controls.dart';
import '../../core/image_files.dart';
import '../../core/media_upload.dart';
import '../../l10n/generated/app_localizations.dart';
import '../recipes/step_media.dart' show clipLength;
import 'draft.dart';
import 'recipe_in.dart';

/// A short video picked for a step: how to read it, its size and type.
class PickedVideo {
  const PickedVideo({required this.open, required this.size, required this.contentType});
  final Stream<List<int>> Function() open;
  final int size;

  /// `video/mp4`, `video/quicktime`, `video/webm`, or null when the file is none of those.
  final String? contentType;
}

typedef StepVideoChooser = Future<PickedVideo?> Function();

/// Android's photo picker, videos only. No storage permission needed.
final stepVideoChooserProvider = Provider<StepVideoChooser>((ref) => _pickVideo);

Future<PickedVideo?> _pickVideo() async {
  final file = await ImagePicker().pickVideo(source: ImageSource.gallery);
  if (file == null) return null;
  return PickedVideo(
    open: file.openRead,
    size: await file.length(),
    contentType: videoContentType(file.mimeType, file.name),
  );
}

/// The upload type of a picked video, from what the picker says or else the file's extension.
String? videoContentType(String? mimeType, String name) {
  if (mimeType != null && stepVideoTypes.contains(mimeType)) return mimeType;
  final dot = name.lastIndexOf('.');
  final ext = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  return switch (ext) {
    'mp4' || 'm4v' => 'video/mp4',
    'mov' => 'video/quicktime',
    'webm' => 'video/webm',
    _ => null,
  };
}

/// One step as the media list shows it: its number, its text and its key in the draft.
typedef StepEntry = ({int number, String key});

List<StepEntry> stepEntries(String steps) {
  var number = 0;
  return [
    for (final group in splitSteps(steps))
      for (final step in group.steps) (number: ++number, key: step),
  ];
}

/// Under the steps field: each step with its photo or video, and buttons to add or remove one.
/// Only one upload runs at a time.
class StepMediaEditor extends StatelessWidget {
  const StepMediaEditor({
    super.key,
    required this.steps,
    required this.media,
    required this.busyKey,
    required this.busyVideo,
    required this.direction,
    required this.onPhoto,
    required this.onVideo,
    required this.onRemove,
  });

  final List<StepEntry> steps;
  final Map<String, DraftStepMedia?> media;

  /// The step whose photo or video is uploading.
  final String? busyKey;
  final bool busyVideo;

  /// The recipe's own direction, for the step text.
  final TextDirection direction;
  final void Function(StepEntry step) onPhoto;
  final void Function(StepEntry step) onVideo;
  final void Function(StepEntry step) onRemove;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    final muted = theme.textTheme.bodySmall?.copyWith(color: p.inkMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(t.stepMediaTitle, style: theme.textTheme.labelLarge)),
        const SizedBox(height: 4),
        Text(steps.isEmpty ? t.stepMediaEmpty : t.stepMediaHint, style: muted),
        for (final step in steps) ...[
          const SizedBox(height: 8),
          _StepRow(
            step: step,
            media: media[step.key],
            busy: busyKey == step.key,
            busyVideo: busyVideo,
            locked: busyKey != null,
            direction: direction,
            onPhoto: () => onPhoto(step),
            onVideo: () => onVideo(step),
            onRemove: () => onRemove(step),
          ),
        ],
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.step,
    required this.media,
    required this.busy,
    required this.busyVideo,
    required this.locked,
    required this.direction,
    required this.onPhoto,
    required this.onVideo,
    required this.onRemove,
  });

  final StepEntry step;
  final DraftStepMedia? media;
  final bool busy;
  final bool busyVideo;
  final bool locked;
  final TextDirection direction;
  final VoidCallback onPhoto;
  final VoidCallback onVideo;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    final label = t.stepNumber(step.number);
    final media = this.media;

    Widget action(TablerIcon icon, String tooltip, VoidCallback onPressed) => IconButton(
      tooltip: tooltip,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      onPressed: locked ? null : onPressed,
      icon: AppIcon(icon, size: 22, semanticLabel: tooltip),
    );

    final Widget trailing;
    if (busy) {
      trailing = Semantics(
        liveRegion: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ButtonSpinner(),
            const SizedBox(width: 8),
            Text(
              busyVideo ? t.stepVideoPreparing : t.stepMediaUploading,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      );
    } else if (media != null) {
      trailing = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Thumb(media: media, stepLabel: label),
          action(TablerIcon.trash, t.stepMediaRemove(label), onRemove),
        ],
      );
    } else {
      trailing = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          action(TablerIcon.photo, t.stepMediaAddPhoto(label), onPhoto),
          action(TablerIcon.video, t.stepMediaAddVideo(label), onVideo),
        ],
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.line),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 4, 6),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.labelMedium),
                  Text(
                    step.key,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textDirection: direction,
                    style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ],
        ),
      ),
    );
  }
}

/// A small square of the step's photo, or its video's poster frame with the length on it.
class _Thumb extends StatelessWidget {
  const _Thumb({required this.media, required this.stepLabel});
  final DraftStepMedia media;
  final String stepLabel;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final poster = media.posterUrl;
    final duration = media.durationMs;
    final description = media.isVideo
        ? (duration == null ? t.playStepVideo(stepLabel) : t.videoLength(clipLength(duration)))
        : t.stepPhoto(stepLabel);
    return Semantics(
      image: true,
      label: description,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox.square(
          dimension: 56,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(
                color: theme.colorScheme.surfaceContainerHighest,
                child: poster == null || poster.isEmpty
                    ? Center(child: AppIcon(media.isVideo ? TablerIcon.video : TablerIcon.photo))
                    : RecipeImage(poster, fit: BoxFit.cover),
              ),
              if (media.isVideo)
                PositionedDirectional(
                  bottom: 2,
                  end: 2,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                      child: duration == null
                          ? const AppIcon(TablerIcon.play, size: 12, color: Colors.white)
                          : Text(
                              clipLength(duration),
                              style: const TextStyle(color: Colors.white, fontSize: 10),
                            ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Why a step's upload failed, in words the cook can act on.
String stepUploadError(AppLocalizations t, Object error, {required bool video}) {
  if (!video) return t.photoFailed;
  if (error is UploadFailed) {
    return switch (error.reason) {
      'too big' => t.stepVideoTooBig,
      'unsupported' => t.stepVideoUnsupported,
      _ => t.stepVideoFailed,
    };
  }
  return t.stepVideoFailed;
}
