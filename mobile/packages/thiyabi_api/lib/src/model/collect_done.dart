//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'collect_done.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CollectDone {
  /// Returns a new [CollectDone] instance.
  CollectDone({
    required this.bagLetters,

    required this.code,

    required this.occurredAt,
  });

  @JsonKey(name: r'bagLetters', required: true, includeIfNull: false)
  final List<String> bagLetters;

  /// The laundry's code. On one visit, the code of any order that he takes there.
  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'occurredAt', required: true, includeIfNull: false)
  final DateTime occurredAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CollectDone &&
          other.bagLetters == bagLetters &&
          other.code == code &&
          other.occurredAt == occurredAt;

  @override
  int get hashCode => bagLetters.hashCode + code.hashCode + occurredAt.hashCode;

  factory CollectDone.fromJson(Map<String, dynamic> json) =>
      _$CollectDoneFromJson(json);

  Map<String, dynamic> toJson() => _$CollectDoneToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
