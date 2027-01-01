// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_event.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OrderEventCWProxy {
  OrderEvent id(String id);

  OrderEvent type(String type);

  OrderEvent fromStatus(String? fromStatus);

  OrderEvent toStatus(String? toStatus);

  OrderEvent actor(String actor);

  OrderEvent actorKind(OrderEventActorKindEnum actorKind);

  OrderEvent data(Map<String, Object> data);

  OrderEvent at(DateTime at);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OrderEvent(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OrderEvent(...).copyWith(id: 12, name: "My name")
  /// ```
  OrderEvent call({
    String id,
    String type,
    String? fromStatus,
    String? toStatus,
    String actor,
    OrderEventActorKindEnum actorKind,
    Map<String, Object> data,
    DateTime at,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfOrderEvent.copyWith(...)` or call `instanceOfOrderEvent.copyWith.fieldName(value)` for a single field.
class _$OrderEventCWProxyImpl implements _$OrderEventCWProxy {
  const _$OrderEventCWProxyImpl(this._value);

  final OrderEvent _value;

  @override
  OrderEvent id(String id) => call(id: id);

  @override
  OrderEvent type(String type) => call(type: type);

  @override
  OrderEvent fromStatus(String? fromStatus) => call(fromStatus: fromStatus);

  @override
  OrderEvent toStatus(String? toStatus) => call(toStatus: toStatus);

  @override
  OrderEvent actor(String actor) => call(actor: actor);

  @override
  OrderEvent actorKind(OrderEventActorKindEnum actorKind) =>
      call(actorKind: actorKind);

  @override
  OrderEvent data(Map<String, Object> data) => call(data: data);

  @override
  OrderEvent at(DateTime at) => call(at: at);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OrderEvent(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OrderEvent(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  OrderEvent call({
    Object? id = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
    Object? fromStatus = const $CopyWithPlaceholder(),
    Object? toStatus = const $CopyWithPlaceholder(),
    Object? actor = const $CopyWithPlaceholder(),
    Object? actorKind = const $CopyWithPlaceholder(),
    Object? data = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
  }) {
    return OrderEvent(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      type: type == const $CopyWithPlaceholder() || type == null
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as String,
      fromStatus: fromStatus == const $CopyWithPlaceholder()
          ? _value.fromStatus
          // ignore: cast_nullable_to_non_nullable
          : fromStatus as String?,
      toStatus: toStatus == const $CopyWithPlaceholder()
          ? _value.toStatus
          // ignore: cast_nullable_to_non_nullable
          : toStatus as String?,
      actor: actor == const $CopyWithPlaceholder() || actor == null
          ? _value.actor
          // ignore: cast_nullable_to_non_nullable
          : actor as String,
      actorKind: actorKind == const $CopyWithPlaceholder() || actorKind == null
          ? _value.actorKind
          // ignore: cast_nullable_to_non_nullable
          : actorKind as OrderEventActorKindEnum,
      data: data == const $CopyWithPlaceholder() || data == null
          ? _value.data
          // ignore: cast_nullable_to_non_nullable
          : data as Map<String, Object>,
      at: at == const $CopyWithPlaceholder() || at == null
          ? _value.at
          // ignore: cast_nullable_to_non_nullable
          : at as DateTime,
    );
  }
}

extension $OrderEventCopyWith on OrderEvent {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfOrderEvent.copyWith(...)` or `instanceOfOrderEvent.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OrderEventCWProxy get copyWith => _$OrderEventCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderEvent _$OrderEventFromJson(Map<String, dynamic> json) => $checkedCreate(
  'OrderEvent',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'id',
        'type',
        'fromStatus',
        'toStatus',
        'actor',
        'actorKind',
        'data',
        'at',
      ],
    );
    final val = OrderEvent(
      id: $checkedConvert('id', (v) => v as String),
      type: $checkedConvert('type', (v) => v as String),
      fromStatus: $checkedConvert('fromStatus', (v) => v as String?),
      toStatus: $checkedConvert('toStatus', (v) => v as String?),
      actor: $checkedConvert('actor', (v) => v as String),
      actorKind: $checkedConvert(
        'actorKind',
        (v) => $enumDecode(
          _$OrderEventActorKindEnumEnumMap,
          v,
          unknownValue: OrderEventActorKindEnum.unknownDefaultOpenApi,
        ),
      ),
      data: $checkedConvert(
        'data',
        (v) =>
            (v as Map<String, dynamic>).map((k, e) => MapEntry(k, e as Object)),
      ),
      at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
    );
    return val;
  },
);

Map<String, dynamic> _$OrderEventToJson(OrderEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'fromStatus': instance.fromStatus,
      'toStatus': instance.toStatus,
      'actor': instance.actor,
      'actorKind': _$OrderEventActorKindEnumEnumMap[instance.actorKind]!,
      'data': instance.data,
      'at': instance.at.toIso8601String(),
    };

const _$OrderEventActorKindEnumEnumMap = {
  OrderEventActorKindEnum.customer: 'customer',
  OrderEventActorKindEnum.driver: 'driver',
  OrderEventActorKindEnum.laundry: 'laundry',
  OrderEventActorKindEnum.admin: 'admin',
  OrderEventActorKindEnum.system: 'system',
  OrderEventActorKindEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
