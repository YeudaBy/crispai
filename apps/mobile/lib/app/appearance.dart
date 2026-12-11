import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:path_provider/path_provider.dart';

/// Where the light / dark / system choice is kept on the device.
abstract class AppearanceStore {
  Future<ThemeMode> load();
  Future<void> save(ThemeMode mode);
}

/// A small JSON file in the app's support folder. Not a secret, so not in secure storage.
class FileAppearanceStore implements AppearanceStore {
  Future<File> get _file async =>
      File('${(await getApplicationSupportDirectory()).path}/appearance.json');

  @override
  Future<ThemeMode> load() async {
    try {
      final file = await _file;
      if (!await file.exists()) return ThemeMode.system;
      final json = jsonDecode(await file.readAsString()) as Map<String, Object?>;
      return ThemeMode.values.asNameMap()[json['themeMode']] ?? ThemeMode.system;
    } catch (error) {
      debugPrint('appearance: could not read the saved theme ($error)');
      return ThemeMode.system;
    }
  }

  @override
  Future<void> save(ThemeMode mode) async {
    try {
      await (await _file).writeAsString(jsonEncode({'themeMode': mode.name}));
    } catch (error) {
      debugPrint('appearance: could not save the theme ($error)');
    }
  }
}

/// Keeps the choice in memory only (tests).
class MemoryAppearanceStore implements AppearanceStore {
  MemoryAppearanceStore([this.mode = ThemeMode.system]);
  ThemeMode mode;

  @override
  Future<ThemeMode> load() async => mode;

  @override
  Future<void> save(ThemeMode mode) async => this.mode = mode;
}

final appearanceStoreProvider = Provider<AppearanceStore>((ref) => FileAppearanceStore());

/// The choice read before the first frame (main.dart), so the app never flashes the wrong theme.
final initialThemeModeProvider = Provider<ThemeMode>((ref) => ThemeMode.system);

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.read(initialThemeModeProvider);

  Future<void> set(ThemeMode mode) async {
    state = mode;
    await ref.read(appearanceStoreProvider).save(mode);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);
