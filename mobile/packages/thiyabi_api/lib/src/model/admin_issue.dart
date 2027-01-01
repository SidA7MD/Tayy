//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/admin_order_row.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_issue.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminIssue {
  /// Returns a new [AdminIssue] instance.
  AdminIssue({
    required this.id,

    required this.number,

    required this.order,

    required this.source_,

    required this.type,

    required this.description,

    required this.pieces,

    required this.photos,

    required this.blocksOrder,

    required this.status,

    required this.assignedTo,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'number', required: true, includeIfNull: false)
  final int number;

  @JsonKey(name: r'order', required: true, includeIfNull: false)
  final AdminOrderRow order;

  @JsonKey(
    name: r'source',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AdminIssueSource_Enum.unknownDefaultOpenApi,
  )
  final AdminIssueSource_Enum source_;

  @JsonKey(name: r'type', required: true, includeIfNull: false)
  final String type;

  @JsonKey(name: r'description', required: true, includeIfNull: true)
  final String? description;

  @JsonKey(name: r'pieces', required: true, includeIfNull: true)
  final int? pieces;

  @JsonKey(name: r'photos', required: true, includeIfNull: false)
  final List<String> photos;

  @JsonKey(name: r'blocksOrder', required: true, includeIfNull: false)
  final bool blocksOrder;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AdminIssueStatusEnum.unknownDefaultOpenApi,
  )
  final AdminIssueStatusEnum status;

  @JsonKey(name: r'assignedTo', required: true, includeIfNull: true)
  final String? assignedTo;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminIssue &&
          other.id == id &&
          other.number == number &&
          other.order == order &&
          other.source_ == source_ &&
          other.type == type &&
          other.description == description &&
          other.pieces == pieces &&
          other.photos == photos &&
          other.blocksOrder == blocksOrder &&
          other.status == status &&
          other.assignedTo == assignedTo &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      number.hashCode +
      order.hashCode +
      source_.hashCode +
      type.hashCode +
      (description == null ? 0 : description.hashCode) +
      (pieces == null ? 0 : pieces.hashCode) +
      photos.hashCode +
      blocksOrder.hashCode +
      status.hashCode +
      (assignedTo == null ? 0 : assignedTo.hashCode) +
      createdAt.hashCode;

  factory AdminIssue.fromJson(Map<String, dynamic> json) =>
      _$AdminIssueFromJson(json);

  Map<String, dynamic> toJson() => _$AdminIssueToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminIssueSource_Enum {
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

  const AdminIssueSource_Enum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum AdminIssueStatusEnum {
  @JsonValue(r'open')
  open(r'open'),
  @JsonValue(r'in_progress')
  inProgress(r'in_progress'),
  @JsonValue(r'resolved')
  resolved(r'resolved'),
  @JsonValue(r'rejected')
  rejected(r'rejected'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminIssueStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
