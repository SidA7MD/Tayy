import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import 'app.dart';
import 'config.dart';
import 'features/sign_in/sign_in_controller.dart';
import 'providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  final preferences = Preferences();
  // Arabic for every driver, whatever the phone speaks, until he chooses French. The button is on every main screen.
  final language = await preferences.language() ?? 'ar';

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
      child: const DriverApp(),
    ),
  );
}
