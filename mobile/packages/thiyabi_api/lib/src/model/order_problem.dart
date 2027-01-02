//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'order_problem.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OrderProblem {
  /// Returns a new [OrderProblem] instance.
  OrderProblem({
    required this.id,

    required this.number,

    required this.type,

    required this.source_,

    required this.reason,

    required this.note,

    required this.photos,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'number', required: true, includeIfNull: false)
  final int number;

  @JsonKey(name: r'type', required: true, includeIfNull: false)
  final String type;

  @JsonKey(
    name: r'source',
    required: true,
    includeIfNull: false,
    unknownEnumValue: OrderProblemSource_Enum.unknownDefaultOpenApi,
  )
  final OrderProblemSource_Enum source_;

  /// A known reason, which the admin translates.
  @JsonKey(name: r'reason', required: true, includeIfNull: true)
  final String? reason;

  @JsonKey(name: r'note', required: true, includeIfNull: true)
  final String? note;

  /// How many photos it has.
  @JsonKey(name: r'photos', required: true, includeIfNull: false)
  final int photos;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderProblem &&
          other.id == id &&
          other.number == number &&
          other.type == type &&
          other.source_ == source_ &&
          other.reason == reason &&
          other.note == note &&
          other.photos == photos &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      number.hashCode +
      type.hashCode +
      source_.hashCode +
      (reason == null ? 0 : reason.hashCode) +
      (note == null ? 0 : note.hashCode) +
      photos.hashCode +
      createdAt.hashCode;

  factory OrderProblem.fromJson(Map<String, dynamic> json) =>
      _$OrderProblemFromJson(json);

  Map<String, dynamic> toJson() => _$OrderProblemToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum OrderProblemSource_Enum {
  @JsonValue(r'customer')
  customer(r'customer'),
  @JsonValue(r'driver')
  driver(r'driver'),
  @JsonValue(r'laundry')
  laundry(r'laundry'),
  @JsonValue(r'admin')
  admin(r'admin'),
  @JsonValue(r'system')
  system(r'system'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const OrderProblemSource_Enum(this.value);

  final String value;

  @override
  String toString() => value;
}
