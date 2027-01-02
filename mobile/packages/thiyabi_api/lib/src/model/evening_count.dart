//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'evening_count.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EveningCount {
  /// Returns a new [EveningCount] instance.
  EveningCount({required this.total, required this.done});

  @JsonKey(name: r'total', required: true, includeIfNull: false)
  final int total;

  @JsonKey(name: r'done', required: true, includeIfNull: false)
  final int done;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EveningCount && other.total == total && other.done == done;

  @override
  int get hashCode => total.hashCode + done.hashCode;

  factory EveningCount.fromJson(Map<String, dynamic> json) =>
      _$EveningCountFromJson(json);

  Map<String, dynamic> toJson() => _$EveningCountToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
