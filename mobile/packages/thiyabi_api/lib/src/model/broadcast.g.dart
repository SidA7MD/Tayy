// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'broadcast.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BroadcastCWProxy {
  Broadcast title(Name title);

  Broadcast body(Name body);

  Broadcast zoneIds(List<String>? zoneIds);

  Broadcast sendAt(DateTime? sendAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Broadcast(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Broadcast(...).copyWith(id: 12, name: "My name")
  /// ```
  Broadcast call({
    Name title,
    Name body,
    List<String>? zoneIds,
    DateTime? sendAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfBroadcast.copyWith(...)` or call `instanceOfBroadcast.copyWith.fieldName(value)` for a single field.
class _$BroadcastCWProxyImpl implements _$BroadcastCWProxy {
  const _$BroadcastCWProxyImpl(this._value);

  final Broadcast _value;

  @override
  Broadcast title(Name title) => call(title: title);

  @override
  Broadcast body(Name body) => call(body: body);

  @override
  Broadcast zoneIds(List<String>? zoneIds) => call(zoneIds: zoneIds);

  @override
  Broadcast sendAt(DateTime? sendAt) => call(sendAt: sendAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Broadcast(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Broadcast(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Broadcast call({
    Object? title = const $CopyWithPlaceholder(),
    Object? body = const $CopyWithPlaceholder(),
    Object? zoneIds = const $CopyWithPlaceholder(),
    Object? sendAt = const $CopyWithPlaceholder(),
  }) {
    return Broadcast(
      title: title == const $CopyWithPlaceholder() || title == null
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as Name,
      body: body == const $CopyWithPlaceholder() || body == null
          ? _value.body
          // ignore: cast_nullable_to_non_nullable
          : body as Name,
      zoneIds: zoneIds == const $CopyWithPlaceholder()
          ? _value.zoneIds
          // ignore: cast_nullable_to_non_nullable
          : zoneIds as List<String>?,
      sendAt: sendAt == const $CopyWithPlaceholder()
          ? _value.sendAt
          // ignore: cast_nullable_to_non_nullable
          : sendAt as DateTime?,
    );
  }
}

extension $BroadcastCopyWith on Broadcast {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfBroadcast.copyWith(...)` or `instanceOfBroadcast.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BroadcastCWProxy get copyWith => _$BroadcastCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Broadcast _$BroadcastFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Broadcast', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['title', 'body']);
      final val = Broadcast(
        title: $checkedConvert(
          'title',
          (v) => Name.fromJson(v as Map<String, dynamic>),
        ),
        body: $checkedConvert(
          'body',
          (v) => Name.fromJson(v as Map<String, dynamic>),
        ),
        zoneIds: $checkedConvert(
          'zoneIds',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
        sendAt: $checkedConvert(
          'sendAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BroadcastToJson(Broadcast instance) => <String, dynamic>{
  'title': instance.title.toJson(),
  'body': instance.body.toJson(),
  'zoneIds': ?instance.zoneIds,
  'sendAt': ?instance.sendAt?.toIso8601String(),
};
