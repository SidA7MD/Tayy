//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/point.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'address_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AddressInput {
  /// Returns a new [AddressInput] instance.
  AddressInput({
    required this.kind,

    required this.label,

    required this.zoneId,

    required this.line,

    this.driverNote,

    required this.location,

    this.isDefault,
  });

  @JsonKey(
    name: r'kind',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AddressInputKindEnum.unknownDefaultOpenApi,
  )
  final AddressInputKindEnum kind;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @JsonKey(name: r'zoneId', required: true, includeIfNull: false)
  final String zoneId;

  @JsonKey(name: r'line', required: true, includeIfNull: false)
  final String line;

  @JsonKey(name: r'driverNote', required: false, includeIfNull: false)
  final String? driverNote;

  @JsonKey(name: r'location', required: true, includeIfNull: false)
  final Point location;

  @JsonKey(name: r'isDefault', required: false, includeIfNull: false)
  final bool? isDefault;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AddressInput &&
          other.kind == kind &&
          other.label == label &&
          other.zoneId == zoneId &&
          other.line == line &&
          other.driverNote == driverNote &&
          other.location == location &&
          other.isDefault == isDefault;

  @override
  int get hashCode =>
      kind.hashCode +
      label.hashCode +
      zoneId.hashCode +
      line.hashCode +
      (driverNote == null ? 0 : driverNote.hashCode) +
      location.hashCode +
      isDefault.hashCode;

  factory AddressInput.fromJson(Map<String, dynamic> json) =>
      _$AddressInputFromJson(json);

  Map<String, dynamic> toJson() => _$AddressInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AddressInputKindEnum {
  @JsonValue(r'home')
  home(r'home'),
  @JsonValue(r'work')
  work(r'work'),
  @JsonValue(r'other')
  other(r'other'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AddressInputKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
