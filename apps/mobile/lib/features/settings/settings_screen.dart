import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/appearance.dart';
import '../../app/controls.dart';
import '../../app/palette.dart';
import '../../app/toasts.dart';
import '../../l10n/generated/app_localizations.dart';
import '../activity/activity_repository.dart';
import '../auth/session.dart';
import '../notifications/push.dart';
import '../profile/account_deletion.dart';
import 'activity_visibility_picker.dart';
import 'units.dart';

/// Account settings, for everyone: the email the account signs in with, how it signs in and its
/// password, who sees their activity in the feed, appearance, signing out and deleting the account. The public profile is edited on its own screen.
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
          if (viewer != null && viewer.email != null) ...[
            _SectionTitle(t.account),
            Text(
              t.signedInAs,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.inkMuted),
            ),
            const SizedBox(height: 2),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                viewer.email!,
                textDirection: TextDirection.ltr,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            if (viewer.signInMethods.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                t.signInWith,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.inkMuted),
              ),
              const SizedBox(height: 2),
              Text(
                [for (final m in viewer.signInMethods) _methodName(t, m)].join(' · '),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 12),
              if (viewer.hasPassword)
                SizedBox(
                  width: double.infinity,
                  child: ShadButton.outline(
                    onPressed: () => context.push('/settings/password'),
                    child: Text(t.changePassword),
                  ),
                )
              else
                Text(
                  t.noPassword,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.inkMuted),
                ),
            ],
            const SizedBox(height: 32),
          ],
          if (viewer != null) ...[
            _SectionTitle(t.units),
            _UnitsSetting(saved: viewer.units),
            const SizedBox(height: 32),
          ],
          if (viewer != null) ...[
            _SectionTitle(t.activityVisibility),
            Text(
              t.activityVisibilityHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.inkMuted),
            ),
            const SizedBox(height: 12),
            _ActivityVisibilitySetting(saved: viewer.activityVisibility),
            const SizedBox(height: 32),
          ],
          if (viewer != null) const _PushSettings(),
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
            const SizedBox(height: 40),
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

  String _methodName(AppLocalizations t, String method) => switch (method) {
    'password' => t.methodPassword,
    'google' => t.methodGoogle,
    'apple' => t.methodApple,
    _ => method,
  };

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

/// Push notifications on this phone, and which kinds arrive. Hidden where there is no push
/// (a build without Firebase, or a server that can't send yet).
class _PushSettings extends ConsumerWidget {
  const _PushSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final palette = AppPalette.of(Theme.of(context).brightness);
    final status = ref.watch(pushControllerProvider);
    final value = status.value;
    if (value == null || value == PushStatus.unavailable) return const SizedBox.shrink();
    final busy = status.isLoading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(t.notificationsTitle),
        AppCheckRow(
          label: t.pushThisPhone,
          value: value == PushStatus.on,
          onChanged: busy ? null : (on) => ref.read(pushControllerProvider.notifier).setOn(on),
        ),
        Text(
          value == PushStatus.blocked ? t.pushBlocked : t.pushThisPhoneHint,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: value == PushStatus.blocked ? palette.danger : palette.inkMuted),
        ),
        const SizedBox(height: 4),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppLink(label: t.pushTypes, onTap: () => context.push('/settings/notifications')),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}

/// Saves a new pick at once, showing it while it saves; on failure it goes back and says so.
class _ActivityVisibilitySetting extends ConsumerStatefulWidget {
  const _ActivityVisibilitySetting({required this.saved});
  final ActivityVisibility saved;

  @override
  ConsumerState<_ActivityVisibilitySetting> createState() => _ActivityVisibilitySettingState();
}

class _ActivityVisibilitySettingState extends ConsumerState<_ActivityVisibilitySetting> {
  ActivityVisibility? _saving;

  Future<void> _save(ActivityVisibility value) async {
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    setState(() => _saving = value);
    try {
      await ref.read(sessionProvider.notifier).setActivityVisibility(value);
      toaster.message(t.saved);
    } catch (_) {
      toaster.error(t.errorGeneric);
    } finally {
      if (mounted) setState(() => _saving = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ActivityVisibilityPicker(
      value: _saving ?? widget.saved,
      enabled: _saving == null,
      onChanged: _save,
    );
  }
}

/// Metric or imperial, saved on the account at once, like the website's settings. The hint
/// under the choice names the units the current pick shows.
class _UnitsSetting extends ConsumerStatefulWidget {
  const _UnitsSetting({required this.saved});
  final Units saved;

  @override
  ConsumerState<_UnitsSetting> createState() => _UnitsSettingState();
}

class _UnitsSettingState extends ConsumerState<_UnitsSetting> {
  Units? _saving;

  Future<void> _save(Units value) async {
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    setState(() => _saving = value);
    try {
      await ref.read(sessionProvider.notifier).setUnits(value);
      toaster.message(t.saved);
    } catch (_) {
      toaster.error(t.errorGeneric);
    } finally {
      if (mounted) setState(() => _saving = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final palette = AppPalette.of(Theme.of(context).brightness);
    final value = _saving ?? widget.saved;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IgnorePointer(
          ignoring: _saving != null,
          child: AppSegmented<Units>(
            value: value,
            onChanged: _save,
            options: [(Units.metric, t.unitsMetric, null), (Units.imperial, t.unitsImperial, null)],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value == Units.metric ? t.unitsMetricExamples : t.unitsImperialExamples,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.inkMuted),
        ),
      ],
    );
  }
}
