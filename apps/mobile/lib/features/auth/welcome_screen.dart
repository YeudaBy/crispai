import 'package:crispai_api/crispai_api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/controls.dart';
import '../../app/palette.dart';
import '../../app/toasts.dart';
import '../../core/api.dart';
import '../../l10n/generated/app_localizations.dart';
import '../activity/activity_repository.dart';
import '../notifications/push.dart';
import '../settings/activity_visibility_picker.dart';
import 'session.dart';

/// What a new account chose on the welcome step about mail and news from the team.
typedef WelcomeChoices = ({bool emailReplies, bool teamPush, bool teamEmail});

/// Saves the welcome step's notification choices, as the website's welcome page does.
abstract class WelcomeRepository {
  Future<void> save(WelcomeChoices choices);
}

class ApiWelcomeRepository implements WelcomeRepository {
  ApiWelcomeRepository(this._api);
  final api.CrispaiApi _api;

  @override
  Future<void> save(WelcomeChoices choices) async {
    // The email group is sent whole, from the server's defaults (all off) plus the replies choice,
    // as the website does; in-app and push stay as they are.
    await _api.getNotificationsApi().notificationsSettingsPut(
      notificationSettings: api.NotificationSettings(
        (b) => b
          ..announcements.replace(
            api.AnnouncementSettings(
              (a) => a
                ..inApp = true
                ..push = choices.teamPush
                ..email = choices.teamEmail,
            ),
          )
          ..email.replace(
            api.EmailNotificationSettings(
              (e) => e
                ..follow = false
                ..like = false
                ..comment = choices.emailReplies
                ..reply = choices.emailReplies
                ..mention = false
                ..fork = false
                ..cooked = false,
            ),
          ),
      ),
    );
  }
}

final welcomeRepositoryProvider = Provider<WelcomeRepository>(
  (ref) => ApiWelcomeRepository(ref.watch(apiProvider)),
);

/// Right after sign-up, like the website's /welcome: push on this phone, mail about replies,
/// news from the team, and who sees their activity. Skipping keeps the defaults; everything
/// can be changed later in settings.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  var _emailReplies = false;
  var _teamPush = false;
  var _teamEmail = false;
  ActivityVisibility? _visibility;
  var _busy = false;

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    final saved = ref.read(sessionProvider).value?.activityVisibility;
    setState(() => _busy = true);
    try {
      await ref.read(welcomeRepositoryProvider).save((
        emailReplies: _emailReplies,
        teamPush: _teamPush,
        teamEmail: _teamEmail,
      ));
      final visibility = _visibility;
      if (visibility != null && visibility != saved) {
        await ref.read(sessionProvider.notifier).setActivityVisibility(visibility);
      }
      if (mounted) context.go('/');
    } catch (_) {
      toaster.error(t.welcomeSaveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final text = Theme.of(context).textTheme;
    final viewer = ref.watch(sessionProvider).value;
    final push = ref.watch(pushControllerProvider);
    final pushValue = push.value;
    final showPush = pushValue != null && pushValue != PushStatus.unavailable;
    Widget title(String value) => Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(header: true, child: Text(value, style: text.titleMedium)),
    );
    Widget hint(String value) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(value, style: text.bodySmall?.copyWith(color: p.inkMuted)),
    );
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(t.welcomeTitle, style: text.headlineMedium),
                  const SizedBox(height: 8),
                  Text(t.welcomeIntro, style: text.bodyLarge?.copyWith(color: p.inkMuted)),
                  const SizedBox(height: 28),
                  if (showPush) ...[
                    title(t.pushThisPhone),
                    hint(t.pushThisPhoneHint),
                    AppCheckRow(
                      label: t.welcomePushOn,
                      value: pushValue == PushStatus.on,
                      onChanged: push.isLoading
                          ? null
                          : (on) => ref.read(pushControllerProvider.notifier).setOn(on),
                    ),
                    if (pushValue == PushStatus.blocked)
                      Text(t.pushBlocked, style: text.bodySmall?.copyWith(color: p.danger)),
                    const SizedBox(height: 20),
                  ],
                  title(t.welcomeEmailTitle),
                  AppCheckRow(
                    label: t.welcomeEmailReplies,
                    value: _emailReplies,
                    onChanged: (v) => setState(() => _emailReplies = v),
                  ),
                  const SizedBox(height: 20),
                  title(t.welcomeTeamTitle),
                  hint(t.welcomeTeamHint),
                  AppCheckRow(
                    label: t.welcomeTeamPush,
                    value: _teamPush,
                    onChanged: (v) => setState(() => _teamPush = v),
                  ),
                  AppCheckRow(
                    label: t.welcomeTeamEmail,
                    value: _teamEmail,
                    onChanged: (v) => setState(() => _teamEmail = v),
                  ),
                  const SizedBox(height: 20),
                  title(t.activityVisibility),
                  hint(t.welcomeActivityHint),
                  ActivityVisibilityPicker(
                    value:
                        _visibility ?? viewer?.activityVisibility ?? ActivityVisibility.followers,
                    enabled: !_busy,
                    onChanged: (v) => setState(() => _visibility = v),
                  ),
                  const SizedBox(height: 28),
                  ShadButton(
                    width: double.infinity,
                    enabled: !_busy,
                    onPressed: _busy ? null : _save,
                    leading: _busy ? const ButtonSpinner() : null,
                    child: Text(t.welcomeSave),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: AppLink(label: t.welcomeSkip, onTap: () => context.go('/')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
