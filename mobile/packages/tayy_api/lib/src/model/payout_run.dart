//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'payout_run.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PayoutRun {
  /// Returns a new [PayoutRun] instance.
  PayoutRun({required this.cutoffAt});

  @JsonKey(name: r'cutoffAt', required: true, includeIfNull: false)
  final DateTime cutoffAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PayoutRun && other.cutoffAt == cutoffAt;

  @override
  int get hashCode => cutoffAt.hashCode;

  factory PayoutRun.fromJson(Map<String, dynamic> json) =>
      _$PayoutRunFromJson(json);

  Map<String, dynamic> toJson() => _$PayoutRunToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
