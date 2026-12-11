import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/controls.dart';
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

  Widget _actions(
    ProfilePhoto which, {
    required bool has,
    required String add,
    required String change,
    required String remove,
  }) {
    final t = AppLocalizations.of(context);
    final busy = _busy == which;
    final idle = _busy == null;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ShadButton.outline(
          size: ShadButtonSize.sm,
          enabled: idle,
          onPressed: idle ? () => _change(which) : null,
          leading: busy ? const ButtonSpinner() : const AppIcon(TablerIcon.photo, size: 16),
          child: Flexible(
            child: Text(
              busy ? t.photoUploading : (has ? change : add),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        if (has)
          ShadButton.ghost(
            size: ShadButtonSize.sm,
            enabled: idle,
            onPressed: idle ? () => _remove(which) : null,
            child: Flexible(child: Text(remove, overflow: TextOverflow.ellipsis)),
          ),
      ],
    );
  }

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
          child: ClipRRect(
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
        ),
        const SizedBox(height: 8),
        _actions(
          ProfilePhoto.banner,
          has: hasBanner,
          add: t.bannerAdd,
          change: t.bannerChange,
          remove: t.bannerRemove,
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UserAvatar(
              name: viewer.displayName,
              url: viewer.avatarUrl,
              defaultAvatar: widget.defaultAvatar,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.avatarHint, style: muted),
                  const SizedBox(height: 8),
                  _actions(
                    ProfilePhoto.avatar,
                    has: hasAvatar,
                    add: t.avatarPhotoAdd,
                    change: t.avatarPhotoChange,
                    remove: t.avatarPhotoRemove,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
