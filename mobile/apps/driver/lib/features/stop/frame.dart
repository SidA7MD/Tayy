import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tayy_ui/tayy_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../words.dart';
import '../day/day.dart';
import '../day/day_controller.dart';

/// The frame of a stop: the way back to the round, who it is, and what kind of stop.
class StopFrame extends StatelessWidget {
  const StopFrame({
    super.key,
    required this.stop,
    required this.title,
    required this.child,
    required this.bottom,
    this.subtitle,
  });

  final DayStop stop;
  final String title;
  final String? subtitle;
  final Widget child;
  final List<Widget> bottom;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final (label, tone) = kindOf(t, stop.kind);
    return TayyScreen(
      header: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TayyHeader(
              title: title,
              subtitle: subtitle,
              back: (label: t.round, onPressed: () => context.go('/')),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 12),
            child: TayyBadge(label: label, tone: tone),
          ),
        ],
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, button) in bottom.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            button,
          ],
        ],
      ),
      child: child,
    );
  }
}

/// Sends an action once, shows a refusal, and goes back to the round when the driver is free to leave.
mixin Acting<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool busy = false;

  /// The API's code of the last refusal.
  String? refused;

  /// True when the action is sent, or kept until there is network.
  Future<bool> act(
    DayStop stop,
    String kind, [
    Map<String, Object?> body = const {},
    String? photo,
  ]) async {
    setState(() {
      busy = true;
      refused = null;
    });
    final code = await ref
        .read(dayProvider.notifier)
        .act(stop, kind, body, photo);
    if (mounted) {
      setState(() {
        busy = false;
        refused = code;
      });
    }
    return code == null;
  }

  void leave() {
    if (mounted) context.go('/');
  }
}

class RefusalText extends StatelessWidget {
  const RefusalText(this.code, {super.key});

  final String? code;

  @override
  Widget build(BuildContext context) => code == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsetsDirectional.only(top: 12),
          child: Text(
            refusal(L10n.of(context), code!),
            style: tayyText(15, FontWeight.w600, color: TayyColors.error),
          ),
        );
}

/// A bag to tick, with its seal in large letters.
class BagTile extends StatelessWidget {
  const BagTile({
    super.key,
    required this.label,
    required this.on,
    required this.onChanged,
    this.onRemove,
  });

  final String label;
  final bool on;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(bottom: 10),
    child: Row(
      children: [
        Expanded(
          child: TayyToggle(label: label, on: on, onChanged: onChanged),
        ),
        if (onRemove != null)
          IconButton(
            onPressed: onRemove,
            tooltip: L10n.of(context).removeBag,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: const Icon(Icons.close, color: TayyColors.muted),
          ),
      ],
    ),
  );
}
