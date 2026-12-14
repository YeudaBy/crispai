import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../features/auth/session.dart';
import '../features/book/book_widget_sync.dart';
import '../features/book/share_inbox.dart';
import '../features/editor/draft_actions.dart';
import '../features/library/offline_library.dart';
import '../features/notifications/push.dart';
import '../features/updates/update_gate.dart';
import '../l10n/generated/app_localizations.dart';
import 'appearance.dart';
import 'router.dart';
import 'theme.dart';
import 'toasts.dart';

class CrispApp extends ConsumerWidget {
  const CrispApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Once signed in: send drafts edited offline and update the offline library.
    ref.listen(sessionProvider, (_, next) {
      final viewer = next.value;
      if (viewer == null) return;
      ref.read(draftActionsProvider).resume();
      refreshOfflineLibrary(ref, viewer.id);
    });
    // The "from my book" home-screen widget follows the book.
    ref.watch(bookWidgetSyncProvider);
    // Text and photos shared from other apps become new recipes in the book.
    ref.watch(shareInboxProvider);
    // Push notifications: this phone's registration, taps, and pushes while the app is open.
    ref.watch(pushMessagesProvider);
    final mode = ref.watch(themeModeProvider);
    // shadcn_ui components on top of a Material app (scaffolds, routes, text fields' plumbing),
    // both themed from the same tokens (palette.dart).
    return ShadApp.custom(
      theme: buildShadTheme(Brightness.light),
      darkTheme: buildShadTheme(Brightness.dark),
      themeMode: mode,
      appBuilder: (context) => MaterialApp.router(
        onGenerateTitle: (context) => AppLocalizations.of(context).appName,
        // The UI is Hebrew-only (RTL). Recipes set their own direction.
        locale: const Locale('he'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: mode,
        routerConfig: ref.watch(routerProvider),
        // Pop-up messages over every screen; Google Play in-app updates (checks on launch and
        // on return, shows the install prompt).
        builder: (context, child) => ShadAppBuilder(
          child: ButtonsFollowTextSize(
            child: AppToaster(child: UpdateGate(child: child ?? const SizedBox.shrink())),
          ),
        ),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
