//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'mfa_challenge.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MfaChallenge {
  /// Returns a new [MfaChallenge] instance.
  MfaChallenge({required this.mfaToken});

  @JsonKey(name: r'mfaToken', required: true, includeIfNull: false)
  final String mfaToken;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MfaChallenge && other.mfaToken == mfaToken;

  @override
  int get hashCode => mfaToken.hashCode;

  factory MfaChallenge.fromJson(Map<String, dynamic> json) =>
      _$MfaChallengeFromJson(json);

  Map<String, dynamic> toJson() => _$MfaChallengeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
