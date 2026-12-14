import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_icon.dart';
import '../../app/feedback.dart';
import '../../app/palette.dart';
import '../../app/toasts.dart';
import '../../app/user_avatar.dart';
import '../../core/image_files.dart';
import '../../core/media_upload.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import 'photo_cropper.dart';

/// Picks a photo from the phone and lets the person crop it. Null when they back out.
typedef PhotoChooser = Future<Uint8List?> Function(
  BuildContext context,
  CropShape shape,
  String title,
);

final photoChooserProvider = Provider<PhotoChooser>((ref) => _pickAndCrop);

Future<Uint8List?> _pickAndCrop(BuildContext context, CropShape shape, String title) async {
  // Android's photo picker: no storage permission needed. Large photos are scaled down first,
  // which also keeps the cropper quick.
  final file = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 2400,
    maxHeight: 2400,
    imageQuality: 92,
  );
  if (file == null || !context.mounted) return null;
  final bytes = await file.readAsBytes();
  if (!context.mounted) return null;
  return cropPhoto(context, photo: bytes, shape: shape, title: title);
}

/// The banner and the round photo on the edit profile screen: add, change or remove each.
class ProfilePhotos extends ConsumerStatefulWidget {
  const ProfilePhotos({super.key, required this.viewer, this.defaultAvatar});

  final Viewer viewer;

  /// The kitchen drawing picked on the screen, shown while there is no photo.
  final String? defaultAvatar;

  @override
  ConsumerState<ProfilePhotos> createState() => _ProfilePhotosState();
}

class _ProfilePhotosState extends ConsumerState<ProfilePhotos> {
  ProfilePhoto? _busy;

  Future<void> _change(ProfilePhoto which) async {
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    final avatar = which == ProfilePhoto.avatar;
    final bytes = await ref.read(photoChooserProvider)(
      context,
      avatar ? CropShape.circle : CropShape.wide,
      avatar ? t.cropAvatar : t.cropBanner,
    );
    if (bytes == null || !mounted) return;
    setState(() => _busy = which);
    try {
      final photo = await ref
          .read(mediaUploaderProvider)
          .uploadImage(bytes, contentType: 'image/png');
      await ref.read(sessionProvider.notifier).setPhoto(which, photo.id);
      AppFeedback.confirm();
      toaster.message(avatar ? t.avatarPhotoSaved : t.bannerSaved);
    } catch (_) {
      AppFeedback.warning();
      toaster.error(t.photoFailed);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _remove(ProfilePhoto which) async {
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    setState(() => _busy = which);
    try {
      await ref.read(sessionProvider.notifier).setPhoto(which, null);
      AppFeedback.confirm();
      toaster.message(which == ProfilePhoto.avatar ? t.avatarPhotoRemoved : t.bannerRemoved);
    } catch (_) {
      toaster.error(t.errorGeneric);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  /// The small round edit button on a photo: add or change it. Shows a spinner while it saves.
  Widget _edit(ProfilePhoto which, String label) {
    final idle = _busy == null;
    return _PhotoIconButton(
      icon: TablerIcon.pencil,
      label: label,
      busy: _busy == which,
      onPressed: idle ? () => _change(which) : null,
    );
  }

  /// The small round delete button on a photo; only there when a photo is set.
  Widget _delete(ProfilePhoto which, String label) => _PhotoIconButton(
    icon: TablerIcon.trash,
    label: label,
    danger: true,
    onPressed: _busy == null ? () => _remove(which) : null,
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    final viewer = widget.viewer;
    final banner = viewer.bannerUrl;
    final hasAvatar = viewer.avatarUrl != null && viewer.avatarUrl!.isNotEmpty;
    final hasBanner = banner != null && banner.isNotEmpty;
    final muted = theme.textTheme.bodySmall?.copyWith(color: p.inkMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(t.profilePhotos, style: theme.textTheme.titleSmall)),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: CropShape.wide.aspect,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.surface2,
                    border: Border.all(color: p.line),
                  ),
                  child: hasBanner
                      ? RecipeImage(banner, semanticLabel: t.bannerAlt)
                      : Center(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(t.bannerEmpty, style: muted, textAlign: TextAlign.center),
                          ),
                        ),
                ),
              ),
              // Edit and delete sit on the banner's corner.
              PositionedDirectional(
                end: 8,
                bottom: 8,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (hasBanner) ...[
                      _delete(ProfilePhoto.banner, t.bannerRemove),
                      const SizedBox(width: 8),
                    ],
                    _edit(ProfilePhoto.banner, hasBanner ? t.bannerChange : t.bannerAdd),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            // The round photo with edit at its bottom corner and delete at its top corner.
            SizedBox.square(
              dimension: 104,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: UserAvatar(
                        name: viewer.displayName,
                        url: viewer.avatarUrl,
                        defaultAvatar: widget.defaultAvatar,
                        size: 88,
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    end: 0,
                    bottom: 0,
                    child: _edit(
                      ProfilePhoto.avatar,
                      hasAvatar ? t.avatarPhotoChange : t.avatarPhotoAdd,
                    ),
                  ),
                  if (hasAvatar)
                    PositionedDirectional(
                      end: 0,
                      top: 0,
                      child: _delete(ProfilePhoto.avatar, t.avatarPhotoRemove),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(child: Text(t.avatarHint, style: muted)),
          ],
        ),
      ],
    );
  }
}

/// A 40 dp round icon button that sits on a photo: a see-through surface, a hairline and a soft
/// shadow, so it reads on any picture. Its label is the tooltip and what a screen reader says.
class _PhotoIconButton extends StatelessWidget {
  const _PhotoIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.danger = false,
  });

  final TablerIcon icon;
  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    final color = danger ? p.danger : p.ink;
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(40),
        fixedSize: const Size.square(40),
        padding: EdgeInsets.zero,
        backgroundColor: p.surface.withValues(alpha: 0.92),
        disabledBackgroundColor: p.surface.withValues(alpha: 0.92),
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.3),
        shape: CircleBorder(side: BorderSide(color: p.line)),
      ),
      icon: busy
          ? SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: p.ink),
            )
          : AppIcon(icon, size: 18, color: onPressed == null ? p.inkMuted : color),
    );
  }
}
