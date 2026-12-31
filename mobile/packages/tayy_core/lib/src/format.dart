import 'package:intl/intl.dart';

/// The rules of web/src/lib/format.ts, so the apps and the admin print the same thing (docs/02-product.md).
enum AppLocale { ar, fr }

/// U+00A0, not an ordinary space: in right-to-left text an ordinary space turns 22 560 into 560 22.
const _gap = '\u00a0';

/// Keeps "+222 45…", "86 / 150" and "−50" in order inside Arabic text.
String isolate(String text) => '\u2066$text\u2069';

String formatNumber(int n) {
  final digits = n.abs().toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => _gap,
  );
  return n < 0 ? isolate('\u2212$digits') : digits;
}

/// Whole ouguiya, as the API sends them. The app never calculates an amount.
String formatMoney(int n, AppLocale locale) =>
    '${formatNumber(n)}$_gap${locale == AppLocale.ar ? 'أوقية' : 'MRU'}';

String formatPhone(String e164) => isolate(
  e164.replaceAllMapped(
    RegExp(r'^(\+222)(\d\d)(\d\d)(\d\d)(\d\d)$'),
    (m) => [m[1], m[2], m[3], m[4], m[5]].join(_gap),
  ),
);

// "ar", not "ar_MR": the Mauritanian locale prints ٣٠ دجمبر instead of 30 ديسمبر. Digits are always 0-9.
String _tag(AppLocale locale) {
  if (locale == AppLocale.ar) {
    DateFormat.useNativeDigitsByDefaultFor('ar', false);
  }
  return locale.name;
}

/// Nouakchott is UTC+0 all year, so local time is UTC.
String formatDay(DateTime at, AppLocale locale) => DateFormat(
  locale == AppLocale.ar ? 'EEEE، d MMMM' : 'EEEE d MMMM',
  _tag(locale),
).format(at.toUtc());

String formatTime(DateTime at, AppLocale locale) =>
    (locale == AppLocale.ar
            ? DateFormat.jm(_tag(locale))
            : DateFormat.Hm(_tag(locale)))
        .format(at.toUtc());
