import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

/// A tool that cuts the icon font can lose its margins, and then every icon sits to the left of its circle.
void main() {
  test('every icon is drawn in the middle of its box', () {
    final font = File('fonts/ThiyabiIcons.ttf')
        .readAsBytesSync()
        .buffer
        .asByteData();
    final tables = {
      for (var i = 0; i < font.getUint16(4); i++)
        String.fromCharCodes(
          Uint8List.sublistView(font, 12 + i * 16, 16 + i * 16),
        ): font.getUint32(
          20 + i * 16,
        ),
    };
    final em = font.getUint16(tables['head']! + 18);
    final longOffsets = font.getInt16(tables['head']! + 50) == 1;
    final glyphs = font.getUint16(tables['maxp']! + 4);
    final wide = font.getUint16(tables['hhea']! + 34);
    int offset(int glyph) => longOffsets
        ? font.getUint32(tables['loca']! + glyph * 4)
        : font.getUint16(tables['loca']! + glyph * 2) * 2;

    expect(glyphs, greaterThan(30));
    for (var glyph = 1; glyph < glyphs; glyph++) {
      if (offset(glyph) == offset(glyph + 1)) continue;
      final box = tables['glyf']! + offset(glyph);
      final [left, bottom, right, top] = [
        for (var i = 1; i < 5; i++) font.getInt16(box + i * 2),
      ];
      final margin = font.getInt16(
        tables['hmtx']! +
            (glyph < wide ? glyph * 4 + 2 : wide * 4 + (glyph - wide) * 2),
      );
      expect(margin, left, reason: 'the margin of glyph $glyph');
      expect((left + right) / 2, closeTo(em / 2, 1), reason: 'glyph $glyph');
      expect((bottom + top) / 2, closeTo(em / 2, 1), reason: 'glyph $glyph');
    }
  });

  testWidgets('the tabs stay together in the middle, icon over words', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: ThiyabiTabs(
            current: 0,
            onTap: (_) {},
            tabs: const [
              (icon: ThiyabiIcons.laundry, label: 'Travaux'),
              (icon: ThiyabiIcons.shop, label: 'Laverie'),
            ],
          ),
        ),
      ),
    );
    final first = tester.getCenter(find.byIcon(ThiyabiIcons.laundry));
    final second = tester.getCenter(find.byIcon(ThiyabiIcons.shop));
    expect(first.dx, closeTo(tester.getCenter(find.text('Travaux')).dx, 1));
    expect(second.dx, closeTo(tester.getCenter(find.text('Laverie')).dx, 1));
    expect((first.dx + second.dx) / 2, closeTo(400, 1));
    expect(second.dx - first.dx, closeTo(136, 1));
  });

  testWidgets('one choice of three, in Arabic', (tester) async {
    String? chosen;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Directionality(
            textDirection: TextDirection.rtl,
            child: ThiyabiSegments<String>(
              value: 'home',
              onChanged: (value) => chosen = value,
              options: const [
                ('home', 'المنزل'),
                ('work', 'العمل'),
                ('other', 'آخر'),
              ],
            ),
          ),
        ),
      ),
    );
    // The first one is on the right, and the thumb is under it.
    final thumb = find.byWidgetPredicate(
      (widget) => widget is FractionallySizedBox,
    );
    expect(
      tester.getCenter(find.text('المنزل')).dx,
      greaterThan(tester.getCenter(find.text('آخر')).dx),
    );
    expect(
      tester.getCenter(thumb).dx,
      closeTo(tester.getCenter(find.text('المنزل')).dx, 1),
    );
    await tester.tap(find.text('العمل'));
    expect(chosen, 'work');
  });
}
