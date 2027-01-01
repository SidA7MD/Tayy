import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../words.dart';
import 'job_frame.dart';
import 'jobs_controller.dart';

/// Screen 3, عدّ القطع: the first count, or its correction within 15 minutes.
class CountView extends ConsumerStatefulWidget {
  const CountView({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<CountView> createState() => _CountViewState();
}

class _CountViewState extends ConsumerState<CountView> {
  static const _most = 500;

  Map<String, int> _pieces = {};
  bool _busy = false;
  String? _refused;

  @override
  void initState() {
    super.initState();
    final job = ref.read(jobsProvider).find(widget.orderId);
    _pieces = {
      for (final category in job?.categories ?? <LaundryCategory>[])
        category.id: category.quantity ?? 0,
    };
    _readStarted();
  }

  /// What was counted before a call, or before the app was closed.
  Future<void> _readStarted() async {
    final before = Map.of(_pieces);
    final started = await ref
        .read(jobsProvider.notifier)
        .startedCount(widget.orderId);
    if (!mounted || started == null || !_same(before, _pieces)) return;
    setState(() {
      for (final MapEntry(:key, :value) in started.entries) {
        if (_pieces.containsKey(key)) _pieces[key] = value;
      }
    });
  }

  static bool _same(Map<String, int> a, Map<String, int> b) =>
      a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

  void _set(String category, int quantity) {
    setState(() {
      _pieces[category] = quantity;
      _refused = null;
    });
    ref
        .read(jobsProvider.notifier)
        .keepCount(widget.orderId, Map.of(_pieces))
        .ignore();
  }

  /// Forty shirts are typed, not tapped.
  Future<void> _type(LaundryCategory category) async {
    final t = L10n.of(context);
    final text = TextEditingController();
    final typed = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        void done() {
          final number = int.tryParse(text.text.trim());
          Navigator.pop(context, number?.clamp(0, _most));
        }

        return SafeArea(
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              20,
              0,
              20,
              20 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ThiyabiField(
                  label: t.howMany(nameOf(t, category.name)),
                  controller: text,
                  keyboardType: TextInputType.number,
                  autofocus: true,
                  ltr: true,
                  maxLength: 3,
                  onSubmitted: (_) => done(),
                ),
                const SizedBox(height: 14),
                ThiyabiButton(label: t.save, onPressed: done),
              ],
            ),
          ),
        );
      },
    );
    if (typed != null && mounted) _set(category.id, typed);
  }

  Future<void> _confirm() async {
    setState(() {
      _busy = true;
      _refused = null;
    });
    final code = await ref
        .read(jobsProvider.notifier)
        .count(widget.orderId, Map.of(_pieces));
    if (!mounted) return;
    if (code == null) return leaveJob(context);
    setState(() {
      _busy = false;
      _refused = code;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final pieces = _pieces.values.fold(0, (sum, quantity) => sum + quantity);
    return JobFrame(
      orderId: widget.orderId,
      title: t.countTitle,
      allows: (job) =>
          _busy ||
          (!job.onHold &&
              (job.state == LaundryJobStateEnum.toCount ||
                  job.state == LaundryJobStateEnum.washing)),
      content: (job) {
        final correcting = job.state == LaundryJobStateEnum.washing;
        // Shown while counting, as in the design. What is paid is what the API answers.
        final amount = job.categories.fold(
          0,
          (sum, c) => sum + c.price * (_pieces[c.id] ?? 0),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ThiyabiCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          t.bagCount(job.bagLetters.length),
                          style: thiyabiText(15, FontWeight.w600),
                        ),
                      ),
                      Text(
                        isolate(job.bagLetters.join(' · ')),
                        style: thiyabiText(15, FontWeight.w600),
                      ),
                    ],
                  ),
                  if (job.separateWhites || job.lightStarch) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (job.separateWhites)
                          ThiyabiBadge(
                            label: t.separateWhites,
                            tone: BadgeTone.blue,
                          ),
                        if (job.lightStarch)
                          ThiyabiBadge(
                            label: t.lightStarch,
                            tone: BadgeTone.blue,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
            for (final category in job.categories) ...[
              _Line(
                category: category,
                quantity: _pieces[category.id] ?? 0,
                most: _most,
                onChanged: (quantity) => _set(category.id, quantity),
                onType: () => _type(category),
              ),
              const SizedBox(height: 10),
            ],
            _Total(pieces: pieces, amount: amount),
            const SizedBox(height: 10),
            Text(
              correcting ? t.correctHint : t.countHint,
              style: ThiyabiText.second,
            ),
            RefusalText(_refused),
          ],
        );
      },
      bottom: (job) => [
        ThiyabiButton.outline(
          label: t.problemCall,
          onPressed: _busy
              ? null
              : () => context.push('/jobs/${job.orderId}/issue'),
        ),
        ThiyabiButton(
          label: job.state == LaundryJobStateEnum.washing
              ? t.saveCount
              : t.startWashing,
          onPressed: _busy || pieces == 0 ? null : _confirm,
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.category,
    required this.quantity,
    required this.most,
    required this.onChanged,
    required this.onType,
  });

  final LaundryCategory category;
  final int quantity;
  final int most;
  final ValueChanged<int> onChanged;
  final VoidCallback onType;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final name = nameOf(t, category.name);
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 6, 8),
      decoration: BoxDecoration(
        color: ThiyabiColors.card,
        borderRadius: ThiyabiRadius.card,
        border: Border.all(color: ThiyabiColors.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: thiyabiText(15, FontWeight.w600)),
                Text(
                  formatMoney(category.price, localeOf(t)),
                  style: ThiyabiText.second,
                ),
              ],
            ),
          ),
          ThiyabiCounter(
            value: quantity,
            max: most,
            onChanged: onChanged,
            onType: onType,
            lessLabel: t.oneLess(name),
            moreLabel: t.oneMore(name),
          ),
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.pieces, required this.amount});

  final int pieces;
  final int amount;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 16,
        vertical: 13,
      ),
      decoration: const BoxDecoration(
        color: ThiyabiColors.navy,
        borderRadius: ThiyabiRadius.card,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              t.pieceCount(pieces),
              style: thiyabiText(14, FontWeight.w600, color: Colors.white),
            ),
          ),
          Text(
            formatMoney(amount, localeOf(t)),
            style: thiyabiText(20, FontWeight.w700, color: ThiyabiColors.amber),
          ),
        ],
      ),
    );
  }
}
