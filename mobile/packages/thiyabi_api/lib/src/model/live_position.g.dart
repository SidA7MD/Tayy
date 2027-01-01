// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_position.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LivePositionCWProxy {
  LivePosition driverId(String driverId);

  LivePosition name(String name);

  LivePosition position(Point position);

  LivePosition at(DateTime at);

  LivePosition currentStopId(String? currentStopId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LivePosition(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LivePosition(...).copyWith(id: 12, name: "My name")
  /// ```
  LivePosition call({
    String driverId,
    String name,
    Point position,
    DateTime at,
    String? currentStopId,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLivePosition.copyWith(...)` or call `instanceOfLivePosition.copyWith.fieldName(value)` for a single field.
class _$LivePositionCWProxyImpl implements _$LivePositionCWProxy {
  const _$LivePositionCWProxyImpl(this._value);

  final LivePosition _value;

  @override
  LivePosition driverId(String driverId) => call(driverId: driverId);

  @override
  LivePosition name(String name) => call(name: name);

  @override
  LivePosition position(Point position) => call(position: position);

  @override
  LivePosition at(DateTime at) => call(at: at);

  @override
  LivePosition currentStopId(String? currentStopId) =>
      call(currentStopId: currentStopId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LivePosition(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LivePosition(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LivePosition call({
    Object? driverId = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? position = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? currentStopId = const $CopyWithPlaceholder(),
  }) {
    return LivePosition(
      driverId: driverId == const $CopyWithPlaceholder() || driverId == null
          ? _value.driverId
          // ignore: cast_nullable_to_non_nullable
          : driverId as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      position: position == const $CopyWithPlaceholder() || position == null
          ? _value.position
          // ignore: cast_nullable_to_non_nullable
          : position as Point,
      at: at == const $CopyWithPlaceholder() || at == null
          ? _value.at
          // ignore: cast_nullable_to_non_nullable
          : at as DateTime,
      currentStopId: currentStopId == const $CopyWithPlaceholder()
          ? _value.currentStopId
          // ignore: cast_nullable_to_non_nullable
          : currentStopId as String?,
    );
  }
}

extension $LivePositionCopyWith on LivePosition {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLivePosition.copyWith(...)` or `instanceOfLivePosition.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LivePositionCWProxy get copyWith => _$LivePositionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LivePosition _$LivePositionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LivePosition', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'driverId',
          'name',
          'position',
          'at',
          'currentStopId',
        ],
      );
      final val = LivePosition(
        driverId: $checkedConvert('driverId', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        position: $checkedConvert(
          'position',
          (v) => Point.fromJson(v as Map<String, dynamic>),
        ),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
        currentStopId: $checkedConvert('currentStopId', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$LivePositionToJson(LivePosition instance) =>
    <String, dynamic>{
      'driverId': instance.driverId,
      'name': instance.name,
      'position': instance.position.toJson(),
      'at': instance.at.toIso8601String(),
      'currentStopId': instance.currentStopId,
    };
