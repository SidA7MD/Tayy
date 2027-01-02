import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Asks again while the screen is open, and when the person comes back to the app: what others do appears by itself.
class ThiyabiFresh extends StatefulWidget {
  const ThiyabiFresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.every = const Duration(seconds: 30),
  });

  final VoidCallback onRefresh;
  final Widget child;
  final Duration every;

  @override
  State<ThiyabiFresh> createState() => _ThiyabiFreshState();
}

class _ThiyabiFreshState extends State<ThiyabiFresh> {
  late final Timer _timer;
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.every, (_) => widget.onRefresh());
    _life = AppLifecycleListener(onResume: () => widget.onRefresh());
  }

  @override
  void dispose() {
    _timer.cancel();
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Work that just arrived: the phone shakes and says it, whatever page is open.
void thiyabiNotice(BuildContext context, String text) {
  HapticFeedback.vibrate().ignore();
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 6)),
    );
}
