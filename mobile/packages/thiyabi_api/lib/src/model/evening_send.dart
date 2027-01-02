//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'evening_send.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EveningSend {
  /// Returns a new [EveningSend] instance.
  EveningSend({this.laundryId, this.driverId, this.acceptOverCapacity});

  @JsonKey(name: r'laundryId', required: false, includeIfNull: false)
  final String? laundryId;

  @JsonKey(name: r'driverId', required: false, includeIfNull: false)
  final String? driverId;

  @JsonKey(name: r'acceptOverCapacity', required: false, includeIfNull: false)
  final bool? acceptOverCapacity;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EveningSend &&
          other.laundryId == laundryId &&
          other.driverId == driverId &&
          other.acceptOverCapacity == acceptOverCapacity;

  @override
  int get hashCode =>
      (laundryId == null ? 0 : laundryId.hashCode) +
      (driverId == null ? 0 : driverId.hashCode) +
      acceptOverCapacity.hashCode;

  factory EveningSend.fromJson(Map<String, dynamic> json) =>
      _$EveningSendFromJson(json);

  Map<String, dynamic> toJson() => _$EveningSendToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
