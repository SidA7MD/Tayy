//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'file_upload.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class FileUpload {
  /// Returns a new [FileUpload] instance.
  FileUpload({
    required this.fileId,

    required this.uploadUrl,

    required this.headers,
  });

  @JsonKey(name: r'fileId', required: true, includeIfNull: false)
  final String fileId;

  @JsonKey(name: r'uploadUrl', required: true, includeIfNull: false)
  final String uploadUrl;

  @JsonKey(name: r'headers', required: true, includeIfNull: false)
  final Map<String, Object> headers;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FileUpload &&
          other.fileId == fileId &&
          other.uploadUrl == uploadUrl &&
          other.headers == headers;

  @override
  int get hashCode => fileId.hashCode + uploadUrl.hashCode + headers.hashCode;

  factory FileUpload.fromJson(Map<String, dynamic> json) =>
      _$FileUploadFromJson(json);

  Map<String, dynamic> toJson() => _$FileUploadToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
