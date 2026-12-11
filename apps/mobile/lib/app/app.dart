import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/session.dart';
import '../features/editor/draft_actions.dart';
import '../features/library/offline_library.dart';
import '../features/updates/update_gate.dart';
import '../l10n/generated/app_localizations.dart';
import 'router.dart';
import 'theme.dart';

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
    return MaterialApp.router(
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
      routerConfig: ref.watch(routerProvider),
      // Google Play in-app updates: checks on launch and on return, shows the install prompt.
      builder: (context, child) => UpdateGate(child: child ?? const SizedBox.shrink()),
      debugShowCheckedModeBanner: false,
    );
  }
}
