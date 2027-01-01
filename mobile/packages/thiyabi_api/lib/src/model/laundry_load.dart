//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'laundry_load.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LaundryLoad {
  /// Returns a new [LaundryLoad] instance.
  LaundryLoad({
    required this.id,

    required this.name,

    required this.load,

    required this.capacity,

    required this.acceptingJobs,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'load', required: true, includeIfNull: false)
  final int load;

  @JsonKey(name: r'capacity', required: true, includeIfNull: false)
  final int capacity;

  @JsonKey(name: r'acceptingJobs', required: true, includeIfNull: false)
  final bool acceptingJobs;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LaundryLoad &&
          other.id == id &&
          other.name == name &&
          other.load == load &&
          other.capacity == capacity &&
          other.acceptingJobs == acceptingJobs;

  @override
  int get hashCode =>
      id.hashCode +
      name.hashCode +
      load.hashCode +
      capacity.hashCode +
      acceptingJobs.hashCode;

  factory LaundryLoad.fromJson(Map<String, dynamic> json) =>
      _$LaundryLoadFromJson(json);

  Map<String, dynamic> toJson() => _$LaundryLoadToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
