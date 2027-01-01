//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'dispatch_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DispatchInput {
  /// Returns a new [DispatchInput] instance.
  DispatchInput({
    required this.laundryId,

    required this.driverId,

    this.acceptOverCapacity,
  });

  @JsonKey(name: r'laundryId', required: true, includeIfNull: false)
  final String laundryId;

  @JsonKey(name: r'driverId', required: true, includeIfNull: false)
  final String driverId;

  @JsonKey(name: r'acceptOverCapacity', required: false, includeIfNull: false)
  final bool? acceptOverCapacity;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DispatchInput &&
          other.laundryId == laundryId &&
          other.driverId == driverId &&
          other.acceptOverCapacity == acceptOverCapacity;

  @override
  int get hashCode =>
      laundryId.hashCode + driverId.hashCode + acceptOverCapacity.hashCode;

  factory DispatchInput.fromJson(Map<String, dynamic> json) =>
      _$DispatchInputFromJson(json);

  Map<String, dynamic> toJson() => _$DispatchInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
