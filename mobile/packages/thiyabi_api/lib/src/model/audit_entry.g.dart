// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_entry.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuditEntryCWProxy {
  AuditEntry id(String id);

  AuditEntry actor(String actor);

  AuditEntry action(String action);

  AuditEntry entity(String entity);

  AuditEntry entityId(String? entityId);

  AuditEntry before(Map<String, Object>? before);

  AuditEntry after(Map<String, Object>? after);

  AuditEntry at(DateTime at);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AuditEntry(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AuditEntry(...).copyWith(id: 12, name: "My name")
  /// ```
  AuditEntry call({
    String id,
    String actor,
    String action,
    String entity,
    String? entityId,
    Map<String, Object>? before,
    Map<String, Object>? after,
    DateTime at,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAuditEntry.copyWith(...)` or call `instanceOfAuditEntry.copyWith.fieldName(value)` for a single field.
class _$AuditEntryCWProxyImpl implements _$AuditEntryCWProxy {
  const _$AuditEntryCWProxyImpl(this._value);

  final AuditEntry _value;

  @override
  AuditEntry id(String id) => call(id: id);

  @override
  AuditEntry actor(String actor) => call(actor: actor);

  @override
  AuditEntry action(String action) => call(action: action);

  @override
  AuditEntry entity(String entity) => call(entity: entity);

  @override
  AuditEntry entityId(String? entityId) => call(entityId: entityId);

  @override
  AuditEntry before(Map<String, Object>? before) => call(before: before);

  @override
  AuditEntry after(Map<String, Object>? after) => call(after: after);

  @override
  AuditEntry at(DateTime at) => call(at: at);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AuditEntry(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AuditEntry(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AuditEntry call({
    Object? id = const $CopyWithPlaceholder(),
    Object? actor = const $CopyWithPlaceholder(),
    Object? action = const $CopyWithPlaceholder(),
    Object? entity = const $CopyWithPlaceholder(),
    Object? entityId = const $CopyWithPlaceholder(),
    Object? before = const $CopyWithPlaceholder(),
    Object? after = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
  }) {
    return AuditEntry(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      actor: actor == const $CopyWithPlaceholder() || actor == null
          ? _value.actor
          // ignore: cast_nullable_to_non_nullable
          : actor as String,
      action: action == const $CopyWithPlaceholder() || action == null
          ? _value.action
          // ignore: cast_nullable_to_non_nullable
          : action as String,
      entity: entity == const $CopyWithPlaceholder() || entity == null
          ? _value.entity
          // ignore: cast_nullable_to_non_nullable
          : entity as String,
      entityId: entityId == const $CopyWithPlaceholder()
          ? _value.entityId
          // ignore: cast_nullable_to_non_nullable
          : entityId as String?,
      before: before == const $CopyWithPlaceholder()
          ? _value.before
          // ignore: cast_nullable_to_non_nullable
          : before as Map<String, Object>?,
      after: after == const $CopyWithPlaceholder()
          ? _value.after
          // ignore: cast_nullable_to_non_nullable
          : after as Map<String, Object>?,
      at: at == const $CopyWithPlaceholder() || at == null
          ? _value.at
          // ignore: cast_nullable_to_non_nullable
          : at as DateTime,
    );
  }
}

extension $AuditEntryCopyWith on AuditEntry {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAuditEntry.copyWith(...)` or `instanceOfAuditEntry.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuditEntryCWProxy get copyWith => _$AuditEntryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuditEntry _$AuditEntryFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AuditEntry', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'actor',
      'action',
      'entity',
      'entityId',
      'before',
      'after',
      'at',
    ],
  );
  final val = AuditEntry(
    id: $checkedConvert('id', (v) => v as String),
    actor: $checkedConvert('actor', (v) => v as String),
    action: $checkedConvert('action', (v) => v as String),
    entity: $checkedConvert('entity', (v) => v as String),
    entityId: $checkedConvert('entityId', (v) => v as String?),
    before: $checkedConvert(
      'before',
      (v) =>
          (v as Map<String, dynamic>?)?.map((k, e) => MapEntry(k, e as Object)),
    ),
    after: $checkedConvert(
      'after',
      (v) =>
          (v as Map<String, dynamic>?)?.map((k, e) => MapEntry(k, e as Object)),
    ),
    at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$AuditEntryToJson(AuditEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'actor': instance.actor,
      'action': instance.action,
      'entity': instance.entity,
      'entityId': instance.entityId,
      'before': instance.before,
      'after': instance.after,
      'at': instance.at.toIso8601String(),
    };
