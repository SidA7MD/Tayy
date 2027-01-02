//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/not_sent.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'evening_sent.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EveningSent {
  /// Returns a new [EveningSent] instance.
  EveningSent({required this.sent, required this.notSent});

  @JsonKey(name: r'sent', required: true, includeIfNull: false)
  final int sent;

  @JsonKey(name: r'notSent', required: true, includeIfNull: false)
  final List<NotSent> notSent;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EveningSent && other.sent == sent && other.notSent == notSent;

  @override
  int get hashCode => sent.hashCode + notSent.hashCode;

  factory EveningSent.fromJson(Map<String, dynamic> json) =>
      _$EveningSentFromJson(json);

  Map<String, dynamic> toJson() => _$EveningSentToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
