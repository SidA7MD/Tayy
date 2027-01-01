//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'issue_resolve.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class IssueResolve {
  /// Returns a new [IssueResolve] instance.
  IssueResolve({
    required this.resolution,

    this.refundAmount,

    required this.note,
  });

  @JsonKey(
    name: r'resolution',
    required: true,
    includeIfNull: false,
    unknownEnumValue: IssueResolveResolutionEnum.unknownDefaultOpenApi,
  )
  final IssueResolveResolutionEnum resolution;

  // minimum: 0
  @JsonKey(name: r'refundAmount', required: false, includeIfNull: false)
  final int? refundAmount;

  @JsonKey(name: r'note', required: true, includeIfNull: false)
  final String note;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IssueResolve &&
          other.resolution == resolution &&
          other.refundAmount == refundAmount &&
          other.note == note;

  @override
  int get hashCode =>
      resolution.hashCode +
      (refundAmount == null ? 0 : refundAmount.hashCode) +
      note.hashCode;

  factory IssueResolve.fromJson(Map<String, dynamic> json) =>
      _$IssueResolveFromJson(json);

  Map<String, dynamic> toJson() => _$IssueResolveToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum IssueResolveResolutionEnum {
  @JsonValue(r'refund')
  refund(r'refund'),
  @JsonValue(r'rewash')
  rewash(r'rewash'),
  @JsonValue(r'found')
  found(r'found'),
  @JsonValue(r'apology')
  apology(r'apology'),
  @JsonValue(r'none')
  none(r'none'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const IssueResolveResolutionEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
