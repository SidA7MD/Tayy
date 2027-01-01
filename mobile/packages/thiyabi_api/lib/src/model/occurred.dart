//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/point.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'occurred.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Occurred {
  /// Returns a new [Occurred] instance.
  Occurred({required this.occurredAt, this.location});

  /// Phone time when it happened, for actions done offline.
  @JsonKey(name: r'occurredAt', required: true, includeIfNull: false)
  final DateTime occurredAt;

  @JsonKey(name: r'location', required: false, includeIfNull: false)
  final Point? location;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Occurred &&
          other.occurredAt == occurredAt &&
          other.location == location;

  @override
  int get hashCode =>
      occurredAt.hashCode + (location == null ? 0 : location.hashCode);

  factory Occurred.fromJson(Map<String, dynamic> json) =>
      _$OccurredFromJson(json);

  Map<String, dynamic> toJson() => _$OccurredToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
