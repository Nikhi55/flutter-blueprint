// Smoke test: verify the validators ship correctly. The full app boot is
// intentionally not exercised here — that requires environment setup (.env
// files, secure storage mocks, network mocks) that varies per project.
//
// Add your own widget tests as you build out features:
//   - Page-level golden tests
//   - Bloc/Notifier interaction tests
//   - Form validation flows

import 'package:flutter_test/flutter_test.dart';
import 'package:{{project_name.snakeCase()}}/core/utils/validators.dart';

void main() {
  test('smoke: validators package compiles and runs', () {
    expect(Validators.email('me@example.com'), isNull);
    expect(Validators.email('not-an-email'), isNotNull);
  });
}
