//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/address.dart';
import 'package:thiyabi_api/src/model/booking_state.dart';
import 'package:thiyabi_api/src/model/category.dart';
import 'package:thiyabi_api/src/model/order_summary.dart';
import 'package:thiyabi_api/src/model/slot.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'home.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Home {
  /// Returns a new [Home] instance.
  Home({
    required this.firstName,

    required this.defaultAddress,

    required this.nextSlot,

    required this.categories,

    required this.activeOrders,

    required this.unreadNotifications,

    required this.booking,
  });

  @JsonKey(name: r'firstName', required: true, includeIfNull: false)
  final String firstName;

  @JsonKey(name: r'defaultAddress', required: true, includeIfNull: true)
  final Address? defaultAddress;

  @JsonKey(name: r'nextSlot', required: true, includeIfNull: true)
  final Slot? nextSlot;

  @JsonKey(name: r'categories', required: true, includeIfNull: false)
  final List<Category> categories;

  @JsonKey(name: r'activeOrders', required: true, includeIfNull: false)
  final List<OrderSummary> activeOrders;

  @JsonKey(name: r'unreadNotifications', required: true, includeIfNull: false)
  final int unreadNotifications;

  @JsonKey(name: r'booking', required: true, includeIfNull: false)
  final BookingState booking;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Home &&
          other.firstName == firstName &&
          other.defaultAddress == defaultAddress &&
          other.nextSlot == nextSlot &&
          other.categories == categories &&
          other.activeOrders == activeOrders &&
          other.unreadNotifications == unreadNotifications &&
          other.booking == booking;

  @override
  int get hashCode =>
      firstName.hashCode +
      (defaultAddress == null ? 0 : defaultAddress.hashCode) +
      (nextSlot == null ? 0 : nextSlot.hashCode) +
      categories.hashCode +
      activeOrders.hashCode +
      unreadNotifications.hashCode +
      booking.hashCode;

  factory Home.fromJson(Map<String, dynamic> json) => _$HomeFromJson(json);

  Map<String, dynamic> toJson() => _$HomeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
