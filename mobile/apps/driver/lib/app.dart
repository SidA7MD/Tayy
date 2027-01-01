import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tayy_ui/tayy_ui.dart';

import 'features/account/account_view.dart';
import 'features/day/day_view.dart';
import 'features/help/help_view.dart';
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
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _Tabs(shell: shell),
        branches: [
          for (final (path, view) in const [
            ('/', DayView()),
            ('/help', HelpView()),
            ('/account', AccountView()),
          ])
            StatefulShellBranch(
              routes: [GoRoute(path: path, builder: (context, state) => view)],
            ),
        ],
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInView(),
      ),
      GoRoute(
        path: '/new-pin',
        builder: (context, state) => const NewPinView(),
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

/// The round, how it works, and the profile: always one tap away.
class _Tabs extends StatelessWidget {
  const _Tabs({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: TayyTabs(
        current: shell.currentIndex,
        onTap: shell.goBranch,
        tabs: [
          (icon: Icons.route_outlined, label: t.tabRound),
          (icon: Icons.help_outline, label: t.tabHelp),
          (icon: Icons.person_outline, label: t.tabProfile),
        ],
      ),
    );
  }
}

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
