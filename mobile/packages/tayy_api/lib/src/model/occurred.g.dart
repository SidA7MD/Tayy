// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'occurred.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OccurredCWProxy {
  Occurred occurredAt(DateTime occurredAt);

  Occurred location(Point? location);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Occurred(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Occurred(...).copyWith(id: 12, name: "My name")
  /// ```
  Occurred call({DateTime occurredAt, Point? location});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfOccurred.copyWith(...)` or call `instanceOfOccurred.copyWith.fieldName(value)` for a single field.
class _$OccurredCWProxyImpl implements _$OccurredCWProxy {
  const _$OccurredCWProxyImpl(this._value);

  final Occurred _value;

  @override
  Occurred occurredAt(DateTime occurredAt) => call(occurredAt: occurredAt);

  @override
  Occurred location(Point? location) => call(location: location);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Occurred(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Occurred(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Occurred call({
    Object? occurredAt = const $CopyWithPlaceholder(),
    Object? location = const $CopyWithPlaceholder(),
  }) {
    return Occurred(
      occurredAt:
          occurredAt == const $CopyWithPlaceholder() || occurredAt == null
          ? _value.occurredAt
          // ignore: cast_nullable_to_non_nullable
          : occurredAt as DateTime,
      location: location == const $CopyWithPlaceholder()
          ? _value.location
          // ignore: cast_nullable_to_non_nullable
          : location as Point?,
    );
  }
}

extension $OccurredCopyWith on Occurred {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfOccurred.copyWith(...)` or `instanceOfOccurred.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OccurredCWProxy get copyWith => _$OccurredCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Occurred _$OccurredFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Occurred', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['occurredAt']);
      final val = Occurred(
        occurredAt: $checkedConvert(
          'occurredAt',
          (v) => DateTime.parse(v as String),
        ),
        location: $checkedConvert(
          'location',
          (v) => v == null ? null : Point.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$OccurredToJson(Occurred instance) => <String, dynamic>{
  'occurredAt': instance.occurredAt.toIso8601String(),
  'location': ?instance.location?.toJson(),
};
