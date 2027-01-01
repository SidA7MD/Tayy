import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/thiyabi_api.dart';

import '../orders/orders_repository.dart';

/// Everything the home screen shows, in one call. Forgotten when the person signs out.
final homeProvider = FutureProvider.autoDispose<Home>(
  (ref) => ref.watch(ordersRepositoryProvider).home(),
  retry: (_, _) => null, // the screen has its own "try again"
);
