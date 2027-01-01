import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:thiyabi_api/session/session.dart';

/// Tokens in the phone's secure storage (Android Keystore, iOS Keychain), and nothing else secret on the phone.
class SecureTokenStore implements TokenStore {
  SecureTokenStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _access = 'thiyabi.access';
  static const _refresh = 'thiyabi.refresh';

  @override
  Future<StoredTokens?> read() async {
    final access = await _storage.read(key: _access);
    final refresh = await _storage.read(key: _refresh);
    return access == null || refresh == null
        ? null
        : StoredTokens(access: access, refresh: refresh);
  }

  @override
  Future<void> write(StoredTokens tokens) async {
    await _storage.write(key: _access, value: tokens.access);
    await _storage.write(key: _refresh, value: tokens.refresh);
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _access);
    await _storage.delete(key: _refresh);
  }
}

/// Small choices the person made on this phone, such as the language.
class Preferences {
  Preferences([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<String?> language() => _storage.read(key: 'thiyabi.language');

  Future<void> setLanguage(String code) =>
      _storage.write(key: 'thiyabi.language', value: code);

  /// The booking someone started, as JSON (docs/05-mobile.md: closing the app loses nothing).
  Future<String?> bookingDraft() => _storage.read(key: 'thiyabi.booking');

  /// Null forgets it.
  Future<void> setBookingDraft(String? json) =>
      _storage.write(key: 'thiyabi.booking', value: json);

  /// The driver's round as the server last sent it, and what it does not have yet, as JSON. Both hold addresses and
  /// phone numbers: like everything here, they are encrypted on the phone.
  Future<String?> driverDay() => _storage.read(key: 'thiyabi.driver.day');

  Future<void> setDriverDay(String? json) =>
      _storage.write(key: 'thiyabi.driver.day', value: json);

  Future<String?> driverQueue() => _storage.read(key: 'thiyabi.driver.queue');

  Future<void> setDriverQueue(String? json) =>
      _storage.write(key: 'thiyabi.driver.queue', value: json);

  /// Whose round this phone holds.
  Future<String?> driverPhone() => _storage.read(key: 'thiyabi.driver.phone');

  Future<void> setDriverPhone(String? phone) =>
      _storage.write(key: 'thiyabi.driver.phone', value: phone);

  /// The jobs of the laundry as the server last sent them, as JSON.
  Future<String?> laundryJobs() => _storage.read(key: 'thiyabi.laundry.jobs');

  Future<void> setLaundryJobs(String? json) =>
      _storage.write(key: 'thiyabi.laundry.jobs', value: json);

  /// The counts someone started and has not sent, by order, as JSON: a call in the middle of a count loses nothing.
  Future<String?> laundryCounts() =>
      _storage.read(key: 'thiyabi.laundry.counts');

  Future<void> setLaundryCounts(String? json) =>
      _storage.write(key: 'thiyabi.laundry.counts', value: json);
}
