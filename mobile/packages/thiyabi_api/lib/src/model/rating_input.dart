//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'rating_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RatingInput {
  /// Returns a new [RatingInput] instance.
  RatingInput({required this.stars, this.comment});

  /// 1 to 5.
  @JsonKey(name: r'stars', required: true, includeIfNull: false)
  final int stars;

  @JsonKey(name: r'comment', required: false, includeIfNull: false)
  final String? comment;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RatingInput && other.stars == stars && other.comment == comment;

  @override
  int get hashCode => stars.hashCode + (comment == null ? 0 : comment.hashCode);

  factory RatingInput.fromJson(Map<String, dynamic> json) =>
      _$RatingInputFromJson(json);

  Map<String, dynamic> toJson() => _$RatingInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
