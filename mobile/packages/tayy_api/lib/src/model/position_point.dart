//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'position_point.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PositionPoint {
  /// Returns a new [PositionPoint] instance.
  PositionPoint({
    required this.lat,

    required this.lng,

    required this.accuracyM,

    this.heading,

    this.speedMps,

    required this.recordedAt,
  });

  // minimum: -90
  // maximum: 90
  @JsonKey(name: r'lat', required: true, includeIfNull: false)
  final num lat;

  // minimum: -180
  // maximum: 180
  @JsonKey(name: r'lng', required: true, includeIfNull: false)
  final num lng;

  @JsonKey(name: r'accuracyM', required: true, includeIfNull: false)
  final num accuracyM;

  @JsonKey(name: r'heading', required: false, includeIfNull: false)
  final num? heading;

  @JsonKey(name: r'speedMps', required: false, includeIfNull: false)
  final num? speedMps;

  @JsonKey(name: r'recordedAt', required: true, includeIfNull: false)
  final DateTime recordedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PositionPoint &&
          other.lat == lat &&
          other.lng == lng &&
          other.accuracyM == accuracyM &&
          other.heading == heading &&
          other.speedMps == speedMps &&
          other.recordedAt == recordedAt;

  @override
  int get hashCode =>
      lat.hashCode +
      lng.hashCode +
      accuracyM.hashCode +
      (heading == null ? 0 : heading.hashCode) +
      (speedMps == null ? 0 : speedMps.hashCode) +
      recordedAt.hashCode;

  factory PositionPoint.fromJson(Map<String, dynamic> json) =>
      _$PositionPointFromJson(json);

  Map<String, dynamic> toJson() => _$PositionPointToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
