import 'package:thiyabi_api/src/model/address.dart';
import 'package:thiyabi_api/src/model/address_input.dart';
import 'package:thiyabi_api/src/model/adjustment_input.dart';
import 'package:thiyabi_api/src/model/admin_category.dart';
import 'package:thiyabi_api/src/model/admin_customer.dart';
import 'package:thiyabi_api/src/model/admin_customer_page.dart';
import 'package:thiyabi_api/src/model/admin_driver.dart';
import 'package:thiyabi_api/src/model/admin_driver_input.dart';
import 'package:thiyabi_api/src/model/admin_issue.dart';
import 'package:thiyabi_api/src/model/admin_issue_page.dart';
import 'package:thiyabi_api/src/model/admin_laundry.dart';
import 'package:thiyabi_api/src/model/admin_laundry_input.dart';
import 'package:thiyabi_api/src/model/admin_login.dart';
import 'package:thiyabi_api/src/model/admin_order.dart';
import 'package:thiyabi_api/src/model/admin_order_input.dart';
import 'package:thiyabi_api/src/model/admin_order_row.dart';
import 'package:thiyabi_api/src/model/admin_order_row_page.dart';
import 'package:thiyabi_api/src/model/admin_payment.dart';
import 'package:thiyabi_api/src/model/admin_payment_page.dart';
import 'package:thiyabi_api/src/model/admin_session.dart';
import 'package:thiyabi_api/src/model/app_settings.dart';
import 'package:thiyabi_api/src/model/arrival.dart';
import 'package:thiyabi_api/src/model/audit_entry.dart';
import 'package:thiyabi_api/src/model/audit_entry_page.dart';
import 'package:thiyabi_api/src/model/availability.dart';
import 'package:thiyabi_api/src/model/bankily_pay_input.dart';
import 'package:thiyabi_api/src/model/booking_state.dart';
import 'package:thiyabi_api/src/model/broadcast.dart';
import 'package:thiyabi_api/src/model/cash_line.dart';
import 'package:thiyabi_api/src/model/cash_statement.dart';
import 'package:thiyabi_api/src/model/category.dart';
import 'package:thiyabi_api/src/model/category_input.dart';
import 'package:thiyabi_api/src/model/collect_done.dart';
import 'package:thiyabi_api/src/model/contact.dart';
import 'package:thiyabi_api/src/model/count_input.dart';
import 'package:thiyabi_api/src/model/customer.dart';
import 'package:thiyabi_api/src/model/customer_order.dart';
import 'package:thiyabi_api/src/model/customer_update.dart';
import 'package:thiyabi_api/src/model/dashboard.dart';
import 'package:thiyabi_api/src/model/deliver_done.dart';
import 'package:thiyabi_api/src/model/delivery_input.dart';
import 'package:thiyabi_api/src/model/delivery_report.dart';
import 'package:thiyabi_api/src/model/deposit.dart';
import 'package:thiyabi_api/src/model/deposit_input.dart';
import 'package:thiyabi_api/src/model/device.dart';
import 'package:thiyabi_api/src/model/dispatch_input.dart';
import 'package:thiyabi_api/src/model/dispatch_options.dart';
import 'package:thiyabi_api/src/model/driver_day.dart';
import 'package:thiyabi_api/src/model/driver_history.dart';
import 'package:thiyabi_api/src/model/driver_me.dart';
import 'package:thiyabi_api/src/model/driver_mission.dart';
import 'package:thiyabi_api/src/model/driver_option.dart';
import 'package:thiyabi_api/src/model/dropoff_done.dart';
import 'package:thiyabi_api/src/model/duty.dart';
import 'package:thiyabi_api/src/model/earnings.dart';
import 'package:thiyabi_api/src/model/earnings_day.dart';
import 'package:thiyabi_api/src/model/evening.dart';
import 'package:thiyabi_api/src/model/evening_booking.dart';
import 'package:thiyabi_api/src/model/evening_count.dart';
import 'package:thiyabi_api/src/model/evening_driver.dart';
import 'package:thiyabi_api/src/model/evening_laundry.dart';
import 'package:thiyabi_api/src/model/evening_plan.dart';
import 'package:thiyabi_api/src/model/evening_plan_input.dart';
import 'package:thiyabi_api/src/model/evening_send.dart';
import 'package:thiyabi_api/src/model/evening_sent.dart';
import 'package:thiyabi_api/src/model/file_request.dart';
import 'package:thiyabi_api/src/model/file_upload.dart';
import 'package:thiyabi_api/src/model/finance_summary.dart';
import 'package:thiyabi_api/src/model/handover.dart';
import 'package:thiyabi_api/src/model/handover_confirm.dart';
import 'package:thiyabi_api/src/model/handover_input.dart';
import 'package:thiyabi_api/src/model/health.dart';
import 'package:thiyabi_api/src/model/home.dart';
import 'package:thiyabi_api/src/model/issue.dart';
import 'package:thiyabi_api/src/model/issue_input.dart';
import 'package:thiyabi_api/src/model/issue_resolve.dart';
import 'package:thiyabi_api/src/model/issue_update.dart';
import 'package:thiyabi_api/src/model/item_input.dart';
import 'package:thiyabi_api/src/model/laundry_category.dart';
import 'package:thiyabi_api/src/model/laundry_history.dart';
import 'package:thiyabi_api/src/model/laundry_history_item.dart';
import 'package:thiyabi_api/src/model/laundry_job.dart';
import 'package:thiyabi_api/src/model/laundry_load.dart';
import 'package:thiyabi_api/src/model/laundry_me.dart';
import 'package:thiyabi_api/src/model/laundry_user.dart';
import 'package:thiyabi_api/src/model/live_position.dart';
import 'package:thiyabi_api/src/model/mfa_challenge.dart';
import 'package:thiyabi_api/src/model/mfa_verify.dart';
import 'package:thiyabi_api/src/model/name.dart';
import 'package:thiyabi_api/src/model/new_pin.dart';
import 'package:thiyabi_api/src/model/not_ready.dart';
import 'package:thiyabi_api/src/model/not_sent.dart';
import 'package:thiyabi_api/src/model/notification.dart';
import 'package:thiyabi_api/src/model/notification_page.dart';
import 'package:thiyabi_api/src/model/occurred.dart';
import 'package:thiyabi_api/src/model/order_change.dart';
import 'package:thiyabi_api/src/model/order_event.dart';
import 'package:thiyabi_api/src/model/order_input.dart';
import 'package:thiyabi_api/src/model/order_problem.dart';
import 'package:thiyabi_api/src/model/order_summary.dart';
import 'package:thiyabi_api/src/model/order_summary_page.dart';
import 'package:thiyabi_api/src/model/otp_challenge.dart';
import 'package:thiyabi_api/src/model/otp_request.dart';
import 'package:thiyabi_api/src/model/otp_result.dart';
import 'package:thiyabi_api/src/model/otp_verify.dart';
import 'package:thiyabi_api/src/model/payment.dart';
import 'package:thiyabi_api/src/model/payment_check.dart';
import 'package:thiyabi_api/src/model/payout.dart';
import 'package:thiyabi_api/src/model/payout_page.dart';
import 'package:thiyabi_api/src/model/payout_paid.dart';
import 'package:thiyabi_api/src/model/payout_run.dart';
import 'package:thiyabi_api/src/model/pickup_done.dart';
import 'package:thiyabi_api/src/model/pin_change.dart';
import 'package:thiyabi_api/src/model/pin_login.dart';
import 'package:thiyabi_api/src/model/pin_login_result.dart';
import 'package:thiyabi_api/src/model/point.dart';
import 'package:thiyabi_api/src/model/position_batch.dart';
import 'package:thiyabi_api/src/model/position_point.dart';
import 'package:thiyabi_api/src/model/price.dart';
import 'package:thiyabi_api/src/model/price_input.dart';
import 'package:thiyabi_api/src/model/price_line.dart';
import 'package:thiyabi_api/src/model/price_row.dart';
import 'package:thiyabi_api/src/model/price_version.dart';
import 'package:thiyabi_api/src/model/problem.dart';
import 'package:thiyabi_api/src/model/public_config.dart';
import 'package:thiyabi_api/src/model/push_registration.dart';
import 'package:thiyabi_api/src/model/quote_input.dart';
import 'package:thiyabi_api/src/model/rating_input.dart';
import 'package:thiyabi_api/src/model/reason.dart';
import 'package:thiyabi_api/src/model/receive_input.dart';
import 'package:thiyabi_api/src/model/refresh.dart';
import 'package:thiyabi_api/src/model/refund_input.dart';
import 'package:thiyabi_api/src/model/release_input.dart';
import 'package:thiyabi_api/src/model/round.dart';
import 'package:thiyabi_api/src/model/round_order.dart';
import 'package:thiyabi_api/src/model/sent_message.dart';
import 'package:thiyabi_api/src/model/sent_message_page.dart';
import 'package:thiyabi_api/src/model/session.dart';
import 'package:thiyabi_api/src/model/signup.dart';
import 'package:thiyabi_api/src/model/slot.dart';
import 'package:thiyabi_api/src/model/slot_closure.dart';
import 'package:thiyabi_api/src/model/slot_day.dart';
import 'package:thiyabi_api/src/model/slot_template.dart';
import 'package:thiyabi_api/src/model/staff_input.dart';
import 'package:thiyabi_api/src/model/stop.dart';
import 'package:thiyabi_api/src/model/stop_failed.dart';
import 'package:thiyabi_api/src/model/stop_result.dart';
import 'package:thiyabi_api/src/model/stop_summary.dart';
import 'package:thiyabi_api/src/model/team_input.dart';
import 'package:thiyabi_api/src/model/team_member.dart';
import 'package:thiyabi_api/src/model/timeline_step.dart';
import 'package:thiyabi_api/src/model/tokens.dart';
import 'package:thiyabi_api/src/model/tracked_driver.dart';
import 'package:thiyabi_api/src/model/tracking.dart';
import 'package:thiyabi_api/src/model/transition_input.dart';
import 'package:thiyabi_api/src/model/zone.dart';
import 'package:thiyabi_api/src/model/zone_input.dart';

