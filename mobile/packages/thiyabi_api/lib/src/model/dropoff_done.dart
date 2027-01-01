//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'dropoff_done.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DropoffDone {
  /// Returns a new [DropoffDone] instance.
  DropoffDone({required this.bagLetters, required this.occurredAt});

  @JsonKey(name: r'bagLetters', required: true, includeIfNull: false)
  final List<String> bagLetters;

  @JsonKey(name: r'occurredAt', required: true, includeIfNull: false)
  final DateTime occurredAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DropoffDone &&
          other.bagLetters == bagLetters &&
          other.occurredAt == occurredAt;

  @override
  int get hashCode => bagLetters.hashCode + occurredAt.hashCode;

  factory DropoffDone.fromJson(Map<String, dynamic> json) =>
      _$DropoffDoneFromJson(json);

  Map<String, dynamic> toJson() => _$DropoffDoneToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
