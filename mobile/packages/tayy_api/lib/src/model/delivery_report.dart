//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'delivery_report.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeliveryReport {
  /// Returns a new [DeliveryReport] instance.
  DeliveryReport({required this.messageId, required this.status});

  @JsonKey(name: r'messageId', required: true, includeIfNull: false)
  final String messageId;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final String status;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeliveryReport &&
          other.messageId == messageId &&
          other.status == status;

  @override
  int get hashCode => messageId.hashCode + status.hashCode;

  factory DeliveryReport.fromJson(Map<String, dynamic> json) =>
      _$DeliveryReportFromJson(json);

  Map<String, dynamic> toJson() => _$DeliveryReportToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
