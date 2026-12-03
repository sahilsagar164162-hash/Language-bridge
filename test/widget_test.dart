import 'package:flutter_test/flutter_test.dart';

import 'package:bhashabridge/core/config.dart';

void main() {
  test('app metadata is configured', () {
    expect(AppConfig.appName, 'BhashaBridge');
    expect(AppConfig.appVersion, isNotEmpty);
    expect(AppConfig.aiBaseUrl, isNotEmpty);
  });
}
