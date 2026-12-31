//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'issue.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Issue {
  /// Returns a new [Issue] instance.
  Issue({
    required this.id,

    required this.number,

    required this.orderCode,

    required this.type,

    required this.status,

    required this.resolution,

    required this.refundAmount,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'number', required: true, includeIfNull: false)
  final int number;

  @JsonKey(name: r'orderCode', required: true, includeIfNull: false)
  final String orderCode;

  @JsonKey(name: r'type', required: true, includeIfNull: false)
  final String type;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: IssueStatusEnum.unknownDefaultOpenApi,
  )
  final IssueStatusEnum status;

  @JsonKey(name: r'resolution', required: true, includeIfNull: true)
  final String? resolution;

  // minimum: 0
  @JsonKey(name: r'refundAmount', required: true, includeIfNull: true)
  final int? refundAmount;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Issue &&
          other.id == id &&
          other.number == number &&
          other.orderCode == orderCode &&
          other.type == type &&
          other.status == status &&
          other.resolution == resolution &&
          other.refundAmount == refundAmount &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      number.hashCode +
      orderCode.hashCode +
      type.hashCode +
      status.hashCode +
      (resolution == null ? 0 : resolution.hashCode) +
      (refundAmount == null ? 0 : refundAmount.hashCode) +
      createdAt.hashCode;

  factory Issue.fromJson(Map<String, dynamic> json) => _$IssueFromJson(json);

  Map<String, dynamic> toJson() => _$IssueToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum IssueStatusEnum {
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

  const IssueStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
