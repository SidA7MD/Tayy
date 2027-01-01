import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import 'features/account/account_view.dart';
import 'features/addresses/address_form.dart';
import 'features/addresses/addresses_view.dart';
import 'features/booking/booking_view.dart';
import 'features/home/home_view.dart';
import 'features/orders/change_view.dart';
import 'features/orders/order_view.dart';
import 'features/orders/orders_view.dart';
import 'features/orders/pay_view.dart';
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
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _Tabs(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/', builder: (context, state) => const HomeView()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/orders',
                builder: (context, state) => const OrdersView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/account',
                builder: (context, state) => const AccountView(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/addresses',
        builder: (context, state) => const AddressesView(),
      ),
      GoRoute(
        path: '/addresses/new',
        builder: (context, state) => const AddressForm(),
      ),
      GoRoute(
        path: '/addresses/:id',
        builder: (context, state) =>
            AddressForm(addressId: state.pathParameters['id']),
      ),
      GoRoute(path: '/book', builder: (context, state) => const BookingView()),
      GoRoute(
        path: '/orders/:id',
        builder: (context, state) =>
            OrderView(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/orders/:id/pay',
        builder: (context, state) =>
            PayView(orderId: state.pathParameters['id']!),
      ),
      for (final part in OrderPart.values)
        GoRoute(
          path: '/orders/:id/${part.name}',
          builder: (context, state) =>
              ChangeOrderView(orderId: state.pathParameters['id']!, part: part),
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

/// Home, orders and account, each keeping its place while another is open.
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
          (icon: ThiyabiIcons.home, label: t.tabHome),
          (icon: ThiyabiIcons.orders, label: t.tabOrders),
          (icon: ThiyabiIcons.person, label: t.tabAccount),
        ],
      ),
    );
  }
}

class CustomerApp extends ConsumerWidget {
  const CustomerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Thiyabi',
      debugShowCheckedModeBanner: false,
      theme: thiyabiTheme(),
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
