// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rating_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RatingInputCWProxy {
  RatingInput stars(int stars);

  RatingInput comment(String? comment);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `RatingInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// RatingInput(...).copyWith(id: 12, name: "My name")
  /// ```
  RatingInput call({int stars, String? comment});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfRatingInput.copyWith(...)` or call `instanceOfRatingInput.copyWith.fieldName(value)` for a single field.
class _$RatingInputCWProxyImpl implements _$RatingInputCWProxy {
  const _$RatingInputCWProxyImpl(this._value);

  final RatingInput _value;

  @override
  RatingInput stars(int stars) => call(stars: stars);

  @override
  RatingInput comment(String? comment) => call(comment: comment);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `RatingInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// RatingInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  RatingInput call({
    Object? stars = const $CopyWithPlaceholder(),
    Object? comment = const $CopyWithPlaceholder(),
  }) {
    return RatingInput(
      stars: stars == const $CopyWithPlaceholder() || stars == null
          ? _value.stars
          // ignore: cast_nullable_to_non_nullable
          : stars as int,
      comment: comment == const $CopyWithPlaceholder()
          ? _value.comment
          // ignore: cast_nullable_to_non_nullable
          : comment as String?,
    );
  }
}

extension $RatingInputCopyWith on RatingInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfRatingInput.copyWith(...)` or `instanceOfRatingInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RatingInputCWProxy get copyWith => _$RatingInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RatingInput _$RatingInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RatingInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['stars']);
      final val = RatingInput(
        stars: $checkedConvert('stars', (v) => (v as num).toInt()),
        comment: $checkedConvert('comment', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$RatingInputToJson(RatingInput instance) =>
    <String, dynamic>{'stars': instance.stars, 'comment': ?instance.comment};
