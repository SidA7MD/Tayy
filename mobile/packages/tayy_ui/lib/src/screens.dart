import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'brand.dart';
import 'colors.dart';
import 'icons.dart';
import 'theme.dart';
import 'widgets.dart';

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
      padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 20),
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
                padding: const EdgeInsetsDirectional.fromSTEB(24, 18, 24, 20),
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
              TayyIcons.arrowLeft,
              size: 18,
              color: TayyColors.onNavy,
            ),
            label: Text(
              back.label,
              style: tayyText(13, FontWeight.w400, color: TayyColors.onNavy),
            ),
          ),
        Text(title, style: tayyText(23, FontWeight.w700, color: Colors.white)),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: tayyText(
              13,
              FontWeight.w400,
              color: highlight ? TayyColors.amber : TayyColors.onNavy,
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
          width: selected ? 1.3 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: 11,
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

/// The tabs at the bottom. The current one has its icon on an amber pill.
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
  Widget build(BuildContext context) => Material(
    color: TayyColors.card,
    shape: const BorderDirectional(top: BorderSide(color: TayyColors.line)),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
        child: Row(
          children: [
            for (final (i, tab) in tabs.indexed)
              Expanded(
                child: _Tab(
                  icon: tab.icon,
                  label: tab.label,
                  on: i == current,
                  onTap: () => onTap(i),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.label,
    required this.on,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: on,
    button: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: TayyRadius.control,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(top: 8, bottom: 9),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 56,
              height: 30,
              decoration: BoxDecoration(
                color: on ? TayyColors.amber : TayyColors.card,
                borderRadius: const BorderRadius.all(Radius.circular(999)),
              ),
              child: Icon(
                icon,
                size: 20,
                color: on ? TayyColors.navy : TayyColors.muted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tayyText(
                12,
                on ? FontWeight.w600 : FontWeight.w400,
                color: on ? TayyColors.navy : TayyColors.muted,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    ),
  );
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
    final reached = state != StageState.next;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: switch (state) {
                    StageState.done => TayyColors.navy,
                    StageState.current => TayyColors.amber,
                    StageState.next => TayyColors.page,
                  },
                  shape: BoxShape.circle,
                  border: reached
                      ? null
                      : Border.all(color: TayyColors.edge, width: 1.3),
                ),
                child: switch (state) {
                  StageState.done => const Icon(
                    TayyIcons.check,
                    size: 14,
                    color: Colors.white,
                  ),
                  StageState.current => const DecoratedBox(
                    decoration: BoxDecoration(
                      color: TayyColors.navy,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(dimension: 8),
                  ),
                  StageState.next => null,
                },
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 1.5,
                    color: state == StageState.done
                        ? TayyColors.navy
                        : TayyColors.line,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                top: 1,
                bottom: last ? 0 : 18,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: tayyText(
                      15,
                      reached ? FontWeight.w600 : FontWeight.w400,
                      color: reached ? TayyColors.navy : TayyColors.muted,
                    ),
                  ),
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

/// The header of a screen that is opened over another: a round way back, which step this is, and what is asked.
class TayyStepHeader extends StatelessWidget {
  const TayyStepHeader({
    super.key,
    required this.title,
    required this.back,
    this.step,
    this.subtitle,
  });

  final String title;

  /// "Step 2 of 4".
  final String? step;
  final ({String label, VoidCallback onPressed}) back;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            TayyRoundButton(
              icon: TayyIcons.arrowLeft,
              label: back.label,
              onPressed: back.onPressed,
            ),
            if (step case final step?) ...[
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  step,
                  textAlign: TextAlign.end,
                  style: tayyText(
                    12,
                    FontWeight.w400,
                    color: TayyColors.onNavy,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        TayyHeader(title: title, subtitle: subtitle),
      ],
    );
  }
}

/// A round button on the navy header: the way back, the language.
class TayyRoundButton extends StatelessWidget {
  const TayyRoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;

  /// Read aloud, and shown after a long press.
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton.outlined(
    onPressed: onPressed,
    tooltip: label,
    // 40 to the eye, 48 to the finger.
    constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
    padding: EdgeInsets.zero,
    style: IconButton.styleFrom(
      side: const BorderSide(color: TayyColors.navyLine),
      foregroundColor: Colors.white,
      tapTargetSize: MaterialTapTargetSize.padded,
    ),
    icon: Icon(icon, size: 18, color: Colors.white),
  );
}

/// The other language, in its own letters.
class TayyLanguagePill extends StatelessWidget {
  const TayyLanguagePill({
    super.key,
    required this.label,
    required this.onPressed,
    this.onNavy = true,
  });

  final String label;
  final VoidCallback onPressed;
  final bool onNavy;

  @override
  Widget build(BuildContext context) {
    final ink = onNavy ? Colors.white : TayyColors.navy;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(0, 38),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
        tapTargetSize: MaterialTapTargetSize.padded,
        shape: const StadiumBorder(),
        side: BorderSide(color: onNavy ? TayyColors.navyLine : TayyColors.edge),
      ),
      child: Text(label, style: tayyText(13, FontWeight.w600, color: ink)),
    );
  }
}

/// A dark screen without a sheet: the welcome, the driver's sign-in. [foot] stays at the bottom when there is room.
class TayyNight extends StatelessWidget {
  const TayyNight({super.key, required this.child, this.foot});

  final Widget child;
  final Widget? foot;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      backgroundColor: TayyColors.navy,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    child,
                    if (foot case final foot?)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(top: 32),
                        child: foot,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// One message and one thing to do: no network, maintenance, an old version, an error.
class TayyMessage extends StatelessWidget {
  const TayyMessage({
    super.key,
    required this.title,
    required this.body,
    this.note,
    this.language,
    this.action,
  });

  final String title;
  final String body;
  final String? note;
  final Widget? language;
  final ({String label, VoidCallback onPressed})? action;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.dark, // the clock is readable on cream
    child: Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (language case final language?)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: language,
                ),
              const Spacer(),
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: TayyColors.navy,
                    borderRadius: BorderRadius.all(Radius.circular(22)),
                  ),
                  child: const TayyMark(size: 32),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                title,
                style: tayyText(20, FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                body,
                style: tayyText(
                  15,
                  FontWeight.w400,
                  color: TayyColors.muted,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
              if (note case final note?) ...[
                const SizedBox(height: 8),
                Text(note, style: TayyText.second, textAlign: TextAlign.center),
              ],
              const Spacer(),
              if (action case final action?)
                TayyButton(label: action.label, onPressed: action.onPressed),
            ],
          ),
        ),
      ),
    ),
  );
}
