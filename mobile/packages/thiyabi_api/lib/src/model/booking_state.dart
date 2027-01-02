//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'booking_state.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BookingState {
  /// Returns a new [BookingState] instance.
  BookingState({
    required this.state,

    required this.closesAt,

    required this.opensAt,
  });

  @JsonKey(
    name: r'state',
    required: true,
    includeIfNull: false,
    unknownEnumValue: BookingStateStateEnum.unknownDefaultOpenApi,
  )
  final BookingStateStateEnum state;

  @JsonKey(name: r'closesAt', required: true, includeIfNull: true)
  final DateTime? closesAt;

  /// When booking opens again, if that is known.
  @JsonKey(name: r'opensAt', required: true, includeIfNull: true)
  final DateTime? opensAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookingState &&
          other.state == state &&
          other.closesAt == closesAt &&
          other.opensAt == opensAt;

  @override
  int get hashCode =>
      state.hashCode +
      (closesAt == null ? 0 : closesAt.hashCode) +
      (opensAt == null ? 0 : opensAt.hashCode);

  factory BookingState.fromJson(Map<String, dynamic> json) =>
      _$BookingStateFromJson(json);

  Map<String, dynamic> toJson() => _$BookingStateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum BookingStateStateEnum {
  @JsonValue(r'open')
  open(r'open'),
  @JsonValue(r'full')
  full(r'full'),
  @JsonValue(r'closed')
  closed(r'closed'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const BookingStateStateEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
