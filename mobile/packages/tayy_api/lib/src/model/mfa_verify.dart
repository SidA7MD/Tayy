//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'mfa_verify.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MfaVerify {
  /// Returns a new [MfaVerify] instance.
  MfaVerify({required this.mfaToken, required this.code});

  @JsonKey(name: r'mfaToken', required: true, includeIfNull: false)
  final String mfaToken;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MfaVerify && other.mfaToken == mfaToken && other.code == code;

  @override
  int get hashCode => mfaToken.hashCode + code.hashCode;

  factory MfaVerify.fromJson(Map<String, dynamic> json) =>
      _$MfaVerifyFromJson(json);

  Map<String, dynamic> toJson() => _$MfaVerifyToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
