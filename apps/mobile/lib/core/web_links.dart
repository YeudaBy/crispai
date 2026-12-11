import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config.dart';

/// Opens a page of the CrispAI website (the terms, the privacy policy) in the phone's browser.
abstract class WebLinks {
  /// [path] starts with `/`. True when a browser took the page.
  Future<bool> open(String path);
}

class AndroidWebLinks implements WebLinks {
  static const _channel = MethodChannel('app.crispai/links');

  @override
  Future<bool> open(String path) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _channel.invokeMethod<bool>('open', {'url': '${AppConfig.webBaseUrl}$path'}) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}

final webLinksProvider = Provider<WebLinks>((ref) => AndroidWebLinks());
