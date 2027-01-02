//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/laundry_history_item.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'laundry_history.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LaundryHistory {
  /// Returns a new [LaundryHistory] instance.
  LaundryHistory({
    required this.month,

    required this.orders,

    required this.pieces,

    required this.amount,

    required this.items,

    required this.nextCursor,
  });

  /// Null for a search.
  @JsonKey(name: r'month', required: true, includeIfNull: true)
  final String? month;

  @JsonKey(name: r'orders', required: true, includeIfNull: false)
  final int orders;

  @JsonKey(name: r'pieces', required: true, includeIfNull: false)
  final int pieces;

  // minimum: 0
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final int amount;

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<LaundryHistoryItem> items;

  @JsonKey(name: r'nextCursor', required: true, includeIfNull: true)
  final String? nextCursor;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LaundryHistory &&
          other.month == month &&
          other.orders == orders &&
          other.pieces == pieces &&
          other.amount == amount &&
          other.items == items &&
          other.nextCursor == nextCursor;

  @override
  int get hashCode =>
      (month == null ? 0 : month.hashCode) +
      orders.hashCode +
      pieces.hashCode +
      amount.hashCode +
      items.hashCode +
      (nextCursor == null ? 0 : nextCursor.hashCode);

  factory LaundryHistory.fromJson(Map<String, dynamic> json) =>
      _$LaundryHistoryFromJson(json);

  Map<String, dynamic> toJson() => _$LaundryHistoryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
