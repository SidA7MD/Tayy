import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tayy_api/tayy_api.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';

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
                TayyField(
                  label: t.howMany(nameOf(t, category.name)),
                  controller: text,
                  keyboardType: TextInputType.number,
                  autofocus: true,
                  ltr: true,
                  maxLength: 3,
                  onSubmitted: (_) => done(),
                ),
                const SizedBox(height: 14),
                TayyButton(label: t.save, onPressed: done),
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
            TayyCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          t.bagCount(job.bagLetters.length),
                          style: tayyText(15, FontWeight.w600),
                        ),
                      ),
                      Text(
                        isolate(job.bagLetters.join(' · ')),
                        style: tayyText(15, FontWeight.w600),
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
                          TayyBadge(
                            label: t.separateWhites,
                            tone: BadgeTone.blue,
                          ),
                        if (job.lightStarch)
                          TayyBadge(label: t.lightStarch, tone: BadgeTone.blue),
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
              style: TayyText.second,
            ),
            RefusalText(_refused),
          ],
        );
      },
      bottom: (job) => [
        TayyButton.outline(
          label: t.problemCall,
          onPressed: _busy
              ? null
              : () => context.push('/jobs/${job.orderId}/issue'),
        ),
        TayyButton(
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
        color: TayyColors.card,
        borderRadius: TayyRadius.card,
        border: Border.all(color: TayyColors.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: tayyText(15, FontWeight.w600)),
                Text(
                  formatMoney(category.price, localeOf(t)),
                  style: TayyText.second,
                ),
              ],
            ),
          ),
          TayyCounter(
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
        color: TayyColors.navy,
        borderRadius: TayyRadius.card,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              t.pieceCount(pieces),
              style: tayyText(14, FontWeight.w600, color: Colors.white),
            ),
          ),
          Text(
            formatMoney(amount, localeOf(t)),
            style: tayyText(20, FontWeight.w700, color: TayyColors.amber),
          ),
        ],
      ),
    );
  }
}
