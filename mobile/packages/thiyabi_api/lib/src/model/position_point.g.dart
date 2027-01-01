// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'position_point.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PositionPointCWProxy {
  PositionPoint lat(num lat);

  PositionPoint lng(num lng);

  PositionPoint accuracyM(num accuracyM);

  PositionPoint heading(num? heading);

  PositionPoint speedMps(num? speedMps);

  PositionPoint recordedAt(DateTime recordedAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PositionPoint(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PositionPoint(...).copyWith(id: 12, name: "My name")
  /// ```
  PositionPoint call({
    num lat,
    num lng,
    num accuracyM,
    num? heading,
    num? speedMps,
    DateTime recordedAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPositionPoint.copyWith(...)` or call `instanceOfPositionPoint.copyWith.fieldName(value)` for a single field.
class _$PositionPointCWProxyImpl implements _$PositionPointCWProxy {
  const _$PositionPointCWProxyImpl(this._value);

  final PositionPoint _value;

  @override
  PositionPoint lat(num lat) => call(lat: lat);

  @override
  PositionPoint lng(num lng) => call(lng: lng);

  @override
  PositionPoint accuracyM(num accuracyM) => call(accuracyM: accuracyM);

  @override
  PositionPoint heading(num? heading) => call(heading: heading);

  @override
  PositionPoint speedMps(num? speedMps) => call(speedMps: speedMps);

  @override
  PositionPoint recordedAt(DateTime recordedAt) => call(recordedAt: recordedAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PositionPoint(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PositionPoint(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PositionPoint call({
    Object? lat = const $CopyWithPlaceholder(),
    Object? lng = const $CopyWithPlaceholder(),
    Object? accuracyM = const $CopyWithPlaceholder(),
    Object? heading = const $CopyWithPlaceholder(),
    Object? speedMps = const $CopyWithPlaceholder(),
    Object? recordedAt = const $CopyWithPlaceholder(),
  }) {
    return PositionPoint(
      lat: lat == const $CopyWithPlaceholder() || lat == null
          ? _value.lat
          // ignore: cast_nullable_to_non_nullable
          : lat as num,
      lng: lng == const $CopyWithPlaceholder() || lng == null
          ? _value.lng
          // ignore: cast_nullable_to_non_nullable
          : lng as num,
      accuracyM: accuracyM == const $CopyWithPlaceholder() || accuracyM == null
          ? _value.accuracyM
          // ignore: cast_nullable_to_non_nullable
          : accuracyM as num,
      heading: heading == const $CopyWithPlaceholder()
          ? _value.heading
          // ignore: cast_nullable_to_non_nullable
          : heading as num?,
      speedMps: speedMps == const $CopyWithPlaceholder()
          ? _value.speedMps
          // ignore: cast_nullable_to_non_nullable
          : speedMps as num?,
      recordedAt:
          recordedAt == const $CopyWithPlaceholder() || recordedAt == null
          ? _value.recordedAt
          // ignore: cast_nullable_to_non_nullable
          : recordedAt as DateTime,
    );
  }
}

extension $PositionPointCopyWith on PositionPoint {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPositionPoint.copyWith(...)` or `instanceOfPositionPoint.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PositionPointCWProxy get copyWith => _$PositionPointCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PositionPoint _$PositionPointFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PositionPoint', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['lat', 'lng', 'accuracyM', 'recordedAt'],
      );
      final val = PositionPoint(
        lat: $checkedConvert('lat', (v) => v as num),
        lng: $checkedConvert('lng', (v) => v as num),
        accuracyM: $checkedConvert('accuracyM', (v) => v as num),
        heading: $checkedConvert('heading', (v) => v as num?),
        speedMps: $checkedConvert('speedMps', (v) => v as num?),
        recordedAt: $checkedConvert(
          'recordedAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PositionPointToJson(PositionPoint instance) =>
    <String, dynamic>{
      'lat': instance.lat,
      'lng': instance.lng,
      'accuracyM': instance.accuracyM,
      'heading': ?instance.heading,
      'speedMps': ?instance.speedMps,
      'recordedAt': instance.recordedAt.toIso8601String(),
    };
