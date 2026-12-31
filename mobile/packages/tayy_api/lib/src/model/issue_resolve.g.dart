// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'issue_resolve.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$IssueResolveCWProxy {
  IssueResolve resolution(IssueResolveResolutionEnum resolution);

  IssueResolve refundAmount(int? refundAmount);

  IssueResolve note(String note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `IssueResolve(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// IssueResolve(...).copyWith(id: 12, name: "My name")
  /// ```
  IssueResolve call({
    IssueResolveResolutionEnum resolution,
    int? refundAmount,
    String note,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfIssueResolve.copyWith(...)` or call `instanceOfIssueResolve.copyWith.fieldName(value)` for a single field.
class _$IssueResolveCWProxyImpl implements _$IssueResolveCWProxy {
  const _$IssueResolveCWProxyImpl(this._value);

  final IssueResolve _value;

  @override
  IssueResolve resolution(IssueResolveResolutionEnum resolution) =>
      call(resolution: resolution);

  @override
  IssueResolve refundAmount(int? refundAmount) =>
      call(refundAmount: refundAmount);

  @override
  IssueResolve note(String note) => call(note: note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `IssueResolve(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// IssueResolve(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  IssueResolve call({
    Object? resolution = const $CopyWithPlaceholder(),
    Object? refundAmount = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
  }) {
    return IssueResolve(
      resolution:
          resolution == const $CopyWithPlaceholder() || resolution == null
          ? _value.resolution
          // ignore: cast_nullable_to_non_nullable
          : resolution as IssueResolveResolutionEnum,
      refundAmount: refundAmount == const $CopyWithPlaceholder()
          ? _value.refundAmount
          // ignore: cast_nullable_to_non_nullable
          : refundAmount as int?,
      note: note == const $CopyWithPlaceholder() || note == null
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String,
    );
  }
}

extension $IssueResolveCopyWith on IssueResolve {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfIssueResolve.copyWith(...)` or `instanceOfIssueResolve.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$IssueResolveCWProxy get copyWith => _$IssueResolveCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IssueResolve _$IssueResolveFromJson(Map<String, dynamic> json) =>
    $checkedCreate('IssueResolve', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['resolution', 'note']);
      final val = IssueResolve(
        resolution: $checkedConvert(
          'resolution',
          (v) => $enumDecode(
            _$IssueResolveResolutionEnumEnumMap,
            v,
            unknownValue: IssueResolveResolutionEnum.unknownDefaultOpenApi,
          ),
        ),
        refundAmount: $checkedConvert(
          'refundAmount',
          (v) => (v as num?)?.toInt(),
        ),
        note: $checkedConvert('note', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$IssueResolveToJson(IssueResolve instance) =>
    <String, dynamic>{
      'resolution': _$IssueResolveResolutionEnumEnumMap[instance.resolution]!,
      'refundAmount': ?instance.refundAmount,
      'note': instance.note,
    };

const _$IssueResolveResolutionEnumEnumMap = {
  IssueResolveResolutionEnum.refund: 'refund',
  IssueResolveResolutionEnum.rewash: 'rewash',
  IssueResolveResolutionEnum.found: 'found',
  IssueResolveResolutionEnum.apology: 'apology',
  IssueResolveResolutionEnum.none: 'none',
  IssueResolveResolutionEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
