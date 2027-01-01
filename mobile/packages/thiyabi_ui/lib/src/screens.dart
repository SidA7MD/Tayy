import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'brand.dart';
import 'colors.dart';
import 'icons.dart';
import 'theme.dart';
import 'widgets.dart';

/// The frame of the designs: a navy header, and a cream sheet with 28 px corners over it.
class ThiyabiScreen extends StatelessWidget {
  const ThiyabiScreen({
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
        backgroundColor: ThiyabiColors.navy,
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
                  borderRadius: ThiyabiRadius.sheet,
                  child: ColoredBox(
                    color: ThiyabiColors.page,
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
class ThiyabiHeader extends StatelessWidget {
  const ThiyabiHeader({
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
              ThiyabiIcons.arrowLeft,
              size: 18,
              color: ThiyabiColors.onNavy,
            ),
            label: Text(
              back.label,
              style: thiyabiText(
                13,
                FontWeight.w400,
                color: ThiyabiColors.onNavy,
              ),
            ),
          ),
        Text(
          title,
          style: thiyabiText(23, FontWeight.w700, color: Colors.white),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: thiyabiText(
              13,
              FontWeight.w400,
              color: highlight ? ThiyabiColors.amber : ThiyabiColors.onNavy,
            ),
          ),
        ],
      ],
    );
  }
}

/// A round tinted icon, as beside each garment and address.
class ThiyabiIconDisc extends StatelessWidget {
  const ThiyabiIconDisc({super.key, required this.icon, required this.tone});

  final IconData icon;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: tone.background, shape: BoxShape.circle),
    child: Icon(icon, size: 20, color: tone.text),
  );
}

