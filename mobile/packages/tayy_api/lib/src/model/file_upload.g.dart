// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'file_upload.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$FileUploadCWProxy {
  FileUpload fileId(String fileId);

  FileUpload uploadUrl(String uploadUrl);

  FileUpload headers(Map<String, Object> headers);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `FileUpload(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// FileUpload(...).copyWith(id: 12, name: "My name")
  /// ```
  FileUpload call({
    String fileId,
    String uploadUrl,
    Map<String, Object> headers,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfFileUpload.copyWith(...)` or call `instanceOfFileUpload.copyWith.fieldName(value)` for a single field.
class _$FileUploadCWProxyImpl implements _$FileUploadCWProxy {
  const _$FileUploadCWProxyImpl(this._value);

  final FileUpload _value;

  @override
  FileUpload fileId(String fileId) => call(fileId: fileId);

  @override
  FileUpload uploadUrl(String uploadUrl) => call(uploadUrl: uploadUrl);

  @override
  FileUpload headers(Map<String, Object> headers) => call(headers: headers);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `FileUpload(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// FileUpload(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  FileUpload call({
    Object? fileId = const $CopyWithPlaceholder(),
    Object? uploadUrl = const $CopyWithPlaceholder(),
    Object? headers = const $CopyWithPlaceholder(),
  }) {
    return FileUpload(
      fileId: fileId == const $CopyWithPlaceholder() || fileId == null
          ? _value.fileId
          // ignore: cast_nullable_to_non_nullable
          : fileId as String,
      uploadUrl: uploadUrl == const $CopyWithPlaceholder() || uploadUrl == null
          ? _value.uploadUrl
          // ignore: cast_nullable_to_non_nullable
          : uploadUrl as String,
      headers: headers == const $CopyWithPlaceholder() || headers == null
          ? _value.headers
          // ignore: cast_nullable_to_non_nullable
          : headers as Map<String, Object>,
    );
  }
}

extension $FileUploadCopyWith on FileUpload {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfFileUpload.copyWith(...)` or `instanceOfFileUpload.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$FileUploadCWProxy get copyWith => _$FileUploadCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FileUpload _$FileUploadFromJson(Map<String, dynamic> json) => $checkedCreate(
  'FileUpload',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['fileId', 'uploadUrl', 'headers']);
    final val = FileUpload(
      fileId: $checkedConvert('fileId', (v) => v as String),
      uploadUrl: $checkedConvert('uploadUrl', (v) => v as String),
      headers: $checkedConvert(
        'headers',
        (v) =>
            (v as Map<String, dynamic>).map((k, e) => MapEntry(k, e as Object)),
      ),
    );
    return val;
  },
);

Map<String, dynamic> _$FileUploadToJson(FileUpload instance) =>
    <String, dynamic>{
      'fileId': instance.fileId,
      'uploadUrl': instance.uploadUrl,
      'headers': instance.headers,
    };
