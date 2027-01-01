//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/handover.dart';
import 'package:thiyabi_api/src/model/cash_line.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cash_statement.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CashStatement {
  /// Returns a new [CashStatement] instance.
  CashStatement({
    required this.balance,

    required this.lines,

    required this.tasksDone,

    required this.openHandover,
  });

  // minimum: 0
  @JsonKey(name: r'balance', required: true, includeIfNull: false)
  final int balance;

  @JsonKey(name: r'lines', required: true, includeIfNull: false)
  final List<CashLine> lines;

  @JsonKey(name: r'tasksDone', required: true, includeIfNull: false)
  final int tasksDone;

  @JsonKey(name: r'openHandover', required: true, includeIfNull: true)
  final Handover? openHandover;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CashStatement &&
          other.balance == balance &&
          other.lines == lines &&
          other.tasksDone == tasksDone &&
          other.openHandover == openHandover;

  @override
  int get hashCode =>
      balance.hashCode +
      lines.hashCode +
      tasksDone.hashCode +
      (openHandover == null ? 0 : openHandover.hashCode);

  factory CashStatement.fromJson(Map<String, dynamic> json) =>
      _$CashStatementFromJson(json);

  Map<String, dynamic> toJson() => _$CashStatementToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
