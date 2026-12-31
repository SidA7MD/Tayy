//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'delivery_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeliveryInput {
  /// Returns a new [DeliveryInput] instance.
  DeliveryInput({required this.driverId, required this.day});

  @JsonKey(name: r'driverId', required: true, includeIfNull: false)
  final String driverId;

  @JsonKey(name: r'day', required: true, includeIfNull: false)
  final DateTime day;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeliveryInput && other.driverId == driverId && other.day == day;

  @override
  int get hashCode => driverId.hashCode + day.hashCode;

  factory DeliveryInput.fromJson(Map<String, dynamic> json) =>
      _$DeliveryInputFromJson(json);

  Map<String, dynamic> toJson() => _$DeliveryInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
