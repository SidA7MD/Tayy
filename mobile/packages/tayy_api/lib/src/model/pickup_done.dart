//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pickup_done.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PickupDone {
  /// Returns a new [PickupDone] instance.
  PickupDone({
    required this.bagLetters,

    this.code,

    this.codeMissingReason,

    required this.occurredAt,
  });

  @JsonKey(name: r'bagLetters', required: true, includeIfNull: false)
  final List<String> bagLetters;

  /// The customer's code.
  @JsonKey(name: r'code', required: false, includeIfNull: false)
  final String? code;

  /// Only when there is no code. Opens an issue.
  @JsonKey(
    name: r'codeMissingReason',
    required: false,
    includeIfNull: false,
    unknownEnumValue: PickupDoneCodeMissingReasonEnum.unknownDefaultOpenApi,
  )
  final PickupDoneCodeMissingReasonEnum? codeMissingReason;

  @JsonKey(name: r'occurredAt', required: true, includeIfNull: false)
  final DateTime occurredAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PickupDone &&
          other.bagLetters == bagLetters &&
          other.code == code &&
          other.codeMissingReason == codeMissingReason &&
          other.occurredAt == occurredAt;

  @override
  int get hashCode =>
      bagLetters.hashCode +
      (code == null ? 0 : code.hashCode) +
      (codeMissingReason == null ? 0 : codeMissingReason.hashCode) +
      occurredAt.hashCode;

  factory PickupDone.fromJson(Map<String, dynamic> json) =>
      _$PickupDoneFromJson(json);

  Map<String, dynamic> toJson() => _$PickupDoneToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// Only when there is no code. Opens an issue.
enum PickupDoneCodeMissingReasonEnum {
  @JsonValue(r'no_phone')
  noPhone(r'no_phone'),
  @JsonValue(r'refused')
  refused(r'refused'),
  @JsonValue(r'other')
  other(r'other'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const PickupDoneCodeMissingReasonEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
