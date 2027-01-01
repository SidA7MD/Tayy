//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'audit_entry.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AuditEntry {
  /// Returns a new [AuditEntry] instance.
  AuditEntry({
    required this.id,

    required this.actor,

    required this.action,

    required this.entity,

    required this.entityId,

    required this.before,

    required this.after,

    required this.at,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'actor', required: true, includeIfNull: false)
  final String actor;

  @JsonKey(name: r'action', required: true, includeIfNull: false)
  final String action;

  @JsonKey(name: r'entity', required: true, includeIfNull: false)
  final String entity;

  @JsonKey(name: r'entityId', required: true, includeIfNull: true)
  final String? entityId;

  @JsonKey(name: r'before', required: true, includeIfNull: true)
  final Map<String, Object>? before;

  @JsonKey(name: r'after', required: true, includeIfNull: true)
  final Map<String, Object>? after;

  @JsonKey(name: r'at', required: true, includeIfNull: false)
  final DateTime at;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuditEntry &&
          other.id == id &&
          other.actor == actor &&
          other.action == action &&
          other.entity == entity &&
          other.entityId == entityId &&
          other.before == before &&
          other.after == after &&
          other.at == at;

  @override
  int get hashCode =>
      id.hashCode +
      actor.hashCode +
      action.hashCode +
      entity.hashCode +
      (entityId == null ? 0 : entityId.hashCode) +
      (before == null ? 0 : before.hashCode) +
      (after == null ? 0 : after.hashCode) +
      at.hashCode;

  factory AuditEntry.fromJson(Map<String, dynamic> json) =>
      _$AuditEntryFromJson(json);

  Map<String, dynamic> toJson() => _$AuditEntryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
