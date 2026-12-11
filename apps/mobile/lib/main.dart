import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/appearance.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Heebo ships in the app under the SIL Open Font License; list it on the licenses page.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Heebo',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  // Read the light / dark / system choice first, so the first frame is already right.
  final store = FileAppearanceStore();
  final mode = await store.load();
  runApp(
    ProviderScope(
      overrides: [
        appearanceStoreProvider.overrideWithValue(store),
        initialThemeModeProvider.overrideWithValue(mode),
      ],
      child: const CrispApp(),
    ),
  );
}
