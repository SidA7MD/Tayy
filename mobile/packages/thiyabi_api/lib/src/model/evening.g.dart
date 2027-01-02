// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evening.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EveningCWProxy {
  Evening day(DateTime day);

  Evening planned(bool planned);

  Evening booking(BookingState booking);

  Evening closedByHand(bool closedByHand);

  Evening booked(int booked);

  Evening places(int places);

  Evening toSend(int toSend);

  Evening toCollect(EveningCount toCollect);

  Evening toDeliver(EveningCount toDeliver);

  Evening readyBy(DateTime? readyBy);

  Evening warnAt(DateTime? warnAt);

  Evening laundries(List<EveningLaundry> laundries);

  Evening drivers(List<EveningDriver> drivers);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Evening(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Evening(...).copyWith(id: 12, name: "My name")
  /// ```
  Evening call({
    DateTime day,
    bool planned,
    BookingState booking,
    bool closedByHand,
    int booked,
    int places,
    int toSend,
    EveningCount toCollect,
    EveningCount toDeliver,
    DateTime? readyBy,
    DateTime? warnAt,
    List<EveningLaundry> laundries,
    List<EveningDriver> drivers,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfEvening.copyWith(...)` or call `instanceOfEvening.copyWith.fieldName(value)` for a single field.
class _$EveningCWProxyImpl implements _$EveningCWProxy {
  const _$EveningCWProxyImpl(this._value);

  final Evening _value;

  @override
  Evening day(DateTime day) => call(day: day);

  @override
  Evening planned(bool planned) => call(planned: planned);

  @override
  Evening booking(BookingState booking) => call(booking: booking);

  @override
  Evening closedByHand(bool closedByHand) => call(closedByHand: closedByHand);

  @override
  Evening booked(int booked) => call(booked: booked);

  @override
  Evening places(int places) => call(places: places);

  @override
  Evening toSend(int toSend) => call(toSend: toSend);

  @override
  Evening toCollect(EveningCount toCollect) => call(toCollect: toCollect);

  @override
  Evening toDeliver(EveningCount toDeliver) => call(toDeliver: toDeliver);

  @override
  Evening readyBy(DateTime? readyBy) => call(readyBy: readyBy);

  @override
  Evening warnAt(DateTime? warnAt) => call(warnAt: warnAt);

  @override
  Evening laundries(List<EveningLaundry> laundries) =>
      call(laundries: laundries);

  @override
  Evening drivers(List<EveningDriver> drivers) => call(drivers: drivers);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Evening(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Evening(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Evening call({
    Object? day = const $CopyWithPlaceholder(),
    Object? planned = const $CopyWithPlaceholder(),
    Object? booking = const $CopyWithPlaceholder(),
    Object? closedByHand = const $CopyWithPlaceholder(),
    Object? booked = const $CopyWithPlaceholder(),
    Object? places = const $CopyWithPlaceholder(),
    Object? toSend = const $CopyWithPlaceholder(),
    Object? toCollect = const $CopyWithPlaceholder(),
    Object? toDeliver = const $CopyWithPlaceholder(),
    Object? readyBy = const $CopyWithPlaceholder(),
    Object? warnAt = const $CopyWithPlaceholder(),
    Object? laundries = const $CopyWithPlaceholder(),
    Object? drivers = const $CopyWithPlaceholder(),
  }) {
    return Evening(
      day: day == const $CopyWithPlaceholder() || day == null
          ? _value.day
          // ignore: cast_nullable_to_non_nullable
          : day as DateTime,
      planned: planned == const $CopyWithPlaceholder() || planned == null
          ? _value.planned
          // ignore: cast_nullable_to_non_nullable
          : planned as bool,
      booking: booking == const $CopyWithPlaceholder() || booking == null
          ? _value.booking
          // ignore: cast_nullable_to_non_nullable
          : booking as BookingState,
      closedByHand:
          closedByHand == const $CopyWithPlaceholder() || closedByHand == null
          ? _value.closedByHand
          // ignore: cast_nullable_to_non_nullable
          : closedByHand as bool,
      booked: booked == const $CopyWithPlaceholder() || booked == null
          ? _value.booked
          // ignore: cast_nullable_to_non_nullable
          : booked as int,
      places: places == const $CopyWithPlaceholder() || places == null
          ? _value.places
          // ignore: cast_nullable_to_non_nullable
          : places as int,
      toSend: toSend == const $CopyWithPlaceholder() || toSend == null
          ? _value.toSend
          // ignore: cast_nullable_to_non_nullable
          : toSend as int,
      toCollect: toCollect == const $CopyWithPlaceholder() || toCollect == null
          ? _value.toCollect
          // ignore: cast_nullable_to_non_nullable
          : toCollect as EveningCount,
      toDeliver: toDeliver == const $CopyWithPlaceholder() || toDeliver == null
          ? _value.toDeliver
          // ignore: cast_nullable_to_non_nullable
          : toDeliver as EveningCount,
      readyBy: readyBy == const $CopyWithPlaceholder()
          ? _value.readyBy
          // ignore: cast_nullable_to_non_nullable
          : readyBy as DateTime?,
      warnAt: warnAt == const $CopyWithPlaceholder()
          ? _value.warnAt
          // ignore: cast_nullable_to_non_nullable
          : warnAt as DateTime?,
      laundries: laundries == const $CopyWithPlaceholder() || laundries == null
          ? _value.laundries
          // ignore: cast_nullable_to_non_nullable
          : laundries as List<EveningLaundry>,
      drivers: drivers == const $CopyWithPlaceholder() || drivers == null
          ? _value.drivers
          // ignore: cast_nullable_to_non_nullable
          : drivers as List<EveningDriver>,
    );
  }
}

extension $EveningCopyWith on Evening {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfEvening.copyWith(...)` or `instanceOfEvening.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EveningCWProxy get copyWith => _$EveningCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Evening _$EveningFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Evening', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'day',
          'planned',
          'booking',
          'closedByHand',
          'booked',
          'places',
          'toSend',
          'toCollect',
          'toDeliver',
          'readyBy',
          'warnAt',
          'laundries',
          'drivers',
        ],
      );
      final val = Evening(
        day: $checkedConvert('day', (v) => DateTime.parse(v as String)),
        planned: $checkedConvert('planned', (v) => v as bool),
        booking: $checkedConvert(
          'booking',
          (v) => BookingState.fromJson(v as Map<String, dynamic>),
        ),
        closedByHand: $checkedConvert('closedByHand', (v) => v as bool),
        booked: $checkedConvert('booked', (v) => (v as num).toInt()),
        places: $checkedConvert('places', (v) => (v as num).toInt()),
        toSend: $checkedConvert('toSend', (v) => (v as num).toInt()),
        toCollect: $checkedConvert(
          'toCollect',
          (v) => EveningCount.fromJson(v as Map<String, dynamic>),
        ),
        toDeliver: $checkedConvert(
          'toDeliver',
          (v) => EveningCount.fromJson(v as Map<String, dynamic>),
        ),
        readyBy: $checkedConvert(
          'readyBy',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        warnAt: $checkedConvert(
          'warnAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        laundries: $checkedConvert(
          'laundries',
          (v) => (v as List<dynamic>)
              .map((e) => EveningLaundry.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        drivers: $checkedConvert(
          'drivers',
          (v) => (v as List<dynamic>)
              .map((e) => EveningDriver.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$EveningToJson(Evening instance) => <String, dynamic>{
  'day': instance.day.toIso8601String(),
  'planned': instance.planned,
  'booking': instance.booking.toJson(),
  'closedByHand': instance.closedByHand,
  'booked': instance.booked,
  'places': instance.places,
  'toSend': instance.toSend,
  'toCollect': instance.toCollect.toJson(),
  'toDeliver': instance.toDeliver.toJson(),
  'readyBy': instance.readyBy?.toIso8601String(),
  'warnAt': instance.warnAt?.toIso8601String(),
  'laundries': instance.laundries.map((e) => e.toJson()).toList(),
  'drivers': instance.drivers.map((e) => e.toJson()).toList(),
};
