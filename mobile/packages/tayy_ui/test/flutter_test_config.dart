import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Picture tests draw with the real Readex Pro, and accept the tiny differences between the way Windows and the
/// Linux CI machine smooth the same letters. A changed word or layout moves more than 0.5 % of the pixels.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final bytes = File('fonts/ReadexPro.ttf').readAsBytesSync();
  await (FontLoader(
    'packages/tayy_ui/ReadexPro',
  )..addFont(Future.value(ByteData.sublistView(bytes)))).load();

  final current = goldenFileComparator;
  if (current is LocalFileComparator) {
    goldenFileComparator = _Tolerant(
      current.basedir.resolve('picture_test.dart'),
    );
  }
  await testMain();
}

class _Tolerant extends LocalFileComparator {
  _Tolerant(super.testFile);

  static const maxDifference = 0.005;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= maxDifference) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }
}
