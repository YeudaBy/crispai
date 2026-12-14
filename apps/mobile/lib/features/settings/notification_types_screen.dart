import 'package:crispai_api/crispai_api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/palette.dart';
import '../../app/steam_loader.dart';
import '../../app/toasts.dart';
import '../../core/api.dart';
import '../../l10n/generated/app_localizations.dart';

/// The kinds of notification a push can be about, in the order the website lists them.
enum PushType { follow, comment, reply, mention, cooked, fork, like }

String pushTypeLabel(AppLocalizations t, PushType type) => switch (type) {
  PushType.follow => t.notifyFollow,
  PushType.like => t.notifyLike,
  PushType.comment => t.notifyComment,
  PushType.reply => t.notifyReply,
  PushType.mention => t.notifyMention,
  PushType.fork => t.notifyFork,
  PushType.cooked => t.notifyCooked,
};

/// Which kinds of notification arrive as push. Stored on the account (the same choice as the
/// push column on the website's settings page), so it applies to every phone and browser.
abstract class PushTypesRepository {
  Future<Map<PushType, bool>> load();
  Future<void> save(Map<PushType, bool> choices);
}

class ApiPushTypesRepository implements PushTypesRepository {
  ApiPushTypesRepository(this._api);
  final api.CrispaiApi _api;

  @override
  Future<Map<PushType, bool>> load() async {
    final settings = (await _api.getNotificationsApi().notificationsSettingsGet()).data;
    final push = settings?.push;
    // The server's defaults: everything but likes.
    return {
      PushType.follow: push?.follow ?? true,
      PushType.like: push?.like ?? false,
      PushType.comment: push?.comment ?? true,
      PushType.reply: push?.reply ?? true,
      PushType.mention: push?.mention ?? true,
      PushType.fork: push?.fork ?? true,
      PushType.cooked: push?.cooked ?? true,
    };
  }

  @override
  Future<void> save(Map<PushType, bool> choices) async {
    // Only the push group is sent, so the in-app, email and quiet-hours choices stay as they are.
    await _api.getNotificationsApi().notificationsSettingsPut(
      notificationSettings: api.NotificationSettings(
        (b) => b.push.replace(
          api.PushNotificationSettings(
            (p) => p
              ..follow = choices[PushType.follow]
              ..like = choices[PushType.like]
              ..comment = choices[PushType.comment]
              ..reply = choices[PushType.reply]
              ..mention = choices[PushType.mention]
              ..fork = choices[PushType.fork]
              ..cooked = choices[PushType.cooked],
          ),
        ),
      ),
    );
  }
}

final pushTypesRepositoryProvider = Provider<PushTypesRepository>(
  (ref) => ApiPushTypesRepository(ref.watch(apiProvider)),
);

class NotificationTypesScreen extends ConsumerStatefulWidget {
  const NotificationTypesScreen({super.key});

  @override
  ConsumerState<NotificationTypesScreen> createState() => _NotificationTypesScreenState();
}

class _NotificationTypesScreenState extends ConsumerState<NotificationTypesScreen> {
  Map<PushType, bool>? _choices;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final choices = await ref.read(pushTypesRepositoryProvider).load();
      if (mounted) setState(() => _choices = choices);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  /// Saves at once; on failure goes back and says so.
  Future<void> _set(PushType type, bool on) async {
    final before = _choices!;
    final after = {...before, type: on};
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    setState(() => _choices = after);
    try {
      await ref.read(pushTypesRepositoryProvider).save(after);
    } catch (_) {
      if (mounted) setState(() => _choices = before);
      toaster.error(t.errorGeneric);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final palette = AppPalette.of(Theme.of(context).brightness);
    final choices = _choices;
    return Scaffold(
      appBar: AppBar(title: Text(t.pushTypes)),
      body: choices == null
          ? Center(
              child: _failed
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(t.pushTypesFailed, textAlign: TextAlign.center),
                          const SizedBox(height: 8),
                          AppLink(label: t.retry, onTap: _load),
                        ],
                      ),
                    )
                  : const SteamLoader(),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              children: [
                Text(
                  t.pushTypesHint,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.inkMuted),
                ),
                const SizedBox(height: 12),
                for (final type in PushType.values)
                  AppCheckRow(
                    label: pushTypeLabel(t, type),
                    value: choices[type] ?? false,
                    onChanged: (on) => _set(type, on),
                  ),
              ],
            ),
    );
  }
}
