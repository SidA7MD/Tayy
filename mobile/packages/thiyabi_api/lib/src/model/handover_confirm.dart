//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'handover_confirm.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HandoverConfirm {
  /// Returns a new [HandoverConfirm] instance.
  HandoverConfirm({required this.counted});

  // minimum: 0
  @JsonKey(name: r'counted', required: true, includeIfNull: false)
  final int counted;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HandoverConfirm && other.counted == counted;

  @override
  int get hashCode => counted.hashCode;

  factory HandoverConfirm.fromJson(Map<String, dynamic> json) =>
      _$HandoverConfirmFromJson(json);

  Map<String, dynamic> toJson() => _$HandoverConfirmToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
