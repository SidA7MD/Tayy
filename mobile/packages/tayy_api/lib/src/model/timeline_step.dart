//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'timeline_step.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TimelineStep {
  /// Returns a new [TimelineStep] instance.
  TimelineStep({
    required this.step,

    required this.state,

    required this.at,

    required this.expectedBy,
  });

  @JsonKey(
    name: r'step',
    required: true,
    includeIfNull: false,
    unknownEnumValue: TimelineStepStepEnum.unknownDefaultOpenApi,
  )
  final TimelineStepStepEnum step;

  @JsonKey(
    name: r'state',
    required: true,
    includeIfNull: false,
    unknownEnumValue: TimelineStepStateEnum.unknownDefaultOpenApi,
  )
  final TimelineStepStateEnum state;

  @JsonKey(name: r'at', required: true, includeIfNull: true)
  final DateTime? at;

  @JsonKey(name: r'expectedBy', required: true, includeIfNull: true)
  final DateTime? expectedBy;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimelineStep &&
          other.step == step &&
          other.state == state &&
          other.at == at &&
          other.expectedBy == expectedBy;

  @override
  int get hashCode =>
      step.hashCode +
      state.hashCode +
      (at == null ? 0 : at.hashCode) +
      (expectedBy == null ? 0 : expectedBy.hashCode);

  factory TimelineStep.fromJson(Map<String, dynamic> json) =>
      _$TimelineStepFromJson(json);

  Map<String, dynamic> toJson() => _$TimelineStepToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum TimelineStepStepEnum {
  @JsonValue(r'picked_up')
  pickedUp(r'picked_up'),
  @JsonValue(r'counted')
  counted(r'counted'),
  @JsonValue(r'washing')
  washing(r'washing'),
  @JsonValue(r'ready')
  ready(r'ready'),
  @JsonValue(r'delivered')
  delivered(r'delivered'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const TimelineStepStepEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum TimelineStepStateEnum {
  @JsonValue(r'done')
  done(r'done'),
  @JsonValue(r'current')
  current(r'current'),
  @JsonValue(r'next')
  next(r'next'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const TimelineStepStateEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
