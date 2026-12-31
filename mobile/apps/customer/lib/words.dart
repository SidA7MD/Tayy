import 'package:tayy_api/tayy_api.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';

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
  'offline' => t.error_offline,
  _ => t.errorBody,
};

AppLocale localeOf(L10n t) =>
    t.localeName == 'fr' ? AppLocale.fr : AppLocale.ar;

String nameOf(L10n t, Name name) => t.localeName == 'fr' ? name.fr : name.ar;

/// A pickup window: the day, then its hours.
String windowOf(L10n t, Slot slot) => t.windowOn(
  formatDay(slot.from, localeOf(t)),
  formatTime(slot.from, localeOf(t)),
  formatTime(slot.to, localeOf(t)),
);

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
