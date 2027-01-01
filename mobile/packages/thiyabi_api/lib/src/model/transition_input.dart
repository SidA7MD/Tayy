//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/item_input.dart';
import 'package:thiyabi_api/src/model/deliver_done.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'transition_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TransitionInput {
  /// Returns a new [TransitionInput] instance.
  TransitionInput({
    required this.to,

    required this.reason,

    this.items,

    this.payment,
  });

  @JsonKey(
    name: r'to',
    required: true,
    includeIfNull: false,
    unknownEnumValue: TransitionInputToEnum.unknownDefaultOpenApi,
  )
  final TransitionInputToEnum to;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  /// Required when going to `washing` without a count.
  @JsonKey(name: r'items', required: false, includeIfNull: false)
  final List<ItemInput>? items;

  /// Required when going to `delivered`.
  @JsonKey(name: r'payment', required: false, includeIfNull: false)
  final DeliverDone? payment;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransitionInput &&
          other.to == to &&
          other.reason == reason &&
          other.items == items &&
          other.payment == payment;

  @override
  int get hashCode =>
      to.hashCode + reason.hashCode + items.hashCode + payment.hashCode;

  factory TransitionInput.fromJson(Map<String, dynamic> json) =>
      _$TransitionInputFromJson(json);

  Map<String, dynamic> toJson() => _$TransitionInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum TransitionInputToEnum {
  @JsonValue(r'placed')
  placed(r'placed'),
  @JsonValue(r'dispatched')
  dispatched(r'dispatched'),
  @JsonValue(r'pickup_en_route')
  pickupEnRoute(r'pickup_en_route'),
  @JsonValue(r'picked_up')
  pickedUp(r'picked_up'),
  @JsonValue(r'at_laundry')
  atLaundry(r'at_laundry'),
  @JsonValue(r'washing')
  washing(r'washing'),
  @JsonValue(r'ready')
  ready(r'ready'),
  @JsonValue(r'out_for_delivery')
  outForDelivery(r'out_for_delivery'),
  @JsonValue(r'delivered')
  delivered(r'delivered'),
  @JsonValue(r'cancelled')
  cancelled(r'cancelled'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const TransitionInputToEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
