//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/name.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'laundry_me.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LaundryMe {
  /// Returns a new [LaundryMe] instance.
  LaundryMe({
    required this.id,

    required this.name,

    required this.acceptingJobs,

    required this.dailyCapacity,

    required this.loadToday,

    required this.warnAt,

    required this.visitAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final Name name;

  @JsonKey(name: r'acceptingJobs', required: true, includeIfNull: false)
  final bool acceptingJobs;

  /// Pieces a day.
  @JsonKey(name: r'dailyCapacity', required: true, includeIfNull: false)
  final int dailyCapacity;

  @JsonKey(name: r'loadToday', required: true, includeIfNull: false)
  final int loadToday;

  /// From this hour today, what is not ready worries the team.
  @JsonKey(name: r'warnAt', required: true, includeIfNull: true)
  final DateTime? warnAt;

  /// When the driver should come today.
  @JsonKey(name: r'visitAt', required: true, includeIfNull: true)
  final DateTime? visitAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LaundryMe &&
          other.id == id &&
          other.name == name &&
          other.acceptingJobs == acceptingJobs &&
          other.dailyCapacity == dailyCapacity &&
          other.loadToday == loadToday &&
          other.warnAt == warnAt &&
          other.visitAt == visitAt;

  @override
  int get hashCode =>
      id.hashCode +
      name.hashCode +
      acceptingJobs.hashCode +
      dailyCapacity.hashCode +
      loadToday.hashCode +
      (warnAt == null ? 0 : warnAt.hashCode) +
      (visitAt == null ? 0 : visitAt.hashCode);

  factory LaundryMe.fromJson(Map<String, dynamic> json) =>
      _$LaundryMeFromJson(json);

  Map<String, dynamic> toJson() => _$LaundryMeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
