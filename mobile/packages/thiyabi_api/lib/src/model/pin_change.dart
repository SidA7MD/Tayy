//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pin_change.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PinChange {
  /// Returns a new [PinChange] instance.
  PinChange({required this.currentPin, required this.newPin});

  @JsonKey(name: r'currentPin', required: true, includeIfNull: false)
  final String currentPin;

  @JsonKey(name: r'newPin', required: true, includeIfNull: false)
  final String newPin;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PinChange &&
          other.currentPin == currentPin &&
          other.newPin == newPin;

  @override
  int get hashCode => currentPin.hashCode + newPin.hashCode;

  factory PinChange.fromJson(Map<String, dynamic> json) =>
      _$PinChangeFromJson(json);

  Map<String, dynamic> toJson() => _$PinChangeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
