//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'problem.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Problem {
  /// Returns a new [Problem] instance.
  Problem({
    required this.type,

    required this.title,

    required this.status,

    required this.code,

    this.detail,

    required this.traceId,

    this.errors,
  });

  @JsonKey(name: r'type', required: true, includeIfNull: false)
  final String type;

  /// English, for logs only.
  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final int status;

  /// Stable machine code. The apps translate it.
  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'detail', required: false, includeIfNull: false)
  final String? detail;

  /// Quote it when you search the logs.
  @JsonKey(name: r'traceId', required: true, includeIfNull: false)
  final String traceId;

  /// Field errors for `validation_failed`, as field: [codes].
  @JsonKey(name: r'errors', required: false, includeIfNull: false)
  final Map<String, Object>? errors;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Problem &&
          other.type == type &&
          other.title == title &&
          other.status == status &&
          other.code == code &&
          other.detail == detail &&
          other.traceId == traceId &&
          other.errors == errors;

  @override
  int get hashCode =>
      type.hashCode +
      title.hashCode +
      status.hashCode +
      code.hashCode +
      (detail == null ? 0 : detail.hashCode) +
      traceId.hashCode +
      errors.hashCode;

  factory Problem.fromJson(Map<String, dynamic> json) =>
      _$ProblemFromJson(json);

  Map<String, dynamic> toJson() => _$ProblemToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
