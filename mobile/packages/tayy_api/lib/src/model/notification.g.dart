// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotificationCWProxy {
  Notification id(String id);

  Notification type(String type);

  Notification orderId(String? orderId);

  Notification params(Map<String, Object> params);

  Notification createdAt(DateTime createdAt);

  Notification readAt(DateTime? readAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Notification(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Notification(...).copyWith(id: 12, name: "My name")
  /// ```
  Notification call({
    String id,
    String type,
    String? orderId,
    Map<String, Object> params,
    DateTime createdAt,
    DateTime? readAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfNotification.copyWith(...)` or call `instanceOfNotification.copyWith.fieldName(value)` for a single field.
class _$NotificationCWProxyImpl implements _$NotificationCWProxy {
  const _$NotificationCWProxyImpl(this._value);

  final Notification _value;

  @override
  Notification id(String id) => call(id: id);

  @override
  Notification type(String type) => call(type: type);

  @override
  Notification orderId(String? orderId) => call(orderId: orderId);

  @override
  Notification params(Map<String, Object> params) => call(params: params);

  @override
  Notification createdAt(DateTime createdAt) => call(createdAt: createdAt);

  @override
  Notification readAt(DateTime? readAt) => call(readAt: readAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Notification(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Notification(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Notification call({
    Object? id = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
    Object? orderId = const $CopyWithPlaceholder(),
    Object? params = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? readAt = const $CopyWithPlaceholder(),
  }) {
    return Notification(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      type: type == const $CopyWithPlaceholder() || type == null
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as String,
      orderId: orderId == const $CopyWithPlaceholder()
          ? _value.orderId
          // ignore: cast_nullable_to_non_nullable
          : orderId as String?,
      params: params == const $CopyWithPlaceholder() || params == null
          ? _value.params
          // ignore: cast_nullable_to_non_nullable
          : params as Map<String, Object>,
      createdAt: createdAt == const $CopyWithPlaceholder() || createdAt == null
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      readAt: readAt == const $CopyWithPlaceholder()
          ? _value.readAt
          // ignore: cast_nullable_to_non_nullable
          : readAt as DateTime?,
    );
  }
}

extension $NotificationCopyWith on Notification {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfNotification.copyWith(...)` or `instanceOfNotification.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotificationCWProxy get copyWith => _$NotificationCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Notification _$NotificationFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('Notification', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'type',
      'orderId',
      'params',
      'createdAt',
      'readAt',
    ],
  );
  final val = Notification(
    id: $checkedConvert('id', (v) => v as String),
    type: $checkedConvert('type', (v) => v as String),
    orderId: $checkedConvert('orderId', (v) => v as String?),
    params: $checkedConvert(
      'params',
      (v) =>
          (v as Map<String, dynamic>).map((k, e) => MapEntry(k, e as Object)),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    readAt: $checkedConvert(
      'readAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$NotificationToJson(Notification instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'orderId': instance.orderId,
      'params': instance.params,
      'createdAt': instance.createdAt.toIso8601String(),
      'readAt': instance.readAt?.toIso8601String(),
    };
