import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import 'features/account/account_view.dart';
import 'features/jobs/count_view.dart';
import 'features/jobs/issue_view.dart';
import 'features/jobs/jobs_view.dart';
import 'features/jobs/receive_view.dart';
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

/// The jobs and the laundry itself. What it has earned joins them in phase 5.
class _Tabs extends StatelessWidget {
  const _Tabs({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: ThiyabiTabs(
        current: shell.currentIndex,
        onTap: shell.goBranch,
        tabs: [
          (icon: ThiyabiIcons.laundry, label: t.tabJobs),
          (icon: ThiyabiIcons.person, label: t.tabLaundry),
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
