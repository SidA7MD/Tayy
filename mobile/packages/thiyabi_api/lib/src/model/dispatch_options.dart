//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/driver_option.dart';
import 'package:thiyabi_api/src/model/laundry_load.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'dispatch_options.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DispatchOptions {
  /// Returns a new [DispatchOptions] instance.
  DispatchOptions({
    required this.laundries,

    required this.drivers,

    required this.piecesExpected,
  });

  @JsonKey(name: r'laundries', required: true, includeIfNull: false)
  final List<LaundryLoad> laundries;

  @JsonKey(name: r'drivers', required: true, includeIfNull: false)
  final List<DriverOption> drivers;

  @JsonKey(name: r'piecesExpected', required: true, includeIfNull: false)
  final int piecesExpected;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DispatchOptions &&
          other.laundries == laundries &&
          other.drivers == drivers &&
          other.piecesExpected == piecesExpected;

  @override
  int get hashCode =>
      laundries.hashCode + drivers.hashCode + piecesExpected.hashCode;

  factory DispatchOptions.fromJson(Map<String, dynamic> json) =>
      _$DispatchOptionsFromJson(json);

  Map<String, dynamic> toJson() => _$DispatchOptionsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
