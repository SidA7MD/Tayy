import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import 'features/day/day.dart';
import 'l10n/app_localizations.dart';

/// The words for a refusal, from the API's code.
String refusal(L10n t, String code) => switch (code) {
  'credentials_invalid' => t.error_credentials_invalid,
  'current_pin_wrong' => t.error_current_pin_wrong,
  'account_locked' => t.error_account_locked,
  'pin_too_simple' => t.error_pin_too_simple,
  'rate_limited' => t.error_rate_limited,
  'validation_failed' => t.error_validation_failed,
  'off_duty' => t.error_off_duty,
  'code_wrong' => t.error_code_wrong,
  'bags_mismatch' => t.error_bags_mismatch,
  'amount_mismatch' => t.error_amount_mismatch,
  'reference_used' => t.error_reference_used,
  'invalid_transition' || 'not_found' => t.error_changed,
  'handover_open' => t.error_handover_open,
  'nothing_to_hand_over' => t.error_nothing_to_hand_over,
  'offline' => t.error_offline,
  _ => t.errorBody,
};

/// The same, from whatever was thrown.
String refusalOf(L10n t, Object error) =>
    refusal(t, ApiProblem.from(error).code);

/// "Mercredi 30 décembre" at the start of a line.
String sentence(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// A day of the API, 2026-12-30, in Nouakchott: UTC all year, wherever the phone thinks it is.
DateTime dayOf(DateTime day) => DateTime.utc(day.year, day.month, day.day);

/// 2026-12, as the API asks for a month.
String monthKey(DateTime month) =>
    '${month.year}-${month.month.toString().padLeft(2, '0')}';

String timeOf(L10n t, DateTime at) => isolate(formatTime(at, localeOf(t)));

/// "30 décembre · 16:05".
String momentOf(L10n t, DateTime at) =>
    t.dayAndTime(formatDate(at, localeOf(t)), timeOf(t, at));

AppLocale localeOf(L10n t) =>
    t.localeName == 'fr' ? AppLocale.fr : AppLocale.ar;

String nameOf(L10n t, Name name) => t.localeName == 'fr' ? name.fr : name.ar;

/// The hour with its part of the day in Arabic, as in the designs: 2 is noon time, 4 is evening.
String hourOf(L10n t, DateTime at) {
  final hour = formatHour(at, localeOf(t));
  final minutes = at.toUtc().hour * 60 + at.toUtc().minute;
  // The last minute of a day, as the API writes the end of an evening.
  if (minutes == 0 || minutes == 24 * 60 - 1) return t.midnight;
  if (minutes < 12 * 60) return t.hourMorning(hour);
  return minutes <= 14 * 60 ? t.hourNoon(hour) : t.hourEvening(hour);
}

/// The word and the color of a kind of stop. One added later gets a neutral word.
(String, BadgeTone) kindOf(L10n t, String kind) => switch (kind) {
  StopKind.pickup => (t.kind_pickup, BadgeTone.amber),
  StopKind.dropoff => (t.kind_dropoff, BadgeTone.blue),
  StopKind.collect => (t.kind_collect, BadgeTone.blue),
  StopKind.delivery => (t.kind_delivery, BadgeTone.green),
  _ => (t.kind_other, BadgeTone.orange),
};

/// "laverie En-Nour": the name alone does not say that it is a laundry.
String laundryOf(L10n t, String name) =>
    name.startsWith('مغسلة') || name.toLowerCase().startsWith('laverie')
    ? name
    : t.laundryNamed(name);

/// What to do, in one sentence: "Take the bags from Mariem".
String taskOf(L10n t, DayStop stop) => switch (stop.kind) {
  StopKind.pickup => t.task_pickup(stop.title),
  StopKind.dropoff => t.task_dropoff(laundryOf(t, stop.title)),
  StopKind.collect => t.task_collect(laundryOf(t, stop.title)),
  StopKind.delivery => t.task_delivery(stop.title),
  _ => stop.title,
};

/// Where a stop is: "Mariem Ahmed", or "laverie En-Nour".
String placeOf(L10n t, DayStop stop) =>
    stop.atLaundry ? laundryOf(t, stop.title) : stop.title;

/// The main button says where to go: "Aller chez Mariem Ahmed".
String goTo(L10n t, DayStop stop) => stop.atLaundry
    ? t.goToLaundry(laundryOf(t, stop.title))
    : t.goToCustomer(stop.title);

/// "Teyarett · around 8:30 · 2 bags", or the hours that were promised.
String secondOf(L10n t, DayStop stop) {
  final hours = switch ((stop.from, stop.to)) {
    _ when stop.expectedAt != null => t.around(hourOf(t, stop.expectedAt!)),
    (final from?, final to?) => t.hoursBetween(
      formatHour(from, localeOf(t)),
      hourOf(t, to),
    ),
    (null, final to?) => t.beforeHour(hourOf(t, to)),
    _ => null,
  };
  return [
    if (stop.zone case final zone?) nameOf(t, zone),
    ?hours,
    t.bagCount(stop.bags),
  ].join(' · ');
}

/// TY-2481-A, left to right inside Arabic too.
String sealOf(DayStop stop, String letter) =>
    isolate('${stop.orderCode}-$letter');

/// "2 new orders. They come here at 18:00."
String waitingOf(L10n t, Day day) => switch (day.sentAt) {
  final at? => '${t.newOrders(day.waiting)} ${t.comeAt(hourOf(t, at))}',
  null => '${t.newOrders(day.waiting)} ${t.comeWhenSent}',
};
