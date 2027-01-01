//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/point.dart';
import 'package:thiyabi_api/src/model/zone.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'address.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Address {
  /// Returns a new [Address] instance.
  Address({
    required this.id,

    required this.kind,

    required this.label,

    required this.zone,

    required this.line,

    required this.driverNote,

    required this.location,

    required this.isDefault,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(
    name: r'kind',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AddressKindEnum.unknownDefaultOpenApi,
  )
  final AddressKindEnum kind;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @JsonKey(name: r'zone', required: true, includeIfNull: false)
  final Zone zone;

  @JsonKey(name: r'line', required: true, includeIfNull: false)
  final String line;

  @JsonKey(name: r'driverNote', required: true, includeIfNull: true)
  final String? driverNote;

  @JsonKey(name: r'location', required: true, includeIfNull: false)
  final Point location;

  @JsonKey(name: r'isDefault', required: true, includeIfNull: false)
  final bool isDefault;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Address &&
          other.id == id &&
          other.kind == kind &&
          other.label == label &&
          other.zone == zone &&
          other.line == line &&
          other.driverNote == driverNote &&
          other.location == location &&
          other.isDefault == isDefault;

  @override
  int get hashCode =>
      id.hashCode +
      kind.hashCode +
      label.hashCode +
      zone.hashCode +
      line.hashCode +
      (driverNote == null ? 0 : driverNote.hashCode) +
      location.hashCode +
      isDefault.hashCode;

  factory Address.fromJson(Map<String, dynamic> json) =>
      _$AddressFromJson(json);

  Map<String, dynamic> toJson() => _$AddressToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AddressKindEnum {
  @JsonValue(r'home')
  home(r'home'),
  @JsonValue(r'work')
  work(r'work'),
  @JsonValue(r'other')
  other(r'other'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AddressKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
