//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/name.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'broadcast.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Broadcast {
  /// Returns a new [Broadcast] instance.
  Broadcast({
    required this.title,

    required this.body,

    this.zoneIds,

    this.sendAt,
  });

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final Name title;

  @JsonKey(name: r'body', required: true, includeIfNull: false)
  final Name body;

  @JsonKey(name: r'zoneIds', required: false, includeIfNull: false)
  final List<String>? zoneIds;

  @JsonKey(name: r'sendAt', required: false, includeIfNull: false)
  final DateTime? sendAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Broadcast &&
          other.title == title &&
          other.body == body &&
          other.zoneIds == zoneIds &&
          other.sendAt == sendAt;

  @override
  int get hashCode =>
      title.hashCode +
      body.hashCode +
      zoneIds.hashCode +
      (sendAt == null ? 0 : sendAt.hashCode);

  factory Broadcast.fromJson(Map<String, dynamic> json) =>
      _$BroadcastFromJson(json);

  Map<String, dynamic> toJson() => _$BroadcastToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
