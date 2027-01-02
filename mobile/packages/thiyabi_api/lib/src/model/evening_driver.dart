//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'evening_driver.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EveningDriver {
  /// Returns a new [EveningDriver] instance.
  EveningDriver({
    required this.id,

    required this.name,

    required this.onDuty,

    required this.left,

    required this.lastVisit,

    required this.tooLong,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'onDuty', required: true, includeIfNull: false)
  final bool onDuty;

  @JsonKey(name: r'left', required: true, includeIfNull: false)
  final int left;

  @JsonKey(name: r'lastVisit', required: true, includeIfNull: true)
  final DateTime? lastVisit;

  /// The last customer would be served after the end of the evening.
  @JsonKey(name: r'tooLong', required: true, includeIfNull: false)
  final bool tooLong;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EveningDriver &&
          other.id == id &&
          other.name == name &&
          other.onDuty == onDuty &&
          other.left == left &&
          other.lastVisit == lastVisit &&
          other.tooLong == tooLong;

  @override
  int get hashCode =>
      id.hashCode +
      name.hashCode +
      onDuty.hashCode +
      left.hashCode +
      (lastVisit == null ? 0 : lastVisit.hashCode) +
      tooLong.hashCode;

  factory EveningDriver.fromJson(Map<String, dynamic> json) =>
      _$EveningDriverFromJson(json);

  Map<String, dynamic> toJson() => _$EveningDriverToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
