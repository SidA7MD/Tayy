//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'evening_laundry.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EveningLaundry {
  /// Returns a new [EveningLaundry] instance.
  EveningLaundry({
    required this.id,

    required this.name,

    required this.phone,

    required this.toLeave,

    required this.bagsToLeave,

    required this.ready,

    required this.due,

    required this.notReady,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'phone', required: true, includeIfNull: false)
  final String phone;

  /// Orders.
  @JsonKey(name: r'toLeave', required: true, includeIfNull: false)
  final int toLeave;

  @JsonKey(name: r'bagsToLeave', required: true, includeIfNull: false)
  final int bagsToLeave;

  @JsonKey(name: r'ready', required: true, includeIfNull: false)
  final int ready;

  @JsonKey(name: r'due', required: true, includeIfNull: false)
  final int due;

  @JsonKey(name: r'notReady', required: true, includeIfNull: false)
  final List<String> notReady;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EveningLaundry &&
          other.id == id &&
          other.name == name &&
          other.phone == phone &&
          other.toLeave == toLeave &&
          other.bagsToLeave == bagsToLeave &&
          other.ready == ready &&
          other.due == due &&
          other.notReady == notReady;

  @override
  int get hashCode =>
      id.hashCode +
      name.hashCode +
      phone.hashCode +
      toLeave.hashCode +
      bagsToLeave.hashCode +
      ready.hashCode +
      due.hashCode +
      notReady.hashCode;

  factory EveningLaundry.fromJson(Map<String, dynamic> json) =>
      _$EveningLaundryFromJson(json);

  Map<String, dynamic> toJson() => _$EveningLaundryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
