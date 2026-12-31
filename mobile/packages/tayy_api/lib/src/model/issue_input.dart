//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'issue_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class IssueInput {
  /// Returns a new [IssueInput] instance.
  IssueInput({
    required this.type,

    required this.description,

    this.pieces,

    this.fileIds,
  });

  @JsonKey(
    name: r'type',
    required: true,
    includeIfNull: false,
    unknownEnumValue: IssueInputTypeEnum.unknownDefaultOpenApi,
  )
  final IssueInputTypeEnum type;

  @JsonKey(name: r'description', required: true, includeIfNull: false)
  final String description;

  @JsonKey(name: r'pieces', required: false, includeIfNull: false)
  final int? pieces;

  @JsonKey(name: r'fileIds', required: false, includeIfNull: false)
  final List<String>? fileIds;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IssueInput &&
          other.type == type &&
          other.description == description &&
          other.pieces == pieces &&
          other.fileIds == fileIds;

  @override
  int get hashCode =>
      type.hashCode +
      description.hashCode +
      (pieces == null ? 0 : pieces.hashCode) +
      fileIds.hashCode;

  factory IssueInput.fromJson(Map<String, dynamic> json) =>
      _$IssueInputFromJson(json);

  Map<String, dynamic> toJson() => _$IssueInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum IssueInputTypeEnum {
  @JsonValue(r'missing_piece')
  missingPiece(r'missing_piece'),
  @JsonValue(r'damaged')
  damaged(r'damaged'),
  @JsonValue(r'stain')
  stain(r'stain'),
  @JsonValue(r'wrong_bag')
  wrongBag(r'wrong_bag'),
  @JsonValue(r'late')
  late_(r'late'),
  @JsonValue(r'price')
  price(r'price'),
  @JsonValue(r'payment')
  payment(r'payment'),
  @JsonValue(r'customer_absent')
  customerAbsent(r'customer_absent'),
  @JsonValue(r'behaviour')
  behaviour(r'behaviour'),
  @JsonValue(r'other')
  other(r'other'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const IssueInputTypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
