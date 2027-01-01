//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/laundry_category.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'laundry_job.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LaundryJob {
  /// Returns a new [LaundryJob] instance.
  LaundryJob({
    required this.orderId,

    required this.code,

    required this.state,

    required this.onHold,

    required this.bagLetters,

    required this.separateWhites,

    required this.lightStarch,

    required this.dueAt,

    required this.pieces,

    required this.amount,

    required this.collectionCode,

    required this.countEditableUntil,

    required this.categories,
  });

  @JsonKey(name: r'orderId', required: true, includeIfNull: false)
  final String orderId;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(
    name: r'state',
    required: true,
    includeIfNull: false,
    unknownEnumValue: LaundryJobStateEnum.unknownDefaultOpenApi,
  )
  final LaundryJobStateEnum state;

  /// Thiyabi is looking at a problem. Nothing can be done until it is solved.
  @JsonKey(name: r'onHold', required: true, includeIfNull: false)
  final bool onHold;

  /// Empty until the driver has sealed the bags.
  @JsonKey(name: r'bagLetters', required: true, includeIfNull: false)
  final List<String> bagLetters;

  @JsonKey(name: r'separateWhites', required: true, includeIfNull: false)
  final bool separateWhites;

  @JsonKey(name: r'lightStarch', required: true, includeIfNull: false)
  final bool lightStarch;

  @JsonKey(name: r'dueAt', required: true, includeIfNull: false)
  final DateTime dueAt;

  @JsonKey(name: r'pieces', required: true, includeIfNull: true)
  final int? pieces;

  /// What Thiyabi owes the laundry for this job.
  // minimum: 0
  @JsonKey(name: r'amount', required: true, includeIfNull: true)
  final int? amount;

  /// Shown when ready. The laundry reads it to the driver.
  @JsonKey(name: r'collectionCode', required: true, includeIfNull: true)
  final String? collectionCode;

  /// The count can be corrected until then. Null when it cannot.
  @JsonKey(name: r'countEditableUntil', required: true, includeIfNull: true)
  final DateTime? countEditableUntil;

  @JsonKey(name: r'categories', required: true, includeIfNull: false)
  final List<LaundryCategory> categories;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LaundryJob &&
          other.orderId == orderId &&
          other.code == code &&
          other.state == state &&
          other.onHold == onHold &&
          other.bagLetters == bagLetters &&
          other.separateWhites == separateWhites &&
          other.lightStarch == lightStarch &&
          other.dueAt == dueAt &&
          other.pieces == pieces &&
          other.amount == amount &&
          other.collectionCode == collectionCode &&
          other.countEditableUntil == countEditableUntil &&
          other.categories == categories;

  @override
  int get hashCode =>
      orderId.hashCode +
      code.hashCode +
      state.hashCode +
      onHold.hashCode +
      bagLetters.hashCode +
      separateWhites.hashCode +
      lightStarch.hashCode +
      dueAt.hashCode +
      (pieces == null ? 0 : pieces.hashCode) +
      (amount == null ? 0 : amount.hashCode) +
      (collectionCode == null ? 0 : collectionCode.hashCode) +
      (countEditableUntil == null ? 0 : countEditableUntil.hashCode) +
      categories.hashCode;

  factory LaundryJob.fromJson(Map<String, dynamic> json) =>
      _$LaundryJobFromJson(json);

  Map<String, dynamic> toJson() => _$LaundryJobToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum LaundryJobStateEnum {
  @JsonValue(r'incoming')
  incoming(r'incoming'),
  @JsonValue(r'to_count')
  toCount(r'to_count'),
  @JsonValue(r'washing')
  washing(r'washing'),
  @JsonValue(r'ready')
  ready(r'ready'),
  @JsonValue(r'collected')
  collected(r'collected'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const LaundryJobStateEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
