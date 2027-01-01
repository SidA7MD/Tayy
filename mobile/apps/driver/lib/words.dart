import 'package:tayy_api/tayy_api.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';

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
  'offline' => t.error_offline,
  _ => t.errorBody,
};

AppLocale localeOf(L10n t) =>
    t.localeName == 'fr' ? AppLocale.fr : AppLocale.ar;

String nameOf(L10n t, Name name) => t.localeName == 'fr' ? name.fr : name.ar;

/// The hour with its part of the day in Arabic, as in the designs: 2 is noon time, 4 is evening.
String hourOf(L10n t, DateTime at) {
  final hour = formatHour(at, localeOf(t));
  final minutes = at.toUtc().hour * 60 + at.toUtc().minute;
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

/// The picture of a kind of stop: a door to take from, a laundry, clean clothes, a door to bring to.
IconData iconOf(String kind) => switch (kind) {
  StopKind.pickup => Icons.shopping_bag_outlined,
  StopKind.dropoff => Icons.local_laundry_service_outlined,
  StopKind.collect => Icons.dry_cleaning_outlined,
  StopKind.delivery => Icons.home_outlined,
  _ => Icons.place_outlined,
};

/// "Teyarett · 4 – 6 in the evening · 2 bags".
String secondOf(L10n t, DayStop stop) {
  final hours = switch ((stop.from, stop.to)) {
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
