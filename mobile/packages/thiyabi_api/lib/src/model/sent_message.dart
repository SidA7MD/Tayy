//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/name.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sent_message.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SentMessage {
  /// Returns a new [SentMessage] instance.
  SentMessage({
    required this.id,

    required this.title,

    required this.sentAt,

    required this.recipients,

    required this.delivered,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final Name title;

  @JsonKey(name: r'sentAt', required: true, includeIfNull: true)
  final DateTime? sentAt;

  @JsonKey(name: r'recipients', required: true, includeIfNull: false)
  final int recipients;

  @JsonKey(name: r'delivered', required: true, includeIfNull: false)
  final int delivered;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SentMessage &&
          other.id == id &&
          other.title == title &&
          other.sentAt == sentAt &&
          other.recipients == recipients &&
          other.delivered == delivered;

  @override
  int get hashCode =>
      id.hashCode +
      title.hashCode +
      (sentAt == null ? 0 : sentAt.hashCode) +
      recipients.hashCode +
      delivered.hashCode;

  factory SentMessage.fromJson(Map<String, dynamic> json) =>
      _$SentMessageFromJson(json);

  Map<String, dynamic> toJson() => _$SentMessageToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
