import 'package:flutter_test/flutter_test.dart';
import 'package:thiyabi_core/thiyabi_core.dart';

void main() {
  test('each key is a new version 4 UUID', () {
    final keys = {for (var i = 0; i < 100; i++) newIdempotencyKey()};

    expect(keys, hasLength(100));
    expect(
      keys.first,
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
  });
}
