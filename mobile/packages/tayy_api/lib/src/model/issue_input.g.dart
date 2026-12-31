// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'issue_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$IssueInputCWProxy {
  IssueInput type(IssueInputTypeEnum type);

  IssueInput description(String description);

  IssueInput pieces(int? pieces);

  IssueInput fileIds(List<String>? fileIds);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `IssueInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// IssueInput(...).copyWith(id: 12, name: "My name")
  /// ```
  IssueInput call({
    IssueInputTypeEnum type,
    String description,
    int? pieces,
    List<String>? fileIds,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfIssueInput.copyWith(...)` or call `instanceOfIssueInput.copyWith.fieldName(value)` for a single field.
class _$IssueInputCWProxyImpl implements _$IssueInputCWProxy {
  const _$IssueInputCWProxyImpl(this._value);

  final IssueInput _value;

  @override
  IssueInput type(IssueInputTypeEnum type) => call(type: type);

  @override
  IssueInput description(String description) => call(description: description);

  @override
  IssueInput pieces(int? pieces) => call(pieces: pieces);

  @override
  IssueInput fileIds(List<String>? fileIds) => call(fileIds: fileIds);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `IssueInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// IssueInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  IssueInput call({
    Object? type = const $CopyWithPlaceholder(),
    Object? description = const $CopyWithPlaceholder(),
    Object? pieces = const $CopyWithPlaceholder(),
    Object? fileIds = const $CopyWithPlaceholder(),
  }) {
    return IssueInput(
      type: type == const $CopyWithPlaceholder() || type == null
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as IssueInputTypeEnum,
      description:
          description == const $CopyWithPlaceholder() || description == null
          ? _value.description
          // ignore: cast_nullable_to_non_nullable
          : description as String,
      pieces: pieces == const $CopyWithPlaceholder()
          ? _value.pieces
          // ignore: cast_nullable_to_non_nullable
          : pieces as int?,
      fileIds: fileIds == const $CopyWithPlaceholder()
          ? _value.fileIds
          // ignore: cast_nullable_to_non_nullable
          : fileIds as List<String>?,
    );
  }
}

extension $IssueInputCopyWith on IssueInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfIssueInput.copyWith(...)` or `instanceOfIssueInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$IssueInputCWProxy get copyWith => _$IssueInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IssueInput _$IssueInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('IssueInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['type', 'description']);
      final val = IssueInput(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(
            _$IssueInputTypeEnumEnumMap,
            v,
            unknownValue: IssueInputTypeEnum.unknownDefaultOpenApi,
          ),
        ),
        description: $checkedConvert('description', (v) => v as String),
        pieces: $checkedConvert('pieces', (v) => (v as num?)?.toInt()),
        fileIds: $checkedConvert(
          'fileIds',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$IssueInputToJson(IssueInput instance) =>
    <String, dynamic>{
      'type': _$IssueInputTypeEnumEnumMap[instance.type]!,
      'description': instance.description,
      'pieces': ?instance.pieces,
      'fileIds': ?instance.fileIds,
    };

const _$IssueInputTypeEnumEnumMap = {
  IssueInputTypeEnum.missingPiece: 'missing_piece',
  IssueInputTypeEnum.damaged: 'damaged',
  IssueInputTypeEnum.stain: 'stain',
  IssueInputTypeEnum.wrongBag: 'wrong_bag',
  IssueInputTypeEnum.late_: 'late',
  IssueInputTypeEnum.price: 'price',
  IssueInputTypeEnum.payment: 'payment',
  IssueInputTypeEnum.customerAbsent: 'customer_absent',
  IssueInputTypeEnum.behaviour: 'behaviour',
  IssueInputTypeEnum.other: 'other',
  IssueInputTypeEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
