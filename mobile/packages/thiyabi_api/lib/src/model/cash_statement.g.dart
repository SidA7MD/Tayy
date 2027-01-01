// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_statement.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CashStatementCWProxy {
  CashStatement balance(int balance);

  CashStatement lines(List<CashLine> lines);

  CashStatement tasksDone(int tasksDone);

  CashStatement openHandover(Handover? openHandover);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CashStatement(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CashStatement(...).copyWith(id: 12, name: "My name")
  /// ```
  CashStatement call({
    int balance,
    List<CashLine> lines,
    int tasksDone,
    Handover? openHandover,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCashStatement.copyWith(...)` or call `instanceOfCashStatement.copyWith.fieldName(value)` for a single field.
class _$CashStatementCWProxyImpl implements _$CashStatementCWProxy {
  const _$CashStatementCWProxyImpl(this._value);

  final CashStatement _value;

  @override
  CashStatement balance(int balance) => call(balance: balance);

  @override
  CashStatement lines(List<CashLine> lines) => call(lines: lines);

  @override
  CashStatement tasksDone(int tasksDone) => call(tasksDone: tasksDone);

  @override
  CashStatement openHandover(Handover? openHandover) =>
      call(openHandover: openHandover);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CashStatement(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CashStatement(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CashStatement call({
    Object? balance = const $CopyWithPlaceholder(),
    Object? lines = const $CopyWithPlaceholder(),
    Object? tasksDone = const $CopyWithPlaceholder(),
    Object? openHandover = const $CopyWithPlaceholder(),
  }) {
    return CashStatement(
      balance: balance == const $CopyWithPlaceholder() || balance == null
          ? _value.balance
          // ignore: cast_nullable_to_non_nullable
          : balance as int,
      lines: lines == const $CopyWithPlaceholder() || lines == null
          ? _value.lines
          // ignore: cast_nullable_to_non_nullable
          : lines as List<CashLine>,
      tasksDone: tasksDone == const $CopyWithPlaceholder() || tasksDone == null
          ? _value.tasksDone
          // ignore: cast_nullable_to_non_nullable
          : tasksDone as int,
      openHandover: openHandover == const $CopyWithPlaceholder()
          ? _value.openHandover
          // ignore: cast_nullable_to_non_nullable
          : openHandover as Handover?,
    );
  }
}

extension $CashStatementCopyWith on CashStatement {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCashStatement.copyWith(...)` or `instanceOfCashStatement.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CashStatementCWProxy get copyWith => _$CashStatementCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CashStatement _$CashStatementFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CashStatement', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['balance', 'lines', 'tasksDone', 'openHandover'],
      );
      final val = CashStatement(
        balance: $checkedConvert('balance', (v) => (v as num).toInt()),
        lines: $checkedConvert(
          'lines',
          (v) => (v as List<dynamic>)
              .map((e) => CashLine.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        tasksDone: $checkedConvert('tasksDone', (v) => (v as num).toInt()),
        openHandover: $checkedConvert(
          'openHandover',
          (v) =>
              v == null ? null : Handover.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CashStatementToJson(CashStatement instance) =>
    <String, dynamic>{
      'balance': instance.balance,
      'lines': instance.lines.map((e) => e.toJson()).toList(),
      'tasksDone': instance.tasksDone,
      'openHandover': instance.openHandover?.toJson(),
    };
