//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'new_pin.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NewPin {
  /// Returns a new [NewPin] instance.
  NewPin({required this.userId, required this.temporaryPin});

  @JsonKey(name: r'userId', required: true, includeIfNull: false)
  final String userId;

  @JsonKey(name: r'temporaryPin', required: true, includeIfNull: false)
  final String temporaryPin;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NewPin &&
          other.userId == userId &&
          other.temporaryPin == temporaryPin;

  @override
  int get hashCode => userId.hashCode + temporaryPin.hashCode;

  factory NewPin.fromJson(Map<String, dynamic> json) => _$NewPinFromJson(json);

  Map<String, dynamic> toJson() => _$NewPinToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
