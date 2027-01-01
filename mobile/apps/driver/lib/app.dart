import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tayy_ui/tayy_ui.dart';

import 'features/account/account_view.dart';
import 'features/day/day_view.dart';
import 'features/sign_in/sign_in_controller.dart';
import 'features/sign_in/sign_in_views.dart';
import 'features/start/start_gate.dart';
import 'features/stop/stop_view.dart';
import 'features/stop/trouble_view.dart';
import 'l10n/app_localizations.dart';
import 'providers.dart';

/// Signed out, only the sign-in opens; with a PIN that was handed over, only the new PIN; then the round.
final routerProvider = Provider<GoRouter>((ref) {
  final access = ValueNotifier(ref.read(accessProvider));
  ref
    ..listen(accessProvider, (_, next) => access.value = next)
    ..onDispose(access.dispose);
  return GoRouter(
    refreshListenable: access,
    redirect: (context, state) {
      final at = state.matchedLocation;
      return switch (access.value) {
        Access.signedOut => at == '/sign-in' ? null : '/sign-in',
        Access.newPin => at == '/new-pin' ? null : '/new-pin',
        Access.signedIn => at == '/sign-in' || at == '/new-pin' ? '/' : null,
      };
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const DayView()),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInView(),
      ),
      GoRoute(
        path: '/new-pin',
        builder: (context, state) => const NewPinView(),
      ),
      GoRoute(
        path: '/account',
        builder: (context, state) => const AccountView(),
      ),
      GoRoute(
        path: '/stop/:id',
        builder: (context, state) =>
            StopView(stopId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/stop/:id/trouble',
        builder: (context, state) =>
            TroubleView(stopId: state.pathParameters['id']!),
      ),
    ],
  );
});

class DriverApp extends ConsumerWidget {
  const DriverApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Tayy',
      debugShowCheckedModeBanner: false,
      theme: tayyTheme(),
      locale: ref.watch(localeProvider),
      supportedLocales: L10n.supportedLocales,
      localizationsDelegates: const [
        L10n.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => StartGate(child: child!),
    );
  }
}
