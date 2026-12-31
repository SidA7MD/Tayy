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

/// "jeu." in French, "الخميس" in Arabic, over the number of a day to choose.
String formatWeekday(DateTime at, AppLocale locale) => DateFormat(
  locale == AppLocale.ar ? 'EEEE' : 'EEE',
  _tag(locale),
).format(at.toUtc());

/// "décembre 2026".
String formatMonthYear(DateTime at, AppLocale locale) =>
    DateFormat('MMMM y', _tag(locale)).format(at.toUtc());

/// "31 décembre", for a list where the weekday says nothing.
String formatDate(DateTime at, AppLocale locale) =>
    DateFormat('d MMMM', _tag(locale)).format(at.toUtc());

/// "décembre", the title of a month in a list.
String formatMonth(DateTime at, AppLocale locale) =>
    DateFormat('MMMM', _tag(locale)).format(at.toUtc());

/// The hour as the designs write it, without morning or evening: 4 or 4:30 in Arabic, 16h or 16h30 in French.
String formatHour(DateTime at, AppLocale locale) {
  final utc = at.toUtc();
  final minutes = utc.minute.toString().padLeft(2, '0');
  if (locale == AppLocale.fr) {
    return utc.minute == 0 ? '${utc.hour}h' : '${utc.hour}h$minutes';
  }
  final hour = utc.hour % 12 == 0 ? 12 : utc.hour % 12;
  return utc.minute == 0 ? '$hour' : '$hour:$minutes';
}

String formatTime(DateTime at, AppLocale locale) =>
    (locale == AppLocale.ar
            ? DateFormat.jm(_tag(locale))
            : DateFormat.Hm(_tag(locale)))
        .format(at.toUtc());
