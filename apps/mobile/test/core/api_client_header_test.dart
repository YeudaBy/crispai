import 'package:crispai/core/api.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('names the platform and the version', () {
    expect(
      clientHeaderValue(platform: TargetPlatform.android, version: '0.1.52'),
      'android/0.1.52',
    );
    expect(clientHeaderValue(platform: TargetPlatform.iOS, version: '0.1.52'), 'ios/0.1.52');
    expect(clientHeaderValue(platform: TargetPlatform.linux, version: 'dev'), 'other/dev');
  });

  test('defaults to dev outside release builds', () {
    expect(clientHeaderValue(platform: TargetPlatform.android), 'android/dev');
  });
}
