import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tayy_api/session/session.dart';

/// Tokens in the phone's secure storage (Android Keystore, iOS Keychain), and nothing else secret on the phone.
class SecureTokenStore implements TokenStore {
  SecureTokenStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _access = 'tayy.access';
  static const _refresh = 'tayy.refresh';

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

  Future<String?> language() => _storage.read(key: 'tayy.language');

  Future<void> setLanguage(String code) =>
      _storage.write(key: 'tayy.language', value: code);

  /// The booking someone started, as JSON (docs/05-mobile.md: closing the app loses nothing).
  Future<String?> bookingDraft() => _storage.read(key: 'tayy.booking');

  /// Null forgets it.
  Future<void> setBookingDraft(String? json) =>
      _storage.write(key: 'tayy.booking', value: json);
}
