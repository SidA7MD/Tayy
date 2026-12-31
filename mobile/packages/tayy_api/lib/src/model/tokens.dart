//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'tokens.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Tokens {
  /// Returns a new [Tokens] instance.
  Tokens({
    required this.accessToken,

    required this.expiresInSeconds,

    required this.refreshToken,
  });

  /// JWT, valid 15 minutes.
  @JsonKey(name: r'accessToken', required: true, includeIfNull: false)
  final String accessToken;

  @JsonKey(name: r'expiresInSeconds', required: true, includeIfNull: false)
  final int expiresInSeconds;

  /// Valid 60 days, one use.
  @JsonKey(name: r'refreshToken', required: true, includeIfNull: false)
  final String refreshToken;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Tokens &&
          other.accessToken == accessToken &&
          other.expiresInSeconds == expiresInSeconds &&
          other.refreshToken == refreshToken;

  @override
  int get hashCode =>
      accessToken.hashCode + expiresInSeconds.hashCode + refreshToken.hashCode;

  factory Tokens.fromJson(Map<String, dynamic> json) => _$TokensFromJson(json);

  Map<String, dynamic> toJson() => _$TokensToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
