//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'deliver_done.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeliverDone {
  /// Returns a new [DeliverDone] instance.
  DeliverDone({
    required this.method,

    required this.amount,

    this.reference,

    required this.occurredAt,
  });

  @JsonKey(
    name: r'method',
    required: true,
    includeIfNull: false,
    unknownEnumValue: DeliverDoneMethodEnum.unknownDefaultOpenApi,
  )
  final DeliverDoneMethodEnum method;

  /// Must equal the amount due.
  // minimum: 0
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final int amount;

  /// Bankily reference, when paid by transfer at the door.
  @JsonKey(name: r'reference', required: false, includeIfNull: false)
  final String? reference;

  @JsonKey(name: r'occurredAt', required: true, includeIfNull: false)
  final DateTime occurredAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeliverDone &&
          other.method == method &&
          other.amount == amount &&
          other.reference == reference &&
          other.occurredAt == occurredAt;

  @override
  int get hashCode =>
      method.hashCode +
      amount.hashCode +
      (reference == null ? 0 : reference.hashCode) +
      occurredAt.hashCode;

  factory DeliverDone.fromJson(Map<String, dynamic> json) =>
      _$DeliverDoneFromJson(json);

  Map<String, dynamic> toJson() => _$DeliverDoneToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum DeliverDoneMethodEnum {
  @JsonValue(r'cash')
  cash(r'cash'),
  @JsonValue(r'bankily')
  bankily(r'bankily'),
  @JsonValue(r'already_paid')
  alreadyPaid(r'already_paid'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const DeliverDoneMethodEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
