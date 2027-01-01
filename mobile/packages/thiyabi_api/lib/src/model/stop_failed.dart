//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'stop_failed.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StopFailed {
  /// Returns a new [StopFailed] instance.
  StopFailed({
    required this.reason,

    this.note,

    this.fileIds,

    required this.occurredAt,
  });

  @JsonKey(
    name: r'reason',
    required: true,
    includeIfNull: false,
    unknownEnumValue: StopFailedReasonEnum.unknownDefaultOpenApi,
  )
  final StopFailedReasonEnum reason;

  @JsonKey(name: r'note', required: false, includeIfNull: false)
  final String? note;

  @JsonKey(name: r'fileIds', required: false, includeIfNull: false)
  final List<String>? fileIds;

  @JsonKey(name: r'occurredAt', required: true, includeIfNull: false)
  final DateTime occurredAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StopFailed &&
          other.reason == reason &&
          other.note == note &&
          other.fileIds == fileIds &&
          other.occurredAt == occurredAt;

  @override
  int get hashCode =>
      reason.hashCode +
      (note == null ? 0 : note.hashCode) +
      fileIds.hashCode +
      occurredAt.hashCode;

  factory StopFailed.fromJson(Map<String, dynamic> json) =>
      _$StopFailedFromJson(json);

  Map<String, dynamic> toJson() => _$StopFailedToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum StopFailedReasonEnum {
  @JsonValue(r'no_answer')
  noAnswer(r'no_answer'),
  @JsonValue(r'absent')
  absent(r'absent'),
  @JsonValue(r'refused')
  refused(r'refused'),
  @JsonValue(r'wrong_address')
  wrongAddress(r'wrong_address'),
  @JsonValue(r'laundry_closed')
  laundryClosed(r'laundry_closed'),
  @JsonValue(r'bag_mismatch')
  bagMismatch(r'bag_mismatch'),
  @JsonValue(r'vehicle')
  vehicle(r'vehicle'),
  @JsonValue(r'other')
  other(r'other'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const StopFailedReasonEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
