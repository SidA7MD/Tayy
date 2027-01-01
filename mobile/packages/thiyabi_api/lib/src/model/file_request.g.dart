// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'file_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$FileRequestCWProxy {
  FileRequest purpose(FileRequestPurposeEnum purpose);

  FileRequest contentType(FileRequestContentTypeEnum contentType);

  FileRequest sizeBytes(int sizeBytes);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `FileRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// FileRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  FileRequest call({
    FileRequestPurposeEnum purpose,
    FileRequestContentTypeEnum contentType,
    int sizeBytes,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfFileRequest.copyWith(...)` or call `instanceOfFileRequest.copyWith.fieldName(value)` for a single field.
class _$FileRequestCWProxyImpl implements _$FileRequestCWProxy {
  const _$FileRequestCWProxyImpl(this._value);

  final FileRequest _value;

  @override
  FileRequest purpose(FileRequestPurposeEnum purpose) => call(purpose: purpose);

  @override
  FileRequest contentType(FileRequestContentTypeEnum contentType) =>
      call(contentType: contentType);

  @override
  FileRequest sizeBytes(int sizeBytes) => call(sizeBytes: sizeBytes);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `FileRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// FileRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  FileRequest call({
    Object? purpose = const $CopyWithPlaceholder(),
    Object? contentType = const $CopyWithPlaceholder(),
    Object? sizeBytes = const $CopyWithPlaceholder(),
  }) {
    return FileRequest(
      purpose: purpose == const $CopyWithPlaceholder() || purpose == null
          ? _value.purpose
          // ignore: cast_nullable_to_non_nullable
          : purpose as FileRequestPurposeEnum,
      contentType:
          contentType == const $CopyWithPlaceholder() || contentType == null
          ? _value.contentType
          // ignore: cast_nullable_to_non_nullable
          : contentType as FileRequestContentTypeEnum,
      sizeBytes: sizeBytes == const $CopyWithPlaceholder() || sizeBytes == null
          ? _value.sizeBytes
          // ignore: cast_nullable_to_non_nullable
          : sizeBytes as int,
    );
  }
}

extension $FileRequestCopyWith on FileRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfFileRequest.copyWith(...)` or `instanceOfFileRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$FileRequestCWProxy get copyWith => _$FileRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FileRequest _$FileRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('FileRequest', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['purpose', 'contentType', 'sizeBytes'],
      );
      final val = FileRequest(
        purpose: $checkedConvert(
          'purpose',
          (v) => $enumDecode(
            _$FileRequestPurposeEnumEnumMap,
            v,
            unknownValue: FileRequestPurposeEnum.unknownDefaultOpenApi,
          ),
        ),
        contentType: $checkedConvert(
          'contentType',
          (v) => $enumDecode(
            _$FileRequestContentTypeEnumEnumMap,
            v,
            unknownValue: FileRequestContentTypeEnum.unknownDefaultOpenApi,
          ),
        ),
        sizeBytes: $checkedConvert('sizeBytes', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$FileRequestToJson(FileRequest instance) =>
    <String, dynamic>{
      'purpose': _$FileRequestPurposeEnumEnumMap[instance.purpose]!,
      'contentType': _$FileRequestContentTypeEnumEnumMap[instance.contentType]!,
      'sizeBytes': instance.sizeBytes,
    };

const _$FileRequestPurposeEnumEnumMap = {
  FileRequestPurposeEnum.issuePhoto: 'issue_photo',
  FileRequestPurposeEnum.deliveryPhoto: 'delivery_photo',
  FileRequestPurposeEnum.driverPhoto: 'driver_photo',
  FileRequestPurposeEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$FileRequestContentTypeEnumEnumMap = {
  FileRequestContentTypeEnum.imageSlashJpeg: 'image/jpeg',
  FileRequestContentTypeEnum.imageSlashWebp: 'image/webp',
  FileRequestContentTypeEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
