import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import 'l10n/app_localizations.dart';

/// The words for a refusal, from the API's code.
String refusal(L10n t, String code) => switch (code) {
  'otp_invalid' => t.error_otp_invalid,
  'otp_expired' => t.error_otp_expired,
  'otp_attempts_exhausted' => t.error_otp_attempts_exhausted,
  'rate_limited' => t.error_rate_limited,
  'phone_blocked' => t.error_phone_blocked,
  'signup_token_invalid' => t.error_signup_token_invalid,
  'terms_outdated' => t.error_terms_outdated,
  'validation_failed' => t.error_validation_failed,
  'order_locked' => t.error_order_locked,
  'not_found' => t.error_not_found,
  'slot_full' => t.error_slot_full,
  'slot_closed' => t.error_slot_closed,
  'zone_closed' => t.error_zone_closed,
  'location_outside_zone' => t.error_location_outside_zone,
  'address_in_use' => t.error_address_in_use,
  'below_minimum' => t.error_below_minimum,
  'too_many_open_orders' => t.error_too_many_open_orders,
  'booking_closed' => t.error_booking_closed,
  'payment_refused' => t.error_payment_refused,
  'bankily_unavailable' => t.error_bankily_unavailable,
  'already_paid' => t.error_already_paid,
  'payment_pending' => t.error_payment_pending,
  'not_final_price' => t.error_not_final_price,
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
  // The last minute of a day, as the API writes the end of an evening.
  if (minutes == 0 || minutes == 24 * 60 - 1) return t.midnight;
  if (minutes < 12 * 60) return t.hourMorning(hour);
  return minutes <= 14 * 60 ? t.hourNoon(hour) : t.hourEvening(hour);
}

/// The picture and color of a garment. One added later in the admin gets the shirt.
(IconData, BadgeTone) garmentIcon(String icon) => switch (icon) {
  'boubou' => (ThiyabiIcons.boubou, BadgeTone.amber),
  'melhfa' => (ThiyabiIcons.melhfa, BadgeTone.blue),
  _ => (ThiyabiIcons.shirt, BadgeTone.green),
};

/// Today, tomorrow, or the weekday and the date. Nouakchott is UTC+0 all year.
String dayOf(L10n t, DateTime at, DateTime now) {
  DateTime midnight(DateTime d) {
    final utc = d.toUtc();
    return DateTime.utc(utc.year, utc.month, utc.day);
  }

  return switch (midnight(at).difference(midnight(now)).inDays) {
    0 => t.today,
    1 => t.tomorrow,
    _ => formatDay(at, localeOf(t)),
  };
}

/// French sentences start with a capital; Arabic has none.
String sentence(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// "Today, from 4 to 6 in the evening".
String windowOf(L10n t, Slot slot, DateTime now) => sentence(
  t.dayAndHours(
    dayOf(t, slot.from, now),
    t.hoursFromTo(formatHour(slot.from, localeOf(t)), hourOf(t, slot.to)),
  ),
);

/// "tomorrow before 7 in the evening".
String beforeOf(L10n t, DateTime at, DateTime now) =>
    t.beforeHour(dayOf(t, at, now), hourOf(t, at));

/// "The driver comes between 8:30 and 9:30 in the evening".
String arrivalOf(L10n t, Arrival arrival) => t.arrivalBetween(
  formatHour(arrival.from, localeOf(t)),
  hourOf(t, arrival.to),
);

String closedTitle(L10n t, BookingState state) =>
    state.state == BookingStateStateEnum.full ? t.fullTitle : t.closedTitle;

/// "We open again tomorrow at 8", when that is known.
String opensAgain(L10n t, BookingState state, DateTime now) =>
    switch (state.opensAt) {
      final at? => t.opensAgain(dayOf(t, at, now), hourOf(t, at)),
      null => t.closedForNow,
    };

/// "2 bags · 19 pieces".
String loadOf(L10n t, int bags, int? pieces) =>
    [t.bagCount(bags), if (pieces != null) t.pieceCount(pieces)].join(' · ');

/// What the customer calls a state (docs/02-product.md, "What each app calls a state"), and its color.
/// A state newer than this app gets a neutral word.
(String, BadgeTone) statusOf(L10n t, String status, {bool onHold = false}) {
  if (onHold) return (t.status_on_hold, BadgeTone.red);
  return switch (status) {
    'placed' || 'dispatched' => (t.status_booked, BadgeTone.amber),
    'pickup_en_route' => (t.status_pickup_en_route, BadgeTone.orange),
    'picked_up' || 'at_laundry' => (t.status_collected, BadgeTone.blue),
    'washing' => (t.status_washing, BadgeTone.blue),
    'ready' => (t.status_ready, BadgeTone.green),
    'out_for_delivery' => (t.status_out_for_delivery, BadgeTone.orange),
    'delivered' => (t.status_delivered, BadgeTone.green),
    'cancelled' => (t.status_cancelled, BadgeTone.orange),
    _ => (t.status_unknown, BadgeTone.amber),
  };
}

/// The title of an order's own screen.
String headlineOf(L10n t, String status, {required bool onHold}) => onHold
    ? t.status_on_hold
    : switch (status) {
        'placed' || 'dispatched' => t.head_booked,
        'pickup_en_route' => t.head_pickup_en_route,
        'picked_up' || 'at_laundry' => t.head_collected,
        'washing' => t.head_washing,
        'ready' => t.head_ready,
        'out_for_delivery' => t.head_out_for_delivery,
        'delivered' => t.head_delivered,
        'cancelled' => t.head_cancelled,
        _ => t.status_unknown,
      };
