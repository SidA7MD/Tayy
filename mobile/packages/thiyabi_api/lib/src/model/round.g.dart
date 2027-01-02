// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'round.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RoundCWProxy {
  Round day(DateTime day);

  Round remaining(int remaining);

  Round done(int done);

  Round cashOnHand(int cashOnHand);

  Round stops(List<StopSummary> stops);

  Round version(int version);

  Round notReady(List<NotReady> notReady);

  Round waitingOrders(int waitingOrders);

  Round sentAt(DateTime? sentAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Round(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Round(...).copyWith(id: 12, name: "My name")
  /// ```
  Round call({
    DateTime day,
    int remaining,
    int done,
    int cashOnHand,
    List<StopSummary> stops,
    int version,
    List<NotReady> notReady,
    int waitingOrders,
    DateTime? sentAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfRound.copyWith(...)` or call `instanceOfRound.copyWith.fieldName(value)` for a single field.
class _$RoundCWProxyImpl implements _$RoundCWProxy {
  const _$RoundCWProxyImpl(this._value);

  final Round _value;

  @override
  Round day(DateTime day) => call(day: day);

  @override
  Round remaining(int remaining) => call(remaining: remaining);

  @override
  Round done(int done) => call(done: done);

  @override
  Round cashOnHand(int cashOnHand) => call(cashOnHand: cashOnHand);

  @override
  Round stops(List<StopSummary> stops) => call(stops: stops);

  @override
  Round version(int version) => call(version: version);

  @override
  Round notReady(List<NotReady> notReady) => call(notReady: notReady);

  @override
  Round waitingOrders(int waitingOrders) => call(waitingOrders: waitingOrders);

  @override
  Round sentAt(DateTime? sentAt) => call(sentAt: sentAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Round(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Round(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Round call({
    Object? day = const $CopyWithPlaceholder(),
    Object? remaining = const $CopyWithPlaceholder(),
    Object? done = const $CopyWithPlaceholder(),
    Object? cashOnHand = const $CopyWithPlaceholder(),
    Object? stops = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
    Object? notReady = const $CopyWithPlaceholder(),
    Object? waitingOrders = const $CopyWithPlaceholder(),
    Object? sentAt = const $CopyWithPlaceholder(),
  }) {
    return Round(
      day: day == const $CopyWithPlaceholder() || day == null
          ? _value.day
          // ignore: cast_nullable_to_non_nullable
          : day as DateTime,
      remaining: remaining == const $CopyWithPlaceholder() || remaining == null
          ? _value.remaining
          // ignore: cast_nullable_to_non_nullable
          : remaining as int,
      done: done == const $CopyWithPlaceholder() || done == null
          ? _value.done
          // ignore: cast_nullable_to_non_nullable
          : done as int,
      cashOnHand:
          cashOnHand == const $CopyWithPlaceholder() || cashOnHand == null
          ? _value.cashOnHand
          // ignore: cast_nullable_to_non_nullable
          : cashOnHand as int,
      stops: stops == const $CopyWithPlaceholder() || stops == null
          ? _value.stops
          // ignore: cast_nullable_to_non_nullable
          : stops as List<StopSummary>,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as int,
      notReady: notReady == const $CopyWithPlaceholder() || notReady == null
          ? _value.notReady
          // ignore: cast_nullable_to_non_nullable
          : notReady as List<NotReady>,
      waitingOrders:
          waitingOrders == const $CopyWithPlaceholder() || waitingOrders == null
          ? _value.waitingOrders
          // ignore: cast_nullable_to_non_nullable
          : waitingOrders as int,
      sentAt: sentAt == const $CopyWithPlaceholder()
          ? _value.sentAt
          // ignore: cast_nullable_to_non_nullable
          : sentAt as DateTime?,
    );
  }
}

extension $RoundCopyWith on Round {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfRound.copyWith(...)` or `instanceOfRound.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RoundCWProxy get copyWith => _$RoundCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Round _$RoundFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Round', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'day',
          'remaining',
          'done',
          'cashOnHand',
          'stops',
          'version',
          'notReady',
          'waitingOrders',
          'sentAt',
        ],
      );
      final val = Round(
        day: $checkedConvert('day', (v) => DateTime.parse(v as String)),
        remaining: $checkedConvert('remaining', (v) => (v as num).toInt()),
        done: $checkedConvert('done', (v) => (v as num).toInt()),
        cashOnHand: $checkedConvert('cashOnHand', (v) => (v as num).toInt()),
        stops: $checkedConvert(
          'stops',
          (v) => (v as List<dynamic>)
              .map((e) => StopSummary.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        version: $checkedConvert('version', (v) => (v as num).toInt()),
        notReady: $checkedConvert(
          'notReady',
          (v) => (v as List<dynamic>)
              .map((e) => NotReady.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        waitingOrders: $checkedConvert(
          'waitingOrders',
          (v) => (v as num).toInt(),
        ),
        sentAt: $checkedConvert(
          'sentAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RoundToJson(Round instance) => <String, dynamic>{
  'day': instance.day.toIso8601String(),
  'remaining': instance.remaining,
  'done': instance.done,
  'cashOnHand': instance.cashOnHand,
  'stops': instance.stops.map((e) => e.toJson()).toList(),
  'version': instance.version,
  'notReady': instance.notReady.map((e) => e.toJson()).toList(),
  'waitingOrders': instance.waitingOrders,
  'sentAt': instance.sentAt?.toIso8601String(),
};
