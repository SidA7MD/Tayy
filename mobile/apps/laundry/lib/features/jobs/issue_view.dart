import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../calls.dart';
import '../../l10n/app_localizations.dart';
import 'job_frame.dart';
import 'jobs_controller.dart';
import 'jobs_view.dart';

/// مشكلة؟ اتصل بثيابي: a report with a photo, or a call. A stain seen before washing protects the laundry.
class IssueView extends ConsumerStatefulWidget {
  const IssueView({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<IssueView> createState() => _IssueViewState();
}

class _IssueViewState extends ConsumerState<IssueView> {
  final _note = TextEditingController();
  IssueInputTypeEnum? _type;
  String? _photo;
  bool _busy = false;
  String? _refused;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    final path = await ref.read(cameraProvider)();
    if (path != null && mounted) setState(() => _photo = path);
  }

  Future<void> _send(LaundryJob job, String label) async {
    final t = L10n.of(context);
    setState(() {
      _busy = true;
      _refused = null;
    });
    final note = _note.text.trim();
    final code = await ref
        .read(jobsProvider.notifier)
        .report(
          job.orderId,
          // The team reads a sentence, even when nobody typed one.
          IssueInput(type: _type!, description: note.isEmpty ? label : note),
          _photo,
        );
    if (!mounted) return;
    if (code != null) {
      return setState(() {
        _busy = false;
        _refused = code;
      });
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.issueSent)));
    leaveJob(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return JobFrame(
      orderId: widget.orderId,
      title: t.issueTitle,
      allows: (job) => true,
      content: (job) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (type, label) in _choices(t, job)) ...[
            ThiyabiToggle(
              label: label,
              on: _type == type,
              single: true,
              onChanged: (_) => setState(() => _type = type),
            ),
            const SizedBox(height: 8),
          ],
          if (_type == IssueInputTypeEnum.wrongBag) ...[
            Text(t.wrongBagHint, style: ThiyabiText.second),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 8),
          ThiyabiField(label: t.note, controller: _note, maxLength: 500),
          const SizedBox(height: 12),
          ThiyabiButton.outline(
            label: _photo == null ? t.photo : t.photoTaken,
            icon: _photo == null ? ThiyabiIcons.camera : ThiyabiIcons.check,
            onPressed: _busy ? null : _takePhoto,
          ),
          RefusalText(_refused),
        ],
      ),
      bottom: (job) => [
        const CallThiyabi(),
        ThiyabiButton(
          label: t.sendIssue,
          onPressed: _busy || _type == null
              ? null
              : () => _send(
                  job,
                  _choices(t, job).firstWhere((c) => c.$1 == _type).$2,
                ),
        ),
      ],
    );
  }

  /// Wrong bags are noticed before washing; after it, they would be a missing piece.
  static List<(IssueInputTypeEnum, String)> _choices(L10n t, LaundryJob job) =>
      [
        (IssueInputTypeEnum.stain, t.issue_stain),
        (IssueInputTypeEnum.damaged, t.issue_damaged),
        if (job.state == LaundryJobStateEnum.incoming ||
            job.state == LaundryJobStateEnum.toCount)
          (IssueInputTypeEnum.wrongBag, t.issue_wrong_bag)
        else
          (IssueInputTypeEnum.missingPiece, t.issue_missing_piece),
        (IssueInputTypeEnum.other, t.issue_other),
      ];
}
