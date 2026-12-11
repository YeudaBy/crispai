import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config.dart';

/// Opens pages in the phone's browser (the website's terms, a profile's own links) and hands
/// links to Android's share sheet.
abstract class WebLinks {
  /// Opens a page of the CrispAI website. [path] starts with `/`. True when a browser took it.
  Future<bool> open(String path) => openUrl('${AppConfig.webBaseUrl}$path');

  /// Opens any https address. True when a browser took it.
  Future<bool> openUrl(String url);

  /// Opens the share sheet with [text]. False when there is no sheet, so the caller can copy.
  Future<bool> share(String text);
}

class AndroidWebLinks extends WebLinks {
  static const _channel = MethodChannel('app.crispai/links');

  Future<bool> _call(String method, Map<String, String> args) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _channel.invokeMethod<bool>(method, args) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<bool> openUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return Future.value(false);
    return _call('open', {'url': url});
  }

  @override
  Future<bool> share(String text) => _call('share', {'text': text});
}

final webLinksProvider = Provider<WebLinks>((ref) => AndroidWebLinks());
