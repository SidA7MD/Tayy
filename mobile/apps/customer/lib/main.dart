import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tayy_api/session/session.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';

import 'app.dart';
import 'config.dart';
import 'providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = Preferences();
  // French on a French phone, Arabic on any other, unless the person chose before (docs/05-mobile.md, screen 1).
  final saved = await preferences.language();
  final language =
      saved ??
      (PlatformDispatcher.instance.locale.languageCode == 'fr' ? 'fr' : 'ar');

  runApp(
    ProviderScope(
      overrides: [
        sessionProvider.overrideWithValue(
          TayySession(baseUrl: apiBaseUrl, store: SecureTokenStore()),
        ),
        preferencesProvider.overrideWithValue(preferences),
        initialLocaleProvider.overrideWithValue(Locale(language)),
      ],
      child: const CustomerApp(),
    ),
  );
}
