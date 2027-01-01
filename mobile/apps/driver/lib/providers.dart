import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tayy_api/session/session.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';

/// The API client of this phone. Made once in main.dart, replaced by a fake in tests.
final sessionProvider = Provider<TayySession>(
  (ref) => throw UnimplementedError('override in main'),
);

final preferencesProvider = Provider<Preferences>((ref) => Preferences());

/// The language chosen at start in main.dart: French on a French phone, Arabic on any other, or the last choice.
final initialLocaleProvider = Provider<Locale>((ref) => const Locale('ar'));

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => ref.watch(initialLocaleProvider);

  /// The Français / العربية button switches at once and is remembered.
  void toggle() {
    state = state.languageCode == 'ar'
        ? const Locale('fr')
        : const Locale('ar');
    ref.read(preferencesProvider).setLanguage(state.languageCode).ignore();
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

/// Now, replaced in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
