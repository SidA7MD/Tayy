//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/position_point.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'position_batch.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PositionBatch {
  /// Returns a new [PositionBatch] instance.
  PositionBatch({required this.points});

  @JsonKey(name: r'points', required: true, includeIfNull: false)
  final List<PositionPoint> points;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PositionBatch && other.points == points;

  @override
  int get hashCode => points.hashCode;

  factory PositionBatch.fromJson(Map<String, dynamic> json) =>
      _$PositionBatchFromJson(json);

  Map<String, dynamic> toJson() => _$PositionBatchToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
