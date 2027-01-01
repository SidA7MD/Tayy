//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'tracked_driver.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TrackedDriver {
  /// Returns a new [TrackedDriver] instance.
  TrackedDriver({
    required this.firstName,

    required this.vehicle,

    required this.phone,

    required this.photoUrl,
  });

  @JsonKey(name: r'firstName', required: true, includeIfNull: false)
  final String firstName;

  @JsonKey(name: r'vehicle', required: true, includeIfNull: false)
  final String vehicle;

  @JsonKey(name: r'phone', required: true, includeIfNull: false)
  final String phone;

  @JsonKey(name: r'photoUrl', required: true, includeIfNull: true)
  final String? photoUrl;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrackedDriver &&
          other.firstName == firstName &&
          other.vehicle == vehicle &&
          other.phone == phone &&
          other.photoUrl == photoUrl;

  @override
  int get hashCode =>
      firstName.hashCode +
      vehicle.hashCode +
      phone.hashCode +
      (photoUrl == null ? 0 : photoUrl.hashCode);

  factory TrackedDriver.fromJson(Map<String, dynamic> json) =>
      _$TrackedDriverFromJson(json);

  Map<String, dynamic> toJson() => _$TrackedDriverToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
