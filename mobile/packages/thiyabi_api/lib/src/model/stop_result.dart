//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/stop.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'stop_result.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StopResult {
  /// Returns a new [StopResult] instance.
  StopResult({
    required this.stop,

    required this.cashOnHand,

    required this.remaining,

    required this.nextStopId,
  });

  @JsonKey(name: r'stop', required: true, includeIfNull: false)
  final Stop stop;

  // minimum: 0
  @JsonKey(name: r'cashOnHand', required: true, includeIfNull: false)
  final int cashOnHand;

  @JsonKey(name: r'remaining', required: true, includeIfNull: false)
  final int remaining;

  @JsonKey(name: r'nextStopId', required: true, includeIfNull: true)
  final String? nextStopId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StopResult &&
          other.stop == stop &&
          other.cashOnHand == cashOnHand &&
          other.remaining == remaining &&
          other.nextStopId == nextStopId;

  @override
  int get hashCode =>
      stop.hashCode +
      cashOnHand.hashCode +
      remaining.hashCode +
      (nextStopId == null ? 0 : nextStopId.hashCode);

  factory StopResult.fromJson(Map<String, dynamic> json) =>
      _$StopResultFromJson(json);

  Map<String, dynamic> toJson() => _$StopResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
