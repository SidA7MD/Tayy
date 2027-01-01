namespace Thiyabi.Api.Infrastructure.Errors;

/// <summary>
/// The stable codes of docs/openapi.yaml. The apps translate them, so a code never changes meaning.
/// ContractTests fails when this list and the contract differ.
/// </summary>
public static class ErrorCodes
{
    // 400
    public const string ValidationFailed = "validation_failed";

    // 401
    public const string Unauthenticated = "unauthenticated";
    public const string CredentialsInvalid = "credentials_invalid";
    public const string MfaInvalid = "mfa_invalid";
    public const string RefreshReused = "refresh_reused";

    // 403
    public const string Forbidden = "forbidden";
    public const string AccountLocked = "account_locked";
    public const string PhoneBlocked = "phone_blocked";
    public const string NotYourStop = "not_your_stop";

    // 404
    public const string NotFound = "not_found";

    // 409
    public const string AddressInUse = "address_in_use";
    public const string AlreadyCancelled = "already_cancelled";
    public const string AlreadyPaid = "already_paid";
    public const string AlreadyRated = "already_rated";
    public const string CapacityBelowReserved = "capacity_below_reserved";
    public const string CategoryInUse = "category_in_use";
    public const string ClaimWindowClosed = "claim_window_closed";
    public const string CountLocked = "count_locked";
    public const string DriverBlocked = "driver_blocked";
    public const string HandoverOpen = "handover_open";
    public const string IdempotencyConflict = "idempotency_conflict";
    public const string InvalidTransition = "invalid_transition";
    public const string IssueClosed = "issue_closed";
    public const string LastOwner = "last_owner";
    public const string LaundryOverCapacity = "laundry_over_capacity";
    public const string LaundryPaused = "laundry_paused";
    public const string NotDelivered = "not_delivered";
    public const string NotFinalPrice = "not_final_price";
    public const string NothingToHandOver = "nothing_to_hand_over";
    public const string NothingToPay = "nothing_to_pay";
    public const string OffDuty = "off_duty";
    public const string OrderLocked = "order_locked";
    public const string PaymentPending = "payment_pending";
    public const string ReferenceUsed = "reference_used";
    public const string RoundChanged = "round_changed";
    public const string SlotClosed = "slot_closed";
    public const string SlotFull = "slot_full";
    public const string TooManyOpenOrders = "too_many_open_orders";
    public const string WorkInProgress = "work_in_progress";

    // 412
    public const string VersionConflict = "version_conflict";

    // 422
    public const string AmountMismatch = "amount_mismatch";
    public const string BagsMismatch = "bags_mismatch";
    public const string BelowMinimum = "below_minimum";
    public const string CodeWrong = "code_wrong";
    public const string CountEmpty = "count_empty";
    public const string DateInPast = "date_in_past";
    public const string FileTooLarge = "file_too_large";
    public const string LocationOutsideZone = "location_outside_zone";
    public const string OtpAttemptsExhausted = "otp_attempts_exhausted";
    public const string OtpExpired = "otp_expired";
    public const string OtpInvalid = "otp_invalid";
    public const string PinTooSimple = "pin_too_simple";
    public const string RefundTooHigh = "refund_too_high";
    public const string SignupTokenInvalid = "signup_token_invalid";
    public const string TermsOutdated = "terms_outdated";
    public const string ZoneClosed = "zone_closed";

    // 429
    public const string RateLimited = "rate_limited";

    // 500
    public const string InternalError = "internal_error";

    // 503
    public const string BankilyUnavailable = "bankily_unavailable";
    public const string BookingClosed = "booking_closed";
    public const string NotReady = "not_ready";
}
