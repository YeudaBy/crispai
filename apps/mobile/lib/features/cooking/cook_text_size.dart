import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

/// How big the step text is in chef mode, as a factor on top of the phone's own text size.
/// A pinch can land anywhere between [minCookText] and [maxCookText]; the A−/A+ buttons move
/// between [cookTextStops].
const minCookText = 0.8;
const maxCookText = 2.4;
const cookTextStops = [0.8, 1.0, 1.25, 1.5, 1.85, 2.4];

double clampCookText(double scale) {
  final clamped = scale.clamp(minCookText, maxCookText).toDouble();
  return (clamped * 100).roundToDouble() / 100;
}

/// The next stop up or down from [current], which may sit between stops after a pinch.
double stepCookText(double current, int delta) {
  if (delta > 0) {
    return cookTextStops.firstWhere((s) => s > current + 0.001, orElse: () => maxCookText);
  }
  return cookTextStops.reversed.firstWhere((s) => s < current - 0.001, orElse: () => minCookText);
}

/// The size while two fingers move apart or together: it follows the change in their spread.
double pinchCookText(double startScale, double startSpread, double spread) {
  if (startSpread <= 0) return clampCookText(startScale);
  return clampCookText(startScale * spread / startSpread);
}

double spreadOf(Iterable<Offset> points) {
  final list = points.take(2).toList();
  return list.length < 2 ? 0 : (list[0] - list[1]).distance;
}

/// Where the chef mode text size is kept on the device.
abstract class CookTextStore {
  Future<double> load();
  Future<void> save(double scale);
}

/// A small JSON file beside the theme choice. Not a secret, so not in secure storage.
class FileCookTextStore implements CookTextStore {
  Future<File> get _file async =>
      File('${(await getApplicationSupportDirectory()).path}/cook_text.json');

  @override
  Future<double> load() async {
    try {
      final file = await _file;
      if (!await file.exists()) return 1;
      final json = jsonDecode(await file.readAsString()) as Map<String, Object?>;
      final scale = json['scale'];
      return scale is num ? clampCookText(scale.toDouble()) : 1;
    } catch (error) {
      debugPrint('cooking: could not read the saved text size ($error)');
      return 1;
    }
  }

  @override
  Future<void> save(double scale) async {
    try {
      await (await _file).writeAsString(jsonEncode({'scale': scale}));
    } catch (error) {
      debugPrint('cooking: could not save the text size ($error)');
    }
  }
}

/// Keeps the size in memory only (tests).
class MemoryCookTextStore implements CookTextStore {
  MemoryCookTextStore([this.scale = 1]);
  double scale;

  @override
  Future<double> load() async => scale;

  @override
  Future<void> save(double scale) async => this.scale = scale;
}

final cookTextStoreProvider = Provider<CookTextStore>((ref) => FileCookTextStore());
