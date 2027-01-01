import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:thiyabi_core/thiyabi_core.dart';

/// The same cases as web/src/lib/format.test.ts.
void main() {
  setUpAll(() async {
    await initializeDateFormatting('ar');
    await initializeDateFormatting('fr');
  });

  test('numbers match the designs', () {
    expect(formatMoney(638, AppLocale.fr), '638\u00a0MRU');
    expect(formatMoney(22560, AppLocale.ar), '22\u00a0560\u00a0أوقية');
    expect(formatNumber(1254), '1\u00a0254');
    expect(formatNumber(1234567), '1\u00a0234\u00a0567');
    expect(formatNumber(-50), '\u2066\u221250\u2069');
    expect(
      formatPhone('+22245000000'),
      '\u2066+222\u00a045\u00a000\u00a000\u00a000\u2069',
    );
  });

  test('dates use 0-9 and ديسمبر', () {
    final at = DateTime.utc(2026, 12, 30, 16, 20);
    expect(formatDay(at, AppLocale.ar), 'الأربعاء، 30 ديسمبر');
    expect(formatDay(at, AppLocale.fr), 'mercredi 30 décembre');
    expect(formatTime(at, AppLocale.fr), '16:20');
    expect(formatTime(at, AppLocale.ar), '4:20 م');
  });

  test('hours are written as in the designs', () {
    final four = DateTime.utc(2026, 12, 30, 16);
    final half = DateTime.utc(2026, 12, 30, 0, 30);
    expect(formatHour(four, AppLocale.ar), '4');
    expect(formatHour(four, AppLocale.fr), '16h');
    expect(formatHour(half, AppLocale.ar), '12:30');
    expect(formatHour(half, AppLocale.fr), '0h30');
    expect(formatDate(four, AppLocale.ar), '30 ديسمبر');
    expect(formatMonth(four, AppLocale.fr), 'décembre');
  });
}
