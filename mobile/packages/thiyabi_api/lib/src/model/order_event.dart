//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'order_event.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OrderEvent {
  /// Returns a new [OrderEvent] instance.
  OrderEvent({
    required this.id,

    required this.type,

    required this.fromStatus,

    required this.toStatus,

    required this.actor,

    required this.actorKind,

    required this.data,

    required this.at,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'type', required: true, includeIfNull: false)
  final String type;

  @JsonKey(name: r'fromStatus', required: true, includeIfNull: true)
  final String? fromStatus;

  @JsonKey(name: r'toStatus', required: true, includeIfNull: true)
  final String? toStatus;

  @JsonKey(name: r'actor', required: true, includeIfNull: false)
  final String actor;

  @JsonKey(
    name: r'actorKind',
    required: true,
    includeIfNull: false,
    unknownEnumValue: OrderEventActorKindEnum.unknownDefaultOpenApi,
  )
  final OrderEventActorKindEnum actorKind;

  @JsonKey(name: r'data', required: true, includeIfNull: false)
  final Map<String, Object> data;

  @JsonKey(name: r'at', required: true, includeIfNull: false)
  final DateTime at;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderEvent &&
          other.id == id &&
          other.type == type &&
          other.fromStatus == fromStatus &&
          other.toStatus == toStatus &&
          other.actor == actor &&
          other.actorKind == actorKind &&
          other.data == data &&
          other.at == at;

  @override
  int get hashCode =>
      id.hashCode +
      type.hashCode +
      (fromStatus == null ? 0 : fromStatus.hashCode) +
      (toStatus == null ? 0 : toStatus.hashCode) +
      actor.hashCode +
      actorKind.hashCode +
      data.hashCode +
      at.hashCode;

  factory OrderEvent.fromJson(Map<String, dynamic> json) =>
      _$OrderEventFromJson(json);

  Map<String, dynamic> toJson() => _$OrderEventToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum OrderEventActorKindEnum {
  @JsonValue(r'customer')
  customer(r'customer'),
  @JsonValue(r'driver')
  driver(r'driver'),
  @JsonValue(r'laundry')
  laundry(r'laundry'),
  @JsonValue(r'admin')
  admin(r'admin'),
  @JsonValue(r'system')
  system(r'system'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const OrderEventActorKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
