import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'colors.dart';
import 'theme.dart';

/// The frame of the designs: a navy header, and a cream sheet with 28 px corners over it.
class TayyScreen extends StatelessWidget {
  const TayyScreen({
    super.key,
    required this.header,
    required this.child,
    this.bottom,
    this.onRefresh,
  });

  final Widget header;
  final Widget child;

  /// Stays under the content: the main button of the screen.
  final Widget? bottom;
  final RefreshCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final Widget content = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 24),
      child: SizedBox(width: double.infinity, child: child),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light, // the clock is readable on navy
      child: Scaffold(
        backgroundColor: TayyColors.navy,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(24, 20, 24, 24),
                child: header,
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: TayyRadius.sheet,
                  child: ColoredBox(
                    color: TayyColors.page,
                    child: Column(
                      children: [
                        Expanded(
                          child: onRefresh == null
                              ? content
                              : RefreshIndicator(
                                  onRefresh: onRefresh!,
                                  child: content,
                                ),
                        ),
                        if (bottom != null)
                          SafeArea(
                            top: false,
                            child: Padding(
                              padding: const EdgeInsetsDirectional.fromSTEB(
                                20,
                                8,
                                20,
                                16,
                              ),
                              child: bottom,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The words on the navy header: an optional way back, the title, and a line under it.
class TayyHeader extends StatelessWidget {
  const TayyHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.highlight = false,
    this.back,
  });

  final String title;
  final String? subtitle;

  /// The line under the title in amber, for a promise such as "tomorrow before 7".
  final bool highlight;
  final ({String label, VoidCallback onPressed})? back;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (back case final back?)
          TextButton.icon(
            onPressed: back.onPressed,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(48, 48),
              alignment: AlignmentDirectional.centerStart,
            ),
            // Points the other way in Arabic by itself.
            icon: const Icon(
              Icons.arrow_back,
              size: 18,
              color: TayyColors.line,
            ),
            label: Text(
              back.label,
              style: tayyText(13, FontWeight.w400, color: TayyColors.line),
            ),
          ),
        Text(title, style: tayyText(24, FontWeight.w700, color: Colors.white)),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: tayyText(
              13,
              FontWeight.w400,
              color: highlight ? TayyColors.amber : TayyColors.line,
            ),
          ),
        ],
      ],
    );
  }
}

/// A round tinted icon, as beside each garment and address.
class TayyIconDisc extends StatelessWidget {
  const TayyIconDisc({super.key, required this.icon, required this.tone});

  final IconData icon;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(color: tone.background, shape: BoxShape.circle),
    child: Icon(icon, size: 20, color: tone.text),
  );
}

/// A card with an icon, a name, a second line, and something at the end: a price, a badge or an arrow.
class TayyRow extends StatelessWidget {
  const TayyRow({
    super.key,
    required this.icon,
    required this.tone,
    required this.title,
    this.second,
    this.trailing,
    this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final BadgeTone tone;
  final String title;
  final String? second;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TayyColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: TayyRadius.card,
        side: BorderSide(
          color: selected ? TayyColors.navy : TayyColors.line,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          child: Row(
            children: [
              TayyIconDisc(icon: icon, tone: tone),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: tayyText(15, FontWeight.w600)),
                    if (second != null) Text(second!, style: TayyText.second),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                // A long badge wraps instead of pushing the name away.
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 130),
                  child: trailing,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The tabs at the bottom. The current one is amber.
class TayyTabs extends StatelessWidget {
  const TayyTabs({
    super.key,
    required this.tabs,
    required this.current,
    required this.onTap,
  });

  final List<({IconData icon, String label})> tabs;
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    Widget pill({required bool on, required Widget child}) => Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 16,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: on ? TayyColors.amber : null,
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      ),
      child: child,
    );
    return Material(
      color: TayyColors.page,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final (i, tab) in tabs.indexed)
              Expanded(
                child: Semantics(
                  selected: i == current,
                  button: true,
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        vertical: 8,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          pill(
                            on: i == current,
                            child: Icon(
                              tab.icon,
                              size: 20,
                              color: i == current
                                  ? TayyColors.navy
                                  : TayyColors.muted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          pill(
                            on: i == current,
                            child: Text(
                              tab.label,
                              maxLines: 1,
                              style: i == current
                                  ? tayyText(12, FontWeight.w600)
                                  : tayyText(
                                      12,
                                      FontWeight.w400,
                                      color: TayyColors.muted,
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

enum StageState { done, current, next }

/// One stage of a line of stages, joined to the one after it.
class TayyStage extends StatelessWidget {
  const TayyStage({
    super.key,
    required this.label,
    required this.state,
    this.second,
    this.last = false,
  });

  final String label;
  final StageState state;
  final String? second;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final (fill, border, icon) = switch (state) {
      StageState.done => (TayyColors.navy, TayyColors.navy, Icons.check),
      StageState.current => (TayyColors.amber, TayyColors.amber, Icons.circle),
      StageState.next => (TayyColors.page, TayyColors.line, null),
    };
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: fill,
                  shape: BoxShape.circle,
                  border: Border.all(color: border, width: 2),
                ),
                child: icon == null
                    ? null
                    : Icon(
                        icon,
                        size: state == StageState.current ? 8 : 16,
                        color: state == StageState.current
                            ? TayyColors.navy
                            : Colors.white,
                      ),
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 2,
                    color: state == StageState.done
                        ? TayyColors.navy
                        : TayyColors.line,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                top: 2,
                bottom: last ? 0 : 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TayyText.name),
                  if (second != null) Text(second!, style: TayyText.second),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The header of one step of a flow: a round way back, which step this is, and what is asked.
class TayyStepHeader extends StatelessWidget {
  const TayyStepHeader({
    super.key,
    required this.title,
    required this.step,
    required this.back,
    this.subtitle,
  });

  final String title;

  /// "Step 2 of 4".
  final String step;
  final ({String label, VoidCallback onPressed}) back;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton.outlined(
              onPressed: back.onPressed,
              tooltip: back.label,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              style: IconButton.styleFrom(
                side: const BorderSide(color: TayyColors.muted),
              ),
              // Points the other way in Arabic by itself.
              icon: const Icon(Icons.arrow_back, size: 18, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                step,
                textAlign: TextAlign.end,
                style: tayyText(12, FontWeight.w400, color: TayyColors.line),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TayyHeader(title: title, subtitle: subtitle),
      ],
    );
  }
}
