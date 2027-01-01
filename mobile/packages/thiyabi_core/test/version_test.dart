import 'package:flutter_test/flutter_test.dart';
import 'package:thiyabi_core/thiyabi_core.dart';

void main() {
  test('versions compare number by number', () {
    expect(isOlderThan('1.9.3', '1.10.0'), isTrue);
    expect(isOlderThan('1.10.0', '1.9.3'), isFalse);
    expect(isOlderThan('1.2.0', '1.2.0'), isFalse);
    expect(isOlderThan('1.2', '1.2.1'), isTrue);
    expect(isOlderThan('1.2.1+7', '1.2.1'), isFalse);
    expect(isOlderThan('1.0.0', null), isFalse);
    expect(isOlderThan('1.0.0', ''), isFalse);
  });

  test('the minimum is read by app and platform', () {
    const config = {
      'customer': {'android': '1.2.0', 'ios': '1.1.0'},
    };
    expect(minimumFor(config, app: 'customer', platform: 'android'), '1.2.0');
    expect(minimumFor(config, app: 'driver', platform: 'android'), isNull);
    expect(minimumFor(const {}, app: 'customer', platform: 'ios'), isNull);
  });
}
