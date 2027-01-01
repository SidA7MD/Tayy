// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'position_batch.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PositionBatchCWProxy {
  PositionBatch points(List<PositionPoint> points);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PositionBatch(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PositionBatch(...).copyWith(id: 12, name: "My name")
  /// ```
  PositionBatch call({List<PositionPoint> points});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPositionBatch.copyWith(...)` or call `instanceOfPositionBatch.copyWith.fieldName(value)` for a single field.
class _$PositionBatchCWProxyImpl implements _$PositionBatchCWProxy {
  const _$PositionBatchCWProxyImpl(this._value);

  final PositionBatch _value;

  @override
  PositionBatch points(List<PositionPoint> points) => call(points: points);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PositionBatch(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PositionBatch(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PositionBatch call({Object? points = const $CopyWithPlaceholder()}) {
    return PositionBatch(
      points: points == const $CopyWithPlaceholder() || points == null
          ? _value.points
          // ignore: cast_nullable_to_non_nullable
          : points as List<PositionPoint>,
    );
  }
}

extension $PositionBatchCopyWith on PositionBatch {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPositionBatch.copyWith(...)` or `instanceOfPositionBatch.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PositionBatchCWProxy get copyWith => _$PositionBatchCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PositionBatch _$PositionBatchFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PositionBatch', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['points']);
      final val = PositionBatch(
        points: $checkedConvert(
          'points',
          (v) => (v as List<dynamic>)
              .map((e) => PositionPoint.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PositionBatchToJson(PositionBatch instance) =>
    <String, dynamic>{
      'points': instance.points.map((e) => e.toJson()).toList(),
    };
