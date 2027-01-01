//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'laundry_user.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LaundryUser {
  /// Returns a new [LaundryUser] instance.
  LaundryUser({
    required this.id,

    required this.fullName,

    required this.phone,

    required this.mustChangePin,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'fullName', required: true, includeIfNull: false)
  final String fullName;

  @JsonKey(name: r'phone', required: true, includeIfNull: false)
  final String phone;

  /// The PIN that was handed over has not been changed yet.
  @JsonKey(name: r'mustChangePin', required: true, includeIfNull: false)
  final bool mustChangePin;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LaundryUser &&
          other.id == id &&
          other.fullName == fullName &&
          other.phone == phone &&
          other.mustChangePin == mustChangePin;

  @override
  int get hashCode =>
      id.hashCode + fullName.hashCode + phone.hashCode + mustChangePin.hashCode;

  factory LaundryUser.fromJson(Map<String, dynamic> json) =>
      _$LaundryUserFromJson(json);

  Map<String, dynamic> toJson() => _$LaundryUserToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
