//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'payout_paid.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PayoutPaid {
  /// Returns a new [PayoutPaid] instance.
  PayoutPaid({required this.reference});

  @JsonKey(name: r'reference', required: true, includeIfNull: false)
  final String reference;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PayoutPaid && other.reference == reference;

  @override
  int get hashCode => reference.hashCode;

  factory PayoutPaid.fromJson(Map<String, dynamic> json) =>
      _$PayoutPaidFromJson(json);

  Map<String, dynamic> toJson() => _$PayoutPaidToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
