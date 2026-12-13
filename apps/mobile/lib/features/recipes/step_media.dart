import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../app/app_icon.dart';
import '../../core/image_files.dart';
import '../../l10n/generated/app_localizations.dart';
import 'domain.dart';

/// "0:24", "1:00": a clip's length the way video players show it.
String clipLength(int ms) {
  final seconds = (ms / 1000).round().clamp(1, 1 << 30);
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

/// The photo or short video under a step, on the recipe screen and in chef mode. A video shows
/// its poster frame with a play button; it plays only when tapped, full screen, with sound.
class StepMediaView extends StatelessWidget {
  const StepMediaView({super.key, required this.media, required this.stepLabel});

  final StepMedia media;

  /// The step's name ("שלב 3"), for screen readers.
  final String stepLabel;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 420),
        child: AspectRatio(
          aspectRatio: media.aspectRatio ?? 4 / 3,
          child: ColoredBox(
            color: theme.colorScheme.surfaceContainerHighest,
            child: RecipeImage(
              media.imageUrl,
              fit: BoxFit.cover,
              semanticLabel: media.isVideo
                  ? null
                  : (media.alt?.isNotEmpty ?? false)
                  ? media.alt
                  : t.stepPhoto(stepLabel),
            ),
          ),
        ),
      ),
    );
    if (!media.isVideo) return image;

    final length = media.durationMs == null ? null : clipLength(media.durationMs!);
    return Semantics(
      button: true,
      label: t.playStepVideo(stepLabel),
      value: length == null ? null : t.videoLength(length),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            fullscreenDialog: true,
            builder: (_) => StepVideoScreen(url: media.videoUrl!, aspectRatio: media.aspectRatio),
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            image,
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
              child: const AppIcon(TablerIcon.play, size: 32, color: Colors.white),
            ),
            if (length != null)
              PositionedDirectional(
                bottom: 10,
                start: 10,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    child: Text(
                      t.videoLength(length),
                      style: theme.textTheme.labelMedium?.copyWith(color: Colors.white),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A step's clip, full screen on black. It starts once opened (the reader tapped play) and a tap
/// pauses or resumes it.
class StepVideoScreen extends StatefulWidget {
  const StepVideoScreen({super.key, required this.url, this.aspectRatio});

  final String url;
  final double? aspectRatio;

  @override
  State<StepVideoScreen> createState() => _StepVideoScreenState();
}

class _StepVideoScreenState extends State<StepVideoScreen> {
  late final VideoPlayerController _controller = VideoPlayerController.networkUrl(
    Uri.parse(widget.url),
  );
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
    _controller
        .initialize()
        .then((_) {
          if (mounted) _controller.play();
        })
        .catchError((Object _) {
          if (mounted) setState(() => _failed = true);
        });
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_changed);
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    final value = _controller.value;
    if (!value.isInitialized) return;
    if (value.isPlaying) {
      _controller.pause();
    } else {
      if (value.position >= value.duration) _controller.seekTo(Duration.zero);
      _controller.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final value = _controller.value;
    final ready = value.isInitialized;
    final Widget body;
    if (_failed || value.hasError) {
      body = Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          t.videoFailed,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
      );
    } else if (!ready) {
      body = const CircularProgressIndicator(color: Colors.white);
    } else {
      body = Semantics(
        button: true,
        label: value.isPlaying ? t.pauseVideo : t.resumeVideo,
        child: GestureDetector(
          onTap: _toggle,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AspectRatio(
                aspectRatio: value.aspectRatio > 0
                    ? value.aspectRatio
                    : widget.aspectRatio ?? 9 / 16,
                child: VideoPlayer(_controller),
              ),
              if (!value.isPlaying)
                const DecoratedBox(
                  decoration: BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: AppIcon(TablerIcon.play, size: 40, color: Colors.white),
                  ),
                ),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Center(child: body),
            if (ready)
              PositionedDirectional(
                start: 16,
                end: 16,
                bottom: 8,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: VideoProgressIndicator(
                    _controller,
                    allowScrubbing: true,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            PositionedDirectional(
              top: 4,
              start: 4,
              child: IconButton(
                tooltip: t.closeVideo,
                iconSize: 28,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const AppIcon(TablerIcon.close, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
