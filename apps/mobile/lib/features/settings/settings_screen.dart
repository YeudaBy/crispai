import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/appearance.dart';
import '../../app/controls.dart';
import '../../app/palette.dart';
import '../../app/toasts.dart';
import '../../core/api.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../profile/account_deletion.dart';

/// App settings: appearance for everyone, account actions when signed in.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final mode = ref.watch(themeModeProvider);
    final viewer = ref.watch(sessionProvider).value;
    final palette = AppPalette.of(Theme.of(context).brightness);
    final iconColor = palette.inkSoft;

    return Scaffold(
      appBar: AppBar(title: Text(t.settings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        children: [
          _SectionTitle(t.appearance),
          AppSegmented<ThemeMode>(
            value: mode,
            onChanged: (value) => ref.read(themeModeProvider.notifier).set(value),
            options: [
              (ThemeMode.light, t.themeLight, AppIcon(TablerIcon.sun, size: 18, color: iconColor)),
              (ThemeMode.dark, t.themeDark, AppIcon(TablerIcon.moon, size: 18, color: iconColor)),
              (
                ThemeMode.system,
                t.themeSystem,
                AppIcon(TablerIcon.device, size: 18, color: iconColor),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            t.themeSystemHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.inkMuted),
          ),
          if (viewer != null) ...[
            const SizedBox(height: 32),
            _SectionTitle(t.account),
            Text(
              viewer.displayName,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: palette.inkSoft),
            ),
            const SizedBox(height: 16),
            _UsernameField(current: viewer.handle),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ShadButton.outline(
                onPressed: () => ref.read(sessionProvider.notifier).signOut(),
                child: Text(t.signOut),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ShadButton.ghost(
                foregroundColor: palette.danger,
                hoverForegroundColor: palette.danger,
                pressedForegroundColor: palette.danger,
                onPressed: () => _confirmDelete(context, ref, viewer.id),
                child: Text(t.deleteAccount),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, String ownerId) async {
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    final confirmed = await confirmAction(
      context,
      title: t.deleteAccount,
      message: t.deleteAccountConfirm,
      confirm: t.deleteAccount,
      destructive: true,
    );
    if (!confirmed) return;
    try {
      await ref.read(accountDeletionProvider).deleteMine(ownerId);
      toaster.message(t.accountDeleted);
    } catch (_) {
      toaster.error(t.errorGeneric);
    }
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        header: true,
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}

/// The username: shown, editable and saved on its own. Its errors sit under the field.
class _UsernameField extends ConsumerStatefulWidget {
  const _UsernameField({required this.current});
  final String current;

  @override
  ConsumerState<_UsernameField> createState() => _UsernameFieldState();
}

class _UsernameFieldState extends ConsumerState<_UsernameField> {
  late final _controller = TextEditingController(text: widget.current);
  String? _error;
  bool _busy = false;

  @override
  void didUpdateWidget(_UsernameField old) {
    super.didUpdateWidget(old);
    if (old.current != widget.current && normalizeHandle(_controller.text) == old.current) {
      _controller.text = widget.current;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _changed => normalizeHandle(_controller.text) != widget.current;

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    final handle = normalizeHandle(_controller.text);
    if (!isValidHandle(handle)) {
      setState(() => _error = t.invalidHandle);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(sessionProvider.notifier).changeHandle(handle);
      _controller.text = handle;
      toaster.message(t.usernameSaved);
    } catch (error) {
      switch (problemCode(error)) {
        case 'handle_taken':
          setState(() => _error = t.handleTaken);
        case 'validation_error':
          setState(() => _error = t.invalidHandle);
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          // Latin only, so it reads left to right with the @ in front.
          textDirection: TextDirection.ltr,
          keyboardType: TextInputType.text,
          autocorrect: false,
          enableSuggestions: false,
          autofillHints: const [AutofillHints.newUsername],
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() => _error = null),
          onSubmitted: (_) => _changed && !_busy ? _save() : null,
          decoration: InputDecoration(
            labelText: t.username,
            prefixText: '@',
            helperText: _error == null ? t.usernameHint : null,
            helperMaxLines: 3,
            errorText: _error,
            errorMaxLines: 3,
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ShadButton.outline(
            onPressed: _changed && !_busy ? _save : null,
            leading: _busy ? const ButtonSpinner() : null,
            child: Text(t.save),
          ),
        ),
      ],
    );
  }
}
