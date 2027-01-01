//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'availability.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Availability {
  /// Returns a new [Availability] instance.
  Availability({required this.acceptingJobs});

  @JsonKey(name: r'acceptingJobs', required: true, includeIfNull: false)
  final bool acceptingJobs;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Availability && other.acceptingJobs == acceptingJobs;

  @override
  int get hashCode => acceptingJobs.hashCode;

  factory Availability.fromJson(Map<String, dynamic> json) =>
      _$AvailabilityFromJson(json);

  Map<String, dynamic> toJson() => _$AvailabilityToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
