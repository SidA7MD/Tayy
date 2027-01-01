//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'file_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class FileRequest {
  /// Returns a new [FileRequest] instance.
  FileRequest({
    required this.purpose,

    required this.contentType,

    required this.sizeBytes,
  });

  @JsonKey(
    name: r'purpose',
    required: true,
    includeIfNull: false,
    unknownEnumValue: FileRequestPurposeEnum.unknownDefaultOpenApi,
  )
  final FileRequestPurposeEnum purpose;

  @JsonKey(
    name: r'contentType',
    required: true,
    includeIfNull: false,
    unknownEnumValue: FileRequestContentTypeEnum.unknownDefaultOpenApi,
  )
  final FileRequestContentTypeEnum contentType;

  /// 5 MB at most.
  @JsonKey(name: r'sizeBytes', required: true, includeIfNull: false)
  final int sizeBytes;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FileRequest &&
          other.purpose == purpose &&
          other.contentType == contentType &&
          other.sizeBytes == sizeBytes;

  @override
  int get hashCode =>
      purpose.hashCode + contentType.hashCode + sizeBytes.hashCode;

  factory FileRequest.fromJson(Map<String, dynamic> json) =>
      _$FileRequestFromJson(json);

  Map<String, dynamic> toJson() => _$FileRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum FileRequestPurposeEnum {
  @JsonValue(r'issue_photo')
  issuePhoto(r'issue_photo'),
  @JsonValue(r'delivery_photo')
  deliveryPhoto(r'delivery_photo'),
  @JsonValue(r'driver_photo')
  driverPhoto(r'driver_photo'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const FileRequestPurposeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum FileRequestContentTypeEnum {
  @JsonValue(r'image/jpeg')
  imageSlashJpeg(r'image/jpeg'),
  @JsonValue(r'image/webp')
  imageSlashWebp(r'image/webp'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const FileRequestContentTypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
