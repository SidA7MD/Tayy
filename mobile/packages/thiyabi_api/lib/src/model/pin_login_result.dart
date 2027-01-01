//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/tokens.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pin_login_result.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PinLoginResult {
  /// Returns a new [PinLoginResult] instance.
  PinLoginResult({required this.tokens, required this.mustChangePin});

  @JsonKey(name: r'tokens', required: true, includeIfNull: false)
  final Tokens tokens;

  @JsonKey(name: r'mustChangePin', required: true, includeIfNull: false)
  final bool mustChangePin;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PinLoginResult &&
          other.tokens == tokens &&
          other.mustChangePin == mustChangePin;

  @override
  int get hashCode => tokens.hashCode + mustChangePin.hashCode;

  factory PinLoginResult.fromJson(Map<String, dynamic> json) =>
      _$PinLoginResultFromJson(json);

  Map<String, dynamic> toJson() => _$PinLoginResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
