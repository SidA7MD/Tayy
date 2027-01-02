import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import 'l10n/app_localizations.dart';

/// The words for a refusal, from the API's code.
String refusal(L10n t, String code) => switch (code) {
  'credentials_invalid' => t.error_credentials_invalid,
  'current_pin_wrong' => t.error_current_pin_wrong,
  'account_locked' => t.error_account_locked,
  'pin_too_simple' => t.error_pin_too_simple,
  'rate_limited' => t.error_rate_limited,
  'validation_failed' => t.error_validation_failed,
  'bags_mismatch' => t.error_bags_mismatch,
  'count_empty' => t.error_count_empty,
  'count_locked' => t.error_count_locked,
  'invalid_transition' || 'not_found' => t.error_changed,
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

/// A payout counts until midnight: the day that ends then, not the one that starts.
DateTime lastDayOf(DateTime cutoff) =>
    cutoff.toUtc().subtract(const Duration(minutes: 1));

/// 2026-12, as the API asks for a month.
String monthKey(DateTime month) =>
    '${month.year}-${month.month.toString().padLeft(2, '0')}';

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

/// "Ready tomorrow before 2": today, tomorrow, yesterday, or the date. Nouakchott is UTC all year.
String dueOf(L10n t, DateTime due, DateTime now) {
  DateTime midnight(DateTime d) {
    final utc = d.toUtc();
    return DateTime.utc(utc.year, utc.month, utc.day);
  }

  final day = switch (midnight(due).difference(midnight(now)).inDays) {
    0 => t.today,
    1 => t.tomorrow,
    -1 => t.yesterday,
    _ => formatDate(due, localeOf(t)),
  };
  return t.readyBefore(day, hourOf(t, due));
}

/// For today, or late: the driver takes it tonight.
bool isTonight(DateTime due, DateTime now) {
  final today = now.toUtc();
  return due.isBefore(DateTime.utc(today.year, today.month, today.day + 1));
}

/// Amber in the two hours before the promise, or from the hour that the team chose, and red after it.
Color dueColor(DateTime due, DateTime now, [DateTime? warnAt]) =>
    now.isAfter(due)
    ? ThiyabiColors.error
    : due.difference(now) < const Duration(hours: 2) ||
          (warnAt != null && now.isAfter(warnAt) && isTonight(due, now))
    ? BadgeTone.orange.text
    : ThiyabiColors.muted;

/// The word and the color of a job. A problem hides the state: nothing can be done before it is solved.
(String, BadgeTone) badgeOf(L10n t, LaundryJob job) => job.onHold
    ? (t.state_hold, BadgeTone.red)
    : switch (job.state) {
        LaundryJobStateEnum.incoming => (t.state_incoming, BadgeTone.orange),
        LaundryJobStateEnum.toCount => (t.state_to_count, BadgeTone.amber),
        LaundryJobStateEnum.washing => (t.state_washing, BadgeTone.blue),
        LaundryJobStateEnum.ready => (t.state_ready, BadgeTone.green),
        _ => (t.state_gone, BadgeTone.green),
      };

/// TY-2481-A, left to right inside Arabic too.
String sealOf(LaundryJob job, String letter) => isolate('${job.code}-$letter');

/// "16:35" in French, "4:35" in Arabic, for the end of a delay.
String hourAndMinutes(L10n t, DateTime at) =>
    isolate(formatTime(at, localeOf(t)));
