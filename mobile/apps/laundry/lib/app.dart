import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import 'features/account/account_view.dart';
import 'features/jobs/count_view.dart';
import 'features/jobs/issue_view.dart';
import 'features/jobs/job_view.dart';
import 'features/jobs/jobs_view.dart';
import 'features/jobs/receive_all_view.dart';
import 'features/jobs/receive_view.dart';
import 'features/money/history_view.dart';
import 'features/money/money_controller.dart';
import 'features/money/money_view.dart';
import 'features/sign_in/sign_in_controller.dart';
import 'features/sign_in/sign_in_views.dart';
import 'features/start/start_gate.dart';
import 'l10n/app_localizations.dart';
import 'providers.dart';

/// Signed out, only the sign-in opens; with a PIN that was handed over, only the new PIN; then the jobs.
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
            ('/', JobsView()),
            ('/money', MoneyView()),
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
        path: '/history',
        builder: (context, state) => const HistoryView(),
      ),
      GoRoute(
        path: '/history/:id',
        builder: (context, state) =>
            PastJobView(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/payouts/:id',
        builder: (context, state) =>
            PayoutView(payoutId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/receive',
        builder: (context, state) => const ReceiveAllView(),
      ),
      GoRoute(
        path: '/jobs/:id',
        builder: (context, state) =>
            JobView(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/jobs/:id/receive',
        builder: (context, state) =>
            ReceiveView(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/jobs/:id/count',
        builder: (context, state) =>
            CountView(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/jobs/:id/issue',
        builder: (context, state) =>
            IssueView(orderId: state.pathParameters['id']!),
      ),
    ],
  );
});

/// The jobs, what they have earned, and the laundry itself.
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
          // A job may have become ready since: read the money again each time it is opened.
          if (index == 1) {
            ref
              ..invalidate(moneyProvider)
              ..invalidate(historyProvider);
          }
          shell.goBranch(index);
        },
        tabs: [
          (icon: ThiyabiIcons.laundry, label: t.tabJobs),
          (icon: ThiyabiIcons.cash, label: t.tabMoney),
          (icon: ThiyabiIcons.shop, label: t.tabLaundry),
        ],
      ),
    );
  }
}

class LaundryApp extends ConsumerWidget {
  const LaundryApp({super.key});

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
