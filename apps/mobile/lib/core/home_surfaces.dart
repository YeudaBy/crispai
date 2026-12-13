import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What chef mode is showing, for the parts of Android outside the app: the "cooking now"
/// home-screen widget and the launcher's "continue cooking" shortcut.
@immutable
class CookingNow {
  const CookingNow({
    required this.recipeId,
    required this.title,
    required this.stepNumber,
    required this.stepCount,
    required this.stepText,
    required this.rtl,
    required this.updatedAt,
    this.timers = const [],
  });

  final String recipeId;
  final String title;

  /// 1-based.
  final int stepNumber;
  final int stepCount;
  final String stepText;

  /// The recipe's own direction (an English recipe reads left to right on the widget too).
  final bool rtl;
  final DateTime updatedAt;
  final List<CookingNowTimer> timers;

  Map<String, Object?> toJson() => {
    'recipeId': recipeId,
    'title': title,
    'stepNumber': stepNumber,
    'stepCount': stepCount,
    'stepText': stepText,
    'rtl': rtl,
    'updatedAtMillis': updatedAt.millisecondsSinceEpoch,
    'timers': [for (final t in timers) t.toJson()],
  };
}

/// A running timer has [endsAt]; a paused one has only [remaining].
@immutable
class CookingNowTimer {
  const CookingNowTimer({required this.label, required this.remaining, this.endsAt});

  final String label;
  final Duration remaining;
  final DateTime? endsAt;

  Map<String, Object?> toJson() => {
    'label': label,
    'remainingSeconds': remaining.inSeconds,
    'endsAtMillis': endsAt?.millisecondsSinceEpoch,
  };
}

/// One recipe the "from my book" widget can show.
@immutable
class BookPick {
  const BookPick({required this.id, required this.title, this.minutes, this.photoPath});

  final String id;
  final String title;
  final int? minutes;

  /// A photo file on this phone. Photos on the web are not shown: a widget can't fetch them.
  final String? photoPath;

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'minutes': minutes,
    'photoPath': photoPath,
  };
}

/// Fills in the home-screen widgets and launcher shortcuts. Calls never throw: on other
/// platforms, in tests, or when Android is busy, they do nothing.
abstract class HomeSurfaces {
  /// Null when nothing is cooking (the recipe was finished or started over from nothing).
  Future<void> cooking(CookingNow? now);

  Future<void> book(List<BookPick> picks);
}

class AndroidHomeSurfaces implements HomeSurfaces {
  static const _channel = MethodChannel('app.crispai/home');

  bool get _android => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<void> cooking(CookingNow? now) => _call('setCooking', now?.toJson());

  @override
  Future<void> book(List<BookPick> picks) => _call('setBook', [for (final p in picks) p.toJson()]);

  Future<void> _call(String method, Object? arguments) async {
    if (!_android) return;
    try {
      await _channel.invokeMethod<void>(method, arguments);
    } on PlatformException {
      // A widget that didn't refresh is not worth interrupting the cook for.
    } on MissingPluginException {
      // Widget tests and other hosts have no Android side.
    }
  }
}

final homeSurfacesProvider = Provider<HomeSurfaces>((ref) => AndroidHomeSurfaces());
