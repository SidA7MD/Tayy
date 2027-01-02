//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/name.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'stop_summary.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StopSummary {
  /// Returns a new [StopSummary] instance.
  StopSummary({
    required this.id,

    required this.type,

    required this.status,

    required this.position,

    required this.title,

    required this.zone,

    required this.from,

    required this.to,

    required this.orderCode,

    required this.bags,

    required this.expectedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(
    name: r'type',
    required: true,
    includeIfNull: false,
    unknownEnumValue: StopSummaryTypeEnum.unknownDefaultOpenApi,
  )
  final StopSummaryTypeEnum type;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: StopSummaryStatusEnum.unknownDefaultOpenApi,
  )
  final StopSummaryStatusEnum status;

  @JsonKey(name: r'position', required: true, includeIfNull: false)
  final int position;

  /// Customer or laundry name.
  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'zone', required: true, includeIfNull: true)
  final Name? zone;

  @JsonKey(name: r'from', required: true, includeIfNull: true)
  final DateTime? from;

  @JsonKey(name: r'to', required: true, includeIfNull: true)
  final DateTime? to;

  @JsonKey(name: r'orderCode', required: true, includeIfNull: false)
  final String orderCode;

  @JsonKey(name: r'bags', required: true, includeIfNull: false)
  final int bags;

  @JsonKey(name: r'expectedAt', required: true, includeIfNull: true)
  final DateTime? expectedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StopSummary &&
          other.id == id &&
          other.type == type &&
          other.status == status &&
          other.position == position &&
          other.title == title &&
          other.zone == zone &&
          other.from == from &&
          other.to == to &&
          other.orderCode == orderCode &&
          other.bags == bags &&
          other.expectedAt == expectedAt;

  @override
  int get hashCode =>
      id.hashCode +
      type.hashCode +
      status.hashCode +
      position.hashCode +
      title.hashCode +
      (zone == null ? 0 : zone.hashCode) +
      (from == null ? 0 : from.hashCode) +
      (to == null ? 0 : to.hashCode) +
      orderCode.hashCode +
      bags.hashCode +
      (expectedAt == null ? 0 : expectedAt.hashCode);

  factory StopSummary.fromJson(Map<String, dynamic> json) =>
      _$StopSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$StopSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum StopSummaryTypeEnum {
  @JsonValue(r'pickup')
  pickup(r'pickup'),
  @JsonValue(r'laundry_dropoff')
  laundryDropoff(r'laundry_dropoff'),
  @JsonValue(r'laundry_collect')
  laundryCollect(r'laundry_collect'),
  @JsonValue(r'delivery')
  delivery(r'delivery'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const StopSummaryTypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum StopSummaryStatusEnum {
  @JsonValue(r'pending')
  pending(r'pending'),
  @JsonValue(r'en_route')
  enRoute(r'en_route'),
  @JsonValue(r'arrived')
  arrived(r'arrived'),
  @JsonValue(r'handed_over')
  handedOver(r'handed_over'),
  @JsonValue(r'done')
  done(r'done'),
  @JsonValue(r'failed')
  failed(r'failed'),
  @JsonValue(r'cancelled')
  cancelled(r'cancelled'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const StopSummaryStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
