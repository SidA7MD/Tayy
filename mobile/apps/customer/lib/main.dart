import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import 'app.dart';
import 'features/sign_in/sign_in_controller.dart';
import 'config.dart';
import 'providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  final preferences = Preferences();
  // French on a French phone, Arabic on any other, unless the person chose before (docs/05-mobile.md, screen 1).
  final saved = await preferences.language();
  final language =
      saved ??
      (PlatformDispatcher.instance.locale.languageCode == 'fr' ? 'fr' : 'ar');

  final session = ThiyabiSession(
    baseUrl: apiBaseUrl,
    store: SecureTokenStore(),
  );
  final signedIn = await session.isSignedIn;

  runApp(
    ProviderScope(
      overrides: [
        sessionProvider.overrideWithValue(session),
        initialSignedInProvider.overrideWithValue(signedIn),
        preferencesProvider.overrideWithValue(preferences),
        initialLocaleProvider.overrideWithValue(Locale(language)),
      ],
      child: const CustomerApp(),
    ),
  );
}
