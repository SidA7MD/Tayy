//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'slot.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Slot {
  /// Returns a new [Slot] instance.
  Slot({
    required this.id,

    required this.from,

    required this.to,

    required this.state,

    required this.returnBy,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'from', required: true, includeIfNull: false)
  final DateTime from;

  @JsonKey(name: r'to', required: true, includeIfNull: false)
  final DateTime to;

  @JsonKey(
    name: r'state',
    required: true,
    includeIfNull: false,
    unknownEnumValue: SlotStateEnum.unknownDefaultOpenApi,
  )
  final SlotStateEnum state;

  @JsonKey(name: r'returnBy', required: true, includeIfNull: false)
  final DateTime returnBy;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Slot &&
          other.id == id &&
          other.from == from &&
          other.to == to &&
          other.state == state &&
          other.returnBy == returnBy;

  @override
  int get hashCode =>
      id.hashCode +
      from.hashCode +
      to.hashCode +
      state.hashCode +
      returnBy.hashCode;

  factory Slot.fromJson(Map<String, dynamic> json) => _$SlotFromJson(json);

  Map<String, dynamic> toJson() => _$SlotToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum SlotStateEnum {
  @JsonValue(r'open')
  open(r'open'),
  @JsonValue(r'full')
  full(r'full'),
  @JsonValue(r'closed')
  closed(r'closed'),
  @JsonValue(r'past')
  past(r'past'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const SlotStateEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