/// A card with an icon, a name, a second line, and something at the end: a price, a badge or an arrow.
class ThiyabiRow extends StatelessWidget {
  const ThiyabiRow({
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
      color: ThiyabiColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: ThiyabiRadius.card,
        side: BorderSide(
          color: selected ? ThiyabiColors.navy : ThiyabiColors.line,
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
              ThiyabiIconDisc(icon: icon, tone: tone),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: thiyabiText(15, FontWeight.w600)),
                    if (second != null)
                      Text(second!, style: ThiyabiText.second),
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

/// The tabs at the bottom, on a sheet with round corners. They stay together in the middle, so two tabs are not lost at the
/// two ends of a wide phone. The current one has its icon on an amber pill.
class ThiyabiTabs extends StatelessWidget {
  const ThiyabiTabs({
    super.key,
    required this.tabs,
    required this.current,
    required this.onTap,
  });

  final List<({IconData icon, String label})> tabs;
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: ThiyabiColors.card,
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      boxShadow: [
        BoxShadow(
          color: Color(0x140D131F),
          blurRadius: 16,
          offset: Offset(0, -4),
        ),
      ],
    ),
    child: Material(
      type: MaterialType.transparency,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final (i, tab) in tabs.indexed)
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 136),
                    child: _Tab(
                      icon: tab.icon,
                      label: tab.label,
                      on: i == current,
                      onTap: () => onTap(i),
                    ),
                  ),
                ),
            ],
          ),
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
    // The whole cell answers the finger; only the pill shows it.
    child: InkWell(
      onTap: onTap,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 10),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 64,
                height: 32,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Opens from the middle, behind an icon that does not move.
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOut,
                      width: on ? 64 : 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: on
                            ? ThiyabiColors.amber
                            : ThiyabiColors.amber.withValues(alpha: 0),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(16),
                        ),
                      ),
                    ),
                    Icon(
                      icon,
                      size: 22,
                      color: on ? ThiyabiColors.navy : ThiyabiColors.muted,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: thiyabiText(
                  12,
                  on ? FontWeight.w600 : FontWeight.w400,
                  color: on ? ThiyabiColors.navy : ThiyabiColors.muted,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

enum StageState { done, current, next }

/// One stage of a line of stages, joined to the one after it.
class ThiyabiStage extends StatelessWidget {
  const ThiyabiStage({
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
                    StageState.done => ThiyabiColors.navy,
                    StageState.current => ThiyabiColors.amber,
                    StageState.next => ThiyabiColors.page,
                  },
                  shape: BoxShape.circle,
                  border: reached
                      ? null
                      : Border.all(color: ThiyabiColors.edge, width: 1.3),
                ),
                child: switch (state) {
                  StageState.done => const Icon(
                    ThiyabiIcons.check,
                    size: 14,
                    color: Colors.white,
                  ),
                  StageState.current => const DecoratedBox(
                    decoration: BoxDecoration(
                      color: ThiyabiColors.navy,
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
                        ? ThiyabiColors.navy
                        : ThiyabiColors.line,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                top: 2.5, // the first line beside the middle of the circle
                bottom: last ? 0 : 18,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: thiyabiText(
                      15,
                      reached ? FontWeight.w600 : FontWeight.w400,
                      color: reached ? ThiyabiColors.navy : ThiyabiColors.muted,
                    ),
                  ),
                  if (second != null) Text(second!, style: ThiyabiText.second),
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
class ThiyabiStepHeader extends StatelessWidget {
  const ThiyabiStepHeader({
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
            ThiyabiRoundButton(
              icon: ThiyabiIcons.arrowLeft,
              label: back.label,
              onPressed: back.onPressed,
            ),
            if (step case final step?) ...[
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  step,
                  textAlign: TextAlign.end,
                  style: thiyabiText(
                    12,
                    FontWeight.w400,
                    color: ThiyabiColors.onNavy,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        ThiyabiHeader(title: title, subtitle: subtitle),
      ],
    );
  }
}

/// A round button on the navy header: the way back, the language.
class ThiyabiRoundButton extends StatelessWidget {
  const ThiyabiRoundButton({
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
      side: const BorderSide(color: ThiyabiColors.navyLine),
      foregroundColor: Colors.white,
      tapTargetSize: MaterialTapTargetSize.padded,
    ),
    icon: Icon(icon, size: 18, color: Colors.white),
  );
}

/// The other language, in its own letters.
class ThiyabiLanguagePill extends StatelessWidget {
  const ThiyabiLanguagePill({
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
    final ink = onNavy ? Colors.white : ThiyabiColors.navy;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(0, 38),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
        tapTargetSize: MaterialTapTargetSize.padded,
        shape: const StadiumBorder(),
        side: BorderSide(
          color: onNavy ? ThiyabiColors.navyLine : ThiyabiColors.edge,
        ),
      ),
      child: Text(label, style: thiyabiText(13, FontWeight.w600, color: ink)),
    );
  }
}

/// A dark screen without a sheet: the welcome, the driver's sign-in. [foot] stays at the bottom when there is room.
class ThiyabiNight extends StatelessWidget {
  const ThiyabiNight({super.key, required this.child, this.foot});

  final Widget child;
  final Widget? foot;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      backgroundColor: ThiyabiColors.navy,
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
class ThiyabiMessage extends StatelessWidget {
  const ThiyabiMessage({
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
                    color: ThiyabiColors.navy,
                    borderRadius: BorderRadius.all(Radius.circular(22)),
                  ),
                  child: const ThiyabiMark(size: 48),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                title,
                style: thiyabiText(20, FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                body,
                style: thiyabiText(
                  15,
                  FontWeight.w400,
                  color: ThiyabiColors.muted,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
              if (note case final note?) ...[
                const SizedBox(height: 8),
                Text(
                  note,
                  style: ThiyabiText.second,
                  textAlign: TextAlign.center,
                ),
              ],
              const Spacer(),
              if (action case final action?)
                ThiyabiButton(label: action.label, onPressed: action.onPressed),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The one big number of a page on navy, with what it is and what happens to it: money that waits, cash to hand over.
class ThiyabiAmount extends StatelessWidget {
  const ThiyabiAmount({
    super.key,
    required this.label,
    required this.amount,
    this.line,
    this.foot,
  });

  final String label;
  final String amount;
  final String? line;

  /// Smaller numbers under it, side by side.
  final List<({String value, String label})>? foot;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: 20,
      vertical: 18,
    ),
    decoration: const BoxDecoration(
      color: ThiyabiColors.navy,
      borderRadius: ThiyabiRadius.card,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: thiyabiText(13, FontWeight.w400, color: ThiyabiColors.onNavy),
        ),
        const SizedBox(height: 2),
        // A large amount on a small phone gets smaller, never cut.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            amount,
            style: thiyabiText(32, FontWeight.w700, color: ThiyabiColors.amber),
          ),
        ),
        if (line != null) ...[
          const SizedBox(height: 2),
          Text(
            line!,
            style: thiyabiText(
              13,
              FontWeight.w400,
              color: Colors.white,
              height: 1.45,
            ),
          ),
        ],
        if (foot case final foot?) ...[
          const Padding(
            padding: EdgeInsetsDirectional.symmetric(vertical: 14),
            child: Divider(height: 1, color: ThiyabiColors.navyLine),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final part in foot)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        part.value,
                        style: thiyabiText(
                          17,
                          FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        part.label,
                        style: thiyabiText(
                          12,
                          FontWeight.w400,
                          color: ThiyabiColors.onNavy,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ],
    ),
  );
}

/// One month, and an arrow to the one before and the one after. Without [onNext] it is the last one.
class ThiyabiMonth extends StatelessWidget {
  const ThiyabiMonth({
    super.key,
    required this.label,
    required this.previous,
    required this.next,
    required this.onPrevious,
    this.onNext,
  });

  final String label;

  /// Read aloud, and shown on a long press.
  final String previous;
  final String next;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.all(3),
    decoration: BoxDecoration(
      color: ThiyabiColors.card,
      borderRadius: ThiyabiRadius.control,
      border: Border.all(color: ThiyabiColors.line),
    ),
    child: Row(
      children: [
        // Both arrows are the same drawing, which turns by itself in Arabic.
        IconButton(
          tooltip: previous,
          onPressed: onPrevious,
          icon: const RotatedBox(
            quarterTurns: 2,
            child: Icon(ThiyabiIcons.chevronRight, size: 20),
          ),
        ),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: thiyabiText(15, FontWeight.w600),
          ),
        ),
        IconButton(
          tooltip: next,
          onPressed: onNext,
          icon: const Icon(ThiyabiIcons.chevronRight, size: 20),
        ),
      ],
    ),
  );
}
