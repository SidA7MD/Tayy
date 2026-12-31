import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tayy_ui/tayy_ui.dart';

import 'features/start/start_views.dart';
import 'l10n/app_localizations.dart';
import 'providers.dart';

final routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    routes: [GoRoute(path: '/', builder: (context, state) => const _Home())],
  ),
);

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

/// Replaced by the welcome and sign-in screens (task 1.11).
class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Text(L10n.of(context).welcomeReady, style: TayyText.title),
    ),
  );
}
