import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import 'features/account/account_view.dart';
import 'features/cash/cash_controller.dart';
import 'features/cash/cash_view.dart';
import 'features/cash/past_view.dart';
import 'features/day/day_view.dart';
import 'features/sign_in/sign_in_controller.dart';
import 'features/sign_in/sign_in_views.dart';
import 'features/start/start_gate.dart';
import 'features/stop/coming_view.dart';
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
            ('/cash', CashView()),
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
        path: '/cash/hand-over',
        builder: (context, state) => const HandOverView(),
      ),
      GoRoute(
        path: '/cash/past',
        builder: (context, state) => const PastHandoversView(),
      ),
      GoRoute(path: '/days', builder: (context, state) => const PastDaysView()),
      GoRoute(
        path: '/coming/:id',
        builder: (context, state) =>
            ComingView(stopId: state.pathParameters['id']!),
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

/// The round, the cash and the profile: always one tap away.
class _Tabs extends ConsumerWidget {
  const _Tabs({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: ThiyabiTabs(
        current: shell.currentIndex,
        onTap: (index) {
          // A delivery may have been paid since: read the cash again each time it is opened.
          if (index == 1) ref.invalidate(cashProvider);
          shell.goBranch(index);
        },
        tabs: [
          (icon: ThiyabiIcons.round, label: t.tabRound),
          (icon: ThiyabiIcons.cash, label: t.tabCash),
          (icon: ThiyabiIcons.person, label: t.tabProfile),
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
      title: 'Thiyabi',
      debugShowCheckedModeBanner: false,
      theme: thiyabiTheme(),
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
