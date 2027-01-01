import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Picture tests draw with the real Readex Pro. Pictures are drawn on Linux, as in CI, and compared exactly:
/// Windows smooths the same letters 2 to 3 % differently, as much as a real change. On another system the
/// comparison is skipped (see picture_test.dart); CI uploads its pictures when one differs.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final bytes = File('fonts/ReadexPro.ttf').readAsBytesSync();
  await (FontLoader(
    'packages/thiyabi_ui/ReadexPro',
  )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  await testMain();
}
