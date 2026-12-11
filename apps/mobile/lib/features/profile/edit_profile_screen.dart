import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/controls.dart';
import '../../app/drawing.dart';
import '../../app/feedback.dart';
import '../../app/motion.dart';
import '../../app/palette.dart';
import '../../app/toasts.dart';
import '../../app/user_avatar.dart';
import '../../core/api.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../saved/saved_screen.dart' show SignedOutPrompt;

/// The public profile, for people who share recipes: what others see on their page and next to
/// their recipes. Account things (email, appearance, sign out, delete) are in account settings.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _name = TextEditingController();
  final _handle = TextEditingController();
  final _bio = TextEditingController();
  Viewer? _loaded;
  String? _avatar;
  String? _nameError;
  String? _handleError;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _handle.dispose();
    _bio.dispose();
    super.dispose();
  }

  /// Fills the fields from the saved profile once, and again after each save.
  void _fill(Viewer viewer) {
    if (identical(_loaded, viewer)) return;
    _loaded = viewer;
    _name.text = viewer.displayName;
    _handle.text = viewer.handle;
    _bio.text = viewer.bio ?? '';
    _avatar = viewer.defaultAvatar;
  }

  String? get _avatarChange => _avatar == _loaded!.defaultAvatar ? null : _avatar;

  String? get _nameChange {
    final value = _name.text.trim();
    return value == _loaded!.displayName ? null : value;
  }

  String? get _handleChange {
    final value = normalizeHandle(_handle.text);
    return value == _loaded!.handle ? null : value;
  }

  String? get _bioChange {
    final value = _bio.text.trim();
    return value == (_loaded!.bio ?? '') ? null : value;
  }

  bool get _changed =>
      _nameChange != null || _handleChange != null || _bioChange != null || _avatarChange != null;

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    final name = _nameChange;
    final handle = _handleChange;
    final bio = _bioChange;
    setState(() {
      _nameError = name != null && name.isEmpty ? t.displayNameRequired : null;
      _handleError = handle != null && !isValidHandle(handle) ? t.invalidHandle : null;
    });
    if (_nameError != null || _handleError != null) {
      AppFeedback.warning();
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await ref
          .read(sessionProvider.notifier)
          .updateProfile(displayName: name, handle: handle, bio: bio, defaultAvatar: _avatarChange);
      AppFeedback.confirm();
      toaster.message(t.profileSaved);
    } catch (error) {
      switch (problemCode(error)) {
        case 'handle_taken':
          setState(() => _handleError = t.handleTaken);
          AppFeedback.warning();
        case 'validation_error' when handle != null:
          setState(() => _handleError = t.invalidHandle);
          AppFeedback.warning();
        default:
          toaster.error(t.errorGeneric);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final viewer = ref.watch(sessionProvider).value;
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    if (viewer == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.editProfile)),
        body: SignedOutPrompt(message: t.profileSignedOut),
      );
    }
    _fill(viewer);
    final muted = theme.textTheme.bodySmall?.copyWith(color: p.inkMuted);

    return Scaffold(
      appBar: AppBar(title: Text(t.editProfile)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        children: [
          Text(t.profileIntro, style: theme.textTheme.bodyMedium?.copyWith(color: p.inkSoft)),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppLink(label: t.viewProfile, onTap: () => context.push('/u/${viewer.handle}')),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              UserAvatar(name: viewer.displayName, url: viewer.avatarUrl, defaultAvatar: _avatar),
              const SizedBox(width: 16),
              Expanded(child: Text(t.avatarHint, style: muted)),
            ],
          ),
          const SizedBox(height: 20),
          Semantics(header: true, child: Text(t.avatarDrawing, style: theme.textTheme.titleSmall)),
          const SizedBox(height: 4),
          Text(t.avatarDrawingHint, style: muted),
          const SizedBox(height: 8),
          AvatarPicker(value: _avatar ?? 'pot', onChanged: (key) => setState(() => _avatar = key)),
          const SizedBox(height: 24),
          TextField(
            controller: _name,
            maxLength: 60,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.name],
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() => _nameError = null),
            decoration: InputDecoration(labelText: t.displayName, errorText: _nameError),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _handle,
            // Latin only, so it reads left to right with the @ in front.
            textDirection: TextDirection.ltr,
            autocorrect: false,
            enableSuggestions: false,
            autofillHints: const [AutofillHints.newUsername],
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() => _handleError = null),
            decoration: InputDecoration(
              labelText: t.username,
              prefixText: '@',
              helperText: _handleError == null ? t.usernameHint : null,
              helperMaxLines: 3,
              errorText: _handleError,
              errorMaxLines: 3,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _bio,
            minLines: 3,
            maxLines: 6,
            maxLength: 500,
            keyboardType: TextInputType.multiline,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: t.bio,
              helperText: t.bioHint,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ShadButton(
              enabled: _changed && !_busy,
              onPressed: _changed && !_busy ? _save : null,
              leading: _busy ? const ButtonSpinner() : null,
              child: Text(t.save),
            ),
          ),
        ],
      ),
    );
  }
}

/// The ten kitchen drawings to choose from, shown next to your name when you have no photo.
class AvatarPicker extends StatelessWidget {
  const AvatarPicker({super.key, required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final keys = kitchenAvatars.keys.toList();
    return SizedBox(
      height: 60,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: keys.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final key = keys[i];
          return Semantics(
            inMutuallyExclusiveGroup: true,
            selected: key == value,
            button: true,
            label: avatarName(t, key),
            excludeSemantics: true,
            onTap: () => onChanged(key),
            child: InkResponse(
              onTap: () {
                if (key == value) return;
                AppFeedback.tick();
                onChanged(key);
              },
              radius: 30,
              child: AnimatedContainer(
                duration: Motion.of(context),
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: key == value ? p.accentSoft : p.surface2,
                  border: Border.all(color: key == value ? p.accent : p.line, width: 2),
                ),
                padding: const EdgeInsets.all(2),
                child: DrawingView(kitchenAvatars[key]!, width: 48),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The drawing's name for screen readers ("מערוך").
String avatarName(AppLocalizations t, String key) => switch (key) {
  'pot' => t.avatarPot,
  'whisk' => t.avatarWhisk,
  'rolling_pin' => t.avatarRollingPin,
  'bread' => t.avatarBread,
  'cookie' => t.avatarCookie,
  'egg' => t.avatarEgg,
  'mug' => t.avatarMug,
  'spoon' => t.avatarSpoon,
  'cupcake' => t.avatarCupcake,
  'pan' => t.avatarPan,
  _ => key,
};
