//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'bankily_pay_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BankilyPayInput {
  /// Returns a new [BankilyPayInput] instance.
  BankilyPayInput({required this.payerPhone, required this.passcode});

  @JsonKey(name: r'payerPhone', required: true, includeIfNull: false)
  final String payerPhone;

  @JsonKey(name: r'passcode', required: true, includeIfNull: false)
  final String passcode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BankilyPayInput &&
          other.payerPhone == payerPhone &&
          other.passcode == passcode;

  @override
  int get hashCode => payerPhone.hashCode + passcode.hashCode;

  factory BankilyPayInput.fromJson(Map<String, dynamic> json) =>
      _$BankilyPayInputFromJson(json);

  Map<String, dynamic> toJson() => _$BankilyPayInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
