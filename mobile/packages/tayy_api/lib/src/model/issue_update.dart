//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'issue_update.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class IssueUpdate {
  /// Returns a new [IssueUpdate] instance.
  IssueUpdate({this.status, this.assignedTo, this.blocksOrder});

  @JsonKey(
    name: r'status',
    required: false,
    includeIfNull: false,
    unknownEnumValue: IssueUpdateStatusEnum.unknownDefaultOpenApi,
  )
  final IssueUpdateStatusEnum? status;

  @JsonKey(name: r'assignedTo', required: false, includeIfNull: false)
  final String? assignedTo;

  @JsonKey(name: r'blocksOrder', required: false, includeIfNull: false)
  final bool? blocksOrder;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IssueUpdate &&
          other.status == status &&
          other.assignedTo == assignedTo &&
          other.blocksOrder == blocksOrder;

  @override
  int get hashCode =>
      status.hashCode +
      (assignedTo == null ? 0 : assignedTo.hashCode) +
      blocksOrder.hashCode;

  factory IssueUpdate.fromJson(Map<String, dynamic> json) =>
      _$IssueUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$IssueUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum IssueUpdateStatusEnum {
  @JsonValue(r'open')
  open(r'open'),
  @JsonValue(r'in_progress')
  inProgress(r'in_progress'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const IssueUpdateStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