final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

ReturnType deserialize<ReturnType, BaseType>(
  dynamic value,
  String targetType, {
  bool growable = true,
}) {
  switch (targetType) {
    case 'String':
      return '$value' as ReturnType;
    case 'int':
      return (value is int ? value : int.parse('$value')) as ReturnType;
    case 'bool':
      if (value is bool) {
        return value as ReturnType;
      }
      final valueString = '$value'.toLowerCase();
      return (valueString == 'true' || valueString == '1') as ReturnType;
    case 'double':
      return (value is double ? value : double.parse('$value')) as ReturnType;
    case 'Address':
      return Address.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AddressInput':
      return AddressInput.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdjustmentInput':
      return AdjustmentInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminCategory':
      return AdminCategory.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminCustomer':
      return AdminCustomer.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminCustomerPage':
      return AdminCustomerPage.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminDriver':
      return AdminDriver.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdminDriverInput':
      return AdminDriverInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminIssue':
      return AdminIssue.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdminIssuePage':
      return AdminIssuePage.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminLaundry':
      return AdminLaundry.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdminLaundryInput':
      return AdminLaundryInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminLogin':
      return AdminLogin.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdminOrder':
      return AdminOrder.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdminOrderInput':
      return AdminOrderInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminOrderRow':
      return AdminOrderRow.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminOrderRowPage':
      return AdminOrderRowPage.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminPayment':
      return AdminPayment.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdminPaymentPage':
      return AdminPaymentPage.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminSession':
      return AdminSession.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AppSettings':
      return AppSettings.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Arrival':
      return Arrival.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AuditEntry':
      return AuditEntry.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AuditEntryPage':
      return AuditEntryPage.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Availability':
      return Availability.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'BankilyPayInput':
      return BankilyPayInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'BookingState':
      return BookingState.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Broadcast':
      return Broadcast.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'CashLine':
      return CashLine.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'CashStatement':
      return CashStatement.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Category':
      return Category.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'CategoryInput':
      return CategoryInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CollectDone':
      return CollectDone.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Contact':
      return Contact.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'CountInput':
      return CountInput.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Customer':
      return Customer.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'CustomerOrder':
      return CustomerOrder.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CustomerUpdate':
      return CustomerUpdate.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Dashboard':
      return Dashboard.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DeliverDone':
      return DeliverDone.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DeliveryInput':
      return DeliveryInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DeliveryReport':
      return DeliveryReport.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Deposit':
      return Deposit.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DepositInput':
      return DepositInput.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Device':
      return Device.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DispatchInput':
      return DispatchInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DispatchOptions':
      return DispatchOptions.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DriverDay':
      return DriverDay.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DriverHistory':
      return DriverHistory.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DriverMe':
      return DriverMe.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DriverMission':
      return DriverMission.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DriverOption':
      return DriverOption.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DropoffDone':
      return DropoffDone.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Duty':
      return Duty.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Earnings':
      return Earnings.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'EarningsDay':
      return EarningsDay.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Evening':
      return Evening.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'EveningBooking':
      return EveningBooking.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EveningCount':
      return EveningCount.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'EveningDriver':
      return EveningDriver.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EveningLaundry':
      return EveningLaundry.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EveningPlan':
      return EveningPlan.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'EveningPlanInput':
      return EveningPlanInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EveningSend':
      return EveningSend.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'EveningSent':
      return EveningSent.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'FileRequest':
      return FileRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'FileUpload':
      return FileUpload.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'FinanceSummary':
      return FinanceSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Handover':
      return Handover.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'HandoverConfirm':
      return HandoverConfirm.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'HandoverInput':
      return HandoverInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Health':
      return Health.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Home':
      return Home.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Issue':
      return Issue.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'IssueInput':
      return IssueInput.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'IssueResolve':
      return IssueResolve.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'IssueUpdate':
      return IssueUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'ItemInput':
      return ItemInput.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'LaundryCategory':
      return LaundryCategory.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LaundryHistory':
      return LaundryHistory.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LaundryHistoryItem':
      return LaundryHistoryItem.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LaundryJob':
      return LaundryJob.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'LaundryLoad':
      return LaundryLoad.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'LaundryMe':
      return LaundryMe.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'LaundryUser':
      return LaundryUser.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'LivePosition':
      return LivePosition.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'MfaChallenge':
      return MfaChallenge.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'MfaVerify':
      return MfaVerify.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Name':
      return Name.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'NewPin':
      return NewPin.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'NotReady':
      return NotReady.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'NotSent':
      return NotSent.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Notification':
      return Notification.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'NotificationPage':
      return NotificationPage.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Occurred':
      return Occurred.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'OrderChange':
      return OrderChange.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'OrderEvent':
      return OrderEvent.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'OrderInput':
      return OrderInput.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'OrderProblem':
      return OrderProblem.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'OrderSummary':
      return OrderSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'OrderSummaryPage':
      return OrderSummaryPage.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'OtpChallenge':
      return OtpChallenge.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'OtpRequest':
      return OtpRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'OtpResult':
      return OtpResult.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'OtpVerify':
      return OtpVerify.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Payment':
      return Payment.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PaymentCheck':
      return PaymentCheck.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Payout':
      return Payout.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PayoutPage':
      return PayoutPage.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PayoutPaid':
      return PayoutPaid.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PayoutRun':
      return PayoutRun.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PickupDone':
      return PickupDone.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PinChange':
      return PinChange.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PinLogin':
      return PinLogin.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PinLoginResult':
      return PinLoginResult.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Point':
      return Point.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PositionBatch':
      return PositionBatch.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PositionPoint':
      return PositionPoint.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Price':
      return Price.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PriceInput':
      return PriceInput.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PriceLine':
      return PriceLine.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PriceRow':
      return PriceRow.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PriceVersion':
      return PriceVersion.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Problem':
      return Problem.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PublicConfig':
      return PublicConfig.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PushRegistration':
      return PushRegistration.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'QuoteInput':
      return QuoteInput.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'RatingInput':
      return RatingInput.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Reason':
      return Reason.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'ReceiveInput':
      return ReceiveInput.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Refresh':
      return Refresh.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'RefundInput':
      return RefundInput.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'ReleaseInput':
      return ReleaseInput.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Round':
      return Round.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'RoundOrder':
      return RoundOrder.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'SentMessage':
      return SentMessage.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'SentMessagePage':
      return SentMessagePage.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Session':
      return Session.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Signup':
      return Signup.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Slot':
      return Slot.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'SlotClosure':
      return SlotClosure.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'SlotDay':
      return SlotDay.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'SlotTemplate':
      return SlotTemplate.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'StaffInput':
      return StaffInput.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Stop':
      return Stop.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'StopFailed':
      return StopFailed.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'StopResult':
      return StopResult.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'StopSummary':
      return StopSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'TeamInput':
      return TeamInput.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'TeamMember':
      return TeamMember.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'TimelineStep':
      return TimelineStep.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Tokens':
      return Tokens.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'TrackedDriver':
      return TrackedDriver.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Tracking':
      return Tracking.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'TransitionInput':
      return TransitionInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Zone':
      return Zone.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'ZoneInput':
      return ZoneInput.fromJson(value as Map<String, dynamic>) as ReturnType;
    default:
      RegExpMatch? match;

      if (value is List && (match = _regList.firstMatch(targetType)) != null) {
        targetType = match![1]!; // ignore: parameter_assignments
        return value
                .map<BaseType>(
                  (dynamic v) => deserialize<BaseType, BaseType>(
                    v,
                    targetType,
                    growable: growable,
                  ),
                )
                .toList(growable: growable)
            as ReturnType;
      }
      if (value is Set && (match = _regSet.firstMatch(targetType)) != null) {
        targetType = match![1]!; // ignore: parameter_assignments
        return value
                .map<BaseType>(
                  (dynamic v) => deserialize<BaseType, BaseType>(
                    v,
                    targetType,
                    growable: growable,
                  ),
                )
                .toSet()
            as ReturnType;
      }
      if (value is Map && (match = _regMap.firstMatch(targetType)) != null) {
        targetType = match![1]!.trim(); // ignore: parameter_assignments
        return Map<String, BaseType>.fromIterables(
          value.keys as Iterable<String>,
          value.values.map(
            (dynamic v) => deserialize<BaseType, BaseType>(
              v,
              targetType,
              growable: growable,
            ),
          ),
        ) as ReturnType;
      }
      break;
  }
  throw Exception('Cannot deserialize');
}
