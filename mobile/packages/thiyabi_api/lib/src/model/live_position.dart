//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/point.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'live_position.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LivePosition {
  /// Returns a new [LivePosition] instance.
  LivePosition({
    required this.driverId,

    required this.name,

    required this.position,

    required this.at,

    required this.currentStopId,
  });

  @JsonKey(name: r'driverId', required: true, includeIfNull: false)
  final String driverId;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'position', required: true, includeIfNull: false)
  final Point position;

  @JsonKey(name: r'at', required: true, includeIfNull: false)
  final DateTime at;

  @JsonKey(name: r'currentStopId', required: true, includeIfNull: true)
  final String? currentStopId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LivePosition &&
          other.driverId == driverId &&
          other.name == name &&
          other.position == position &&
          other.at == at &&
          other.currentStopId == currentStopId;

  @override
  int get hashCode =>
      driverId.hashCode +
      name.hashCode +
      position.hashCode +
      at.hashCode +
      (currentStopId == null ? 0 : currentStopId.hashCode);

  factory LivePosition.fromJson(Map<String, dynamic> json) =>
      _$LivePositionFromJson(json);

  Map<String, dynamic> toJson() => _$LivePositionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
