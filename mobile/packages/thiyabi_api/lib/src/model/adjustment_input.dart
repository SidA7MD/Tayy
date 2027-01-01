//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'adjustment_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdjustmentInput {
  /// Returns a new [AdjustmentInput] instance.
  AdjustmentInput({required this.amount, required this.reason});

  /// Negative takes money off.
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final int amount;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdjustmentInput &&
          other.amount == amount &&
          other.reason == reason;

  @override
  int get hashCode => amount.hashCode + reason.hashCode;

  factory AdjustmentInput.fromJson(Map<String, dynamic> json) =>
      _$AdjustmentInputFromJson(json);

  Map<String, dynamic> toJson() => _$AdjustmentInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
