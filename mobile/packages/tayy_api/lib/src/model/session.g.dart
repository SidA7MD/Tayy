// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SessionCWProxy {
  Session id(String id);

  Session deviceName(String? deviceName);

  Session lastUsedAt(DateTime lastUsedAt);

  Session current(bool current);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Session(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Session(...).copyWith(id: 12, name: "My name")
  /// ```
  Session call({
    String id,
    String? deviceName,
    DateTime lastUsedAt,
    bool current,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSession.copyWith(...)` or call `instanceOfSession.copyWith.fieldName(value)` for a single field.
class _$SessionCWProxyImpl implements _$SessionCWProxy {
  const _$SessionCWProxyImpl(this._value);

  final Session _value;

  @override
  Session id(String id) => call(id: id);

  @override
  Session deviceName(String? deviceName) => call(deviceName: deviceName);

  @override
  Session lastUsedAt(DateTime lastUsedAt) => call(lastUsedAt: lastUsedAt);

  @override
  Session current(bool current) => call(current: current);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Session(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Session(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Session call({
    Object? id = const $CopyWithPlaceholder(),
    Object? deviceName = const $CopyWithPlaceholder(),
    Object? lastUsedAt = const $CopyWithPlaceholder(),
    Object? current = const $CopyWithPlaceholder(),
  }) {
    return Session(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      deviceName: deviceName == const $CopyWithPlaceholder()
          ? _value.deviceName
          // ignore: cast_nullable_to_non_nullable
          : deviceName as String?,
      lastUsedAt:
          lastUsedAt == const $CopyWithPlaceholder() || lastUsedAt == null
          ? _value.lastUsedAt
          // ignore: cast_nullable_to_non_nullable
          : lastUsedAt as DateTime,
      current: current == const $CopyWithPlaceholder() || current == null
          ? _value.current
          // ignore: cast_nullable_to_non_nullable
          : current as bool,
    );
  }
}

extension $SessionCopyWith on Session {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSession.copyWith(...)` or `instanceOfSession.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SessionCWProxy get copyWith => _$SessionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Session _$SessionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Session', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['id', 'deviceName', 'lastUsedAt', 'current'],
      );
      final val = Session(
        id: $checkedConvert('id', (v) => v as String),
        deviceName: $checkedConvert('deviceName', (v) => v as String?),
        lastUsedAt: $checkedConvert(
          'lastUsedAt',
          (v) => DateTime.parse(v as String),
        ),
        current: $checkedConvert('current', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$SessionToJson(Session instance) => <String, dynamic>{
  'id': instance.id,
  'deviceName': instance.deviceName,
  'lastUsedAt': instance.lastUsedAt.toIso8601String(),
  'current': instance.current,
};
