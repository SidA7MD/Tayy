import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tayy_ui/tayy_ui.dart';

import 'features/account/account_view.dart';
import 'features/home/home_view.dart';
import 'features/orders/order_view.dart';
import 'features/sign_in/sign_in_controller.dart';
import 'features/sign_in/sign_in_views.dart';
import 'features/start/start_views.dart';
import 'l10n/app_localizations.dart';
import 'providers.dart';

const _signInPaths = {'/welcome', '/sign-in', '/sign-up', '/code'};

/// Signed out, only the sign-in screens open; signed in, they lead to the app.
final routerProvider = Provider<GoRouter>((ref) {
  final signedIn = ValueNotifier(ref.read(signedInProvider));
  ref
    ..listen(signedInProvider, (_, next) => signedIn.value = next)
    ..onDispose(signedIn.dispose);
  return GoRouter(
    refreshListenable: signedIn,
    redirect: (context, state) {
      final onSignIn = _signInPaths.contains(state.matchedLocation);
      if (!signedIn.value && !onSignIn) return '/welcome';
      if (signedIn.value && onSignIn) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeView()),
      GoRoute(
        path: '/account',
        builder: (context, state) => const AccountView(),
      ),
      GoRoute(
        path: '/orders/:id',
        builder: (context, state) =>
            OrderView(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeView(),
      ),
      GoRoute(path: '/sign-in', builder: (context, state) => const PhoneView()),
      GoRoute(
        path: '/sign-up',
        builder: (context, state) => const SignUpView(),
      ),
      GoRoute(path: '/code', builder: (context, state) => const CodeView()),
    ],
  );
});

class CustomerApp extends ConsumerWidget {
  const CustomerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Tayy',
      debugShowCheckedModeBanner: false,
      theme: tayyTheme(),
      locale: ref.watch(localeProvider),
      supportedLocales: L10n.supportedLocales,
      // The app's texts, then Material's own, from material_ui (Flutter 3.50 moved Material out of the core).
      localizationsDelegates: const [
        L10n.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => StartGate(child: child!),
    );
  }
}
