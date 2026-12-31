//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'payment_check.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PaymentCheck {
  /// Returns a new [PaymentCheck] instance.
  PaymentCheck({required this.found, this.note});

  @JsonKey(name: r'found', required: true, includeIfNull: false)
  final bool found;

  @JsonKey(name: r'note', required: false, includeIfNull: false)
  final String? note;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentCheck && other.found == found && other.note == note;

  @override
  int get hashCode => found.hashCode + (note == null ? 0 : note.hashCode);

  factory PaymentCheck.fromJson(Map<String, dynamic> json) =>
      _$PaymentCheckFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentCheckToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
