import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'colors.dart';
import 'icons.dart';
import 'theme.dart';

/// One filled amber button per screen; the second action is an outline. 52 dp high, easy to hit with a thumb.
class ThiyabiButton extends StatelessWidget {
  const ThiyabiButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.outline = false,
    this.onNavy = false,
  });

  const ThiyabiButton.outline({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.onNavy = false,
  }) : outline = true;

  final String label;
  final VoidCallback? onPressed;

  /// Before the words, when it says the same thing faster: a phone, an arrow on a map.
  final IconData? icon;
  final bool outline;

  /// On a dark screen: a light outline.
  final bool onNavy;

  @override
  Widget build(BuildContext context) {
    const size = Size.fromHeight(52);
    const shape = RoundedRectangleBorder(borderRadius: ThiyabiRadius.control);
    final ink = onPressed == null
        ? ThiyabiColors.muted
        : outline && onNavy
        ? Colors.white
        : ThiyabiColors.navy;
    final text = Text(
      label,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: ThiyabiText.button.copyWith(color: ink),
    );
    final child = icon == null
        ? text
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: ink),
              const SizedBox(width: 8),
              Flexible(child: text),
            ],
          );
    if (outline) {
      return OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: size,
          shape: shape,
          foregroundColor: ink,
          side: BorderSide(
            color: onNavy
                ? ThiyabiColors.navyLine
                : onPressed == null
                ? ThiyabiColors.line
                : ThiyabiColors.navy,
            width: 1.2,
          ),
        ),
        child: child,
      );
    }
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: size,
        shape: shape,
        elevation: 0,
        backgroundColor: ThiyabiColors.amber,
        foregroundColor: ThiyabiColors.navy,
        disabledBackgroundColor: ThiyabiColors.line,
      ),
      child: child,
    );
  }
}

/// A card with 16 px corners; the selected one has a 1.5 px navy border.
class ThiyabiCard extends StatelessWidget {
  const ThiyabiCard({
    super.key,
    required this.child,
    this.selected = false,
    this.onTap,
  });

  final Widget child;
  final bool selected;
  final VoidCallback? onTap;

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
          padding: const EdgeInsetsDirectional.all(16),
          child: child,
        ),
      ),
    );
  }
}

/// A state, in its color. The words come from the translation files.
class ThiyabiBadge extends StatelessWidget {
  const ThiyabiBadge({super.key, required this.label, required this.tone});

  final String label;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 10,
          vertical: 4,
        ),
        child: Text(
          label,
          style: thiyabiText(12, FontWeight.w600, color: tone.text),
        ),
      ),
    );
  }
}

/// A field with its name above it. Phone numbers and codes pass [ltr] so they stay left to right in Arabic.
class ThiyabiField extends StatelessWidget {
  const ThiyabiField({
    super.key,
    required this.label,
    this.controller,
    this.error,
    this.keyboardType,
    this.ltr = false,
    this.onChanged,
    this.onSubmitted,
    this.autofillHints,
    this.prefix,
    this.maxLength,
    this.maxLines = 1,
    this.autofocus = false,
    this.obscure = false,
    this.onNavy = false,
  });

  final String label;
  final TextEditingController? controller;
  final String? error;
  final TextInputType? keyboardType;
  final bool ltr;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;

  /// Fixed text before what is typed, such as +222. Always shown, so nobody types it again.
  final String? prefix;

  /// Typing stops there. No counter is shown.
  final int? maxLength;
  final int maxLines;
  final bool autofocus;

  /// Dots instead of what is typed, for a PIN.
  final bool obscure;

  /// Light text on the raised navy, for a field on a dark screen.
  final bool onNavy;

  @override
  Widget build(BuildContext context) {
    final ink = onNavy ? Colors.white : ThiyabiColors.navy;
    final wrong = onNavy ? ThiyabiColors.amber : ThiyabiColors.error;
    final text = thiyabiText(16, FontWeight.w400, color: ink);
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: ThiyabiRadius.control,
          borderSide: BorderSide(color: color, width: width),
        );
    final arabic = Directionality.of(context) == TextDirection.rtl;
    Widget field = TextField(
      key: ValueKey(label),
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      autofillHints: autofillHints,
      maxLength: maxLength,
      maxLines: maxLines,
      autofocus: autofocus,
      obscureText: obscure,
      textDirection: ltr ? TextDirection.ltr : null,
      // Typed left to right, and still beginning where the eye begins.
      textAlign: ltr && arabic && prefix == null
          ? TextAlign.right
          : TextAlign.start,
      cursorColor: ink,
      style: text,
      decoration: InputDecoration(
        counterText: maxLength == null ? null : '',
        prefixIcon: prefix == null
            ? null
            : Padding(
                padding: const EdgeInsetsDirectional.only(start: 16, end: 10),
                child: Text(
                  prefix!,
                  style: text.copyWith(
                    color: onNavy ? ThiyabiColors.onNavy : ThiyabiColors.muted,
                  ),
                ),
              ),
        prefixIconConstraints: const BoxConstraints(),
        contentPadding: EdgeInsetsDirectional.fromSTEB(
          prefix == null ? 16 : 0,
          17,
          16,
          17,
        ),
        filled: true,
        fillColor: onNavy ? ThiyabiColors.navyRaised : ThiyabiColors.card,
        enabledBorder: border(
          error != null
              ? wrong
              : onNavy
              ? ThiyabiColors.navyLine
              : ThiyabiColors.line,
        ),
        focusedBorder: border(
          onNavy ? ThiyabiColors.amber : ThiyabiColors.navy,
          1.3,
        ),
      ),
    );
    if (ltr) {
      field = Directionality(textDirection: TextDirection.ltr, child: field);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Read with the field itself, not twice.
        ExcludeSemantics(child: ThiyabiLabel(label, onNavy: onNavy)),
        Semantics(label: label, child: field),
        if (error != null) _Wrong(error!, color: wrong),
      ],
    );
  }
}

class _Wrong extends StatelessWidget {
  const _Wrong(this.text, {this.color = ThiyabiColors.error});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 2, top: 6),
    child: Text(
      text,
      style: thiyabiText(13, FontWeight.w400, color: color, height: 1.4),
    ),
  );
}

/// The name of a field, above it.
class ThiyabiLabel extends StatelessWidget {
  const ThiyabiLabel(this.text, {super.key, this.onNavy = false});

  final String text;
  final bool onNavy;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 2, bottom: 7),
    child: Text(
      text,
      style: thiyabiText(
        13,
        FontWeight.w400,
        color: onNavy ? ThiyabiColors.onNavy : ThiyabiColors.muted,
      ),
    ),
  );
}

/// A field that is chosen from a short list instead of typed.
class ThiyabiPicker<T> extends StatelessWidget {
  const ThiyabiPicker({
    super.key,
    required this.label,
    required this.hint,
    required this.options,
    required this.onChanged,
    this.value,
    this.error,
  });

  final String label;
  final String hint;

  /// Empty while the list is being read: the field then waits.
  final List<({T value, String label, String? note})> options;
  final T? value;
  final ValueChanged<T> onChanged;
  final String? error;

  Future<void> _choose(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final chosen = await showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(label, style: thiyabiText(20, FontWeight.w700)),
              const SizedBox(height: 14),
              for (final option in options) ...[
                ThiyabiCard(
                  selected: option.value == value,
                  onTap: () => Navigator.pop(context, option.value),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          option.label,
                          style: thiyabiText(15, FontWeight.w600),
                        ),
                      ),
                      if (option.note case final note?) ...[
                        ThiyabiBadge(label: note, tone: BadgeTone.amber),
                        const SizedBox(width: 10),
                      ],
                      ThiyabiRadio(selected: option.value == value),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
    if (chosen != null) onChanged(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final current = options.where((o) => o.value == value).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ThiyabiLabel(label),
        Material(
          color: ThiyabiColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: ThiyabiRadius.control,
            side: BorderSide(
              color: error == null ? ThiyabiColors.line : ThiyabiColors.error,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: options.isEmpty ? null : () => _choose(context),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 54),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        current?.label ?? hint,
                        style: thiyabiText(
                          16,
                          FontWeight.w400,
                          color: current == null
                              ? ThiyabiColors.muted
                              : ThiyabiColors.navy,
                        ),
                      ),
                    ),
                    if (current?.note case final note?) ...[
                      ThiyabiBadge(label: note, tone: BadgeTone.amber),
                      const SizedBox(width: 10),
                    ],
                    const Icon(
                      ThiyabiIcons.chevronDown,
                      size: 18,
                      color: ThiyabiColors.muted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (error != null) _Wrong(error!),
      ],
    );
  }
}

/// A short code in boxes, large enough to read in the sun. Digits go left to right in Arabic too.
class ThiyabiCode extends StatefulWidget {
  const ThiyabiCode({
    super.key,
    required this.label,
    required this.onChanged,
    this.length = 4,
    this.error,
  });

  final String label;
  final ValueChanged<String> onChanged;
  final int length;
  final String? error;

  @override
  State<ThiyabiCode> createState() => _ThiyabiCodeState();
}

class _ThiyabiCodeState extends State<ThiyabiCode> {
  final _code = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: ThiyabiLabel(widget.label)),
        // One hidden field takes the typing; the boxes only show it.
        Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            children: [
              Opacity(
                opacity: 0,
                child: Semantics(
                  label: widget.label,
                  child: TextField(
                    controller: _code,
                    focusNode: _focus,
                    keyboardType: TextInputType.number,
                    maxLength: widget.length,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (value) {
                      setState(() {});
                      widget.onChanged(value);
                    },
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  _focus.requestFocus();
                  // The keyboard may have been closed while the field kept the focus.
                  SystemChannels.textInput.invokeMethod<void>('TextInput.show');
                },
                child: Row(
                  children: [
                    for (var i = 0; i < widget.length; i++)
                      Expanded(
                        child: Container(
                          height: 58,
                          margin: EdgeInsetsDirectional.only(
                            end: i == widget.length - 1 ? 0 : 10,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: ThiyabiColors.card,
                            borderRadius: ThiyabiRadius.control,
                            border: Border.all(
                              color: widget.error != null
                                  ? ThiyabiColors.error
                                  : i == _code.text.length
                                  ? ThiyabiColors.navy
                                  : ThiyabiColors.line,
                              width: i == _code.text.length ? 1.3 : 1,
                            ),
                          ),
                          child: Text(
                            i < _code.text.length ? _code.text[i] : '',
                            style: thiyabiText(24, FontWeight.w700),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (widget.error != null) _Wrong(widget.error!),
      ],
    );
  }
}

/// The steps of a flow, such as the four of booking. Follows the reading direction.
class ThiyabiStepper extends StatelessWidget {
  const ThiyabiStepper({super.key, required this.steps, required this.current});

  final List<String> steps;

  /// Zero-based index of the step on screen.
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < steps.length; i++)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 4,
                  margin: const EdgeInsetsDirectional.only(end: 6),
                  decoration: BoxDecoration(
                    color: i <= current
                        ? ThiyabiColors.amber
                        : ThiyabiColors.line,
                    borderRadius: const BorderRadius.all(Radius.circular(2)),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  steps[i],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: i == current
                      ? thiyabiText(12, FontWeight.w600)
                      : thiyabiText(
                          12,
                          FontWeight.w400,
                          color: ThiyabiColors.muted,
                        ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A number between a minus and a plus. A button at its limit is grey. [emphasis] is the large one, for the bags.
class ThiyabiCounter extends StatelessWidget {
  const ThiyabiCounter({
    super.key,
    required this.value,
    required this.onChanged,
    required this.lessLabel,
    required this.moreLabel,
    this.min = 0,
    this.max = 500,
    this.emphasis = false,
    this.caption,
    this.onType,
  });

  final int value;
  final ValueChanged<int> onChanged;

  /// Read aloud by a screen reader, with the name of what is counted.
  final String lessLabel;
  final String moreLabel;
  final int min;
  final int max;
  final bool emphasis;
  final String? caption;

  /// Called when the number itself is touched, to type a big one instead of tapping plus forty times.
  final VoidCallback? onType;

  @override
  Widget build(BuildContext context) {
    Widget button(
      IconData icon,
      String label,
      int next, {
      bool filled = false,
    }) {
      final allowed = next >= min && next <= max;
      return IconButton(
        onPressed: allowed ? () => onChanged(next) : null,
        tooltip: label,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        padding: EdgeInsets.zero,
        icon: Container(
          width: emphasis ? 44 : 34,
          height: emphasis ? 44 : 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled && allowed ? ThiyabiColors.amber : null,
            border: filled && allowed
                ? null
                : Border.all(
                    color: allowed ? ThiyabiColors.muted : ThiyabiColors.line,
                  ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: allowed ? ThiyabiColors.navy : ThiyabiColors.line,
          ),
        ),
      );
    }

    final number = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        '$value',
        style: emphasis ? thiyabiText(36, FontWeight.w700) : ThiyabiText.name,
      ),
    );
    return Row(
      mainAxisSize: emphasis ? MainAxisSize.max : MainAxisSize.min,
      children: [
        button(ThiyabiIcons.minus, lessLabel, value - 1),
        if (emphasis)
          Expanded(
            child: Column(
              children: [
                number,
                if (caption != null) Text(caption!, style: ThiyabiText.second),
              ],
            ),
          )
        else
          SizedBox(
            width: onType == null ? 30 : 48,
            height: onType == null ? null : 48,
            child: onType == null
                ? number
                : InkWell(
                    onTap: onType,
                    onLongPress: onType,
                    borderRadius: ThiyabiRadius.control,
                    child: Center(child: number),
                  ),
          ),
        button(ThiyabiIcons.plus, moreLabel, value + 1, filled: emphasis),
      ],
    );
  }
}

/// The round mark at the end of something that is chosen alone.
class ThiyabiRadio extends StatelessWidget {
  const ThiyabiRadio({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: selected ? ThiyabiColors.navy : null,
      border: selected
          ? null
          : Border.all(color: ThiyabiColors.edge, width: 1.3),
    ),
    child: selected
        ? const DecoratedBox(
            decoration: BoxDecoration(
              color: ThiyabiColors.amber,
              shape: BoxShape.circle,
            ),
            child: SizedBox.square(dimension: 8),
          )
        : null,
  );
}

/// The square mark of something that can be ticked, as beside the terms and the bags.
class ThiyabiTick extends StatelessWidget {
  const ThiyabiTick({super.key, required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) => Container(
    width: 22,
    height: 22,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: on ? ThiyabiColors.navy : ThiyabiColors.card,
      borderRadius: const BorderRadius.all(Radius.circular(7)),
      border: Border.all(
        color: on ? ThiyabiColors.navy : ThiyabiColors.edge,
        width: 1.2,
      ),
    ),
    child: on
        ? const Icon(ThiyabiIcons.check, size: 14, color: Colors.white)
        : null,
  );
}

/// A choice that is on or off, such as "whites apart", or one of a few when [single].
class ThiyabiToggle extends StatelessWidget {
  const ThiyabiToggle({
    super.key,
    required this.label,
    required this.on,
    required this.onChanged,
    this.single = false,
    this.trailing,
  });

  final String label;
  final bool on;
  final ValueChanged<bool> onChanged;

  /// Only one of the list can be chosen: a round mark instead of a square one.
  final bool single;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: on,
      inMutuallyExclusiveGroup: single,
      child: Material(
        color: ThiyabiColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: ThiyabiRadius.control,
          side: BorderSide(
            color: on ? ThiyabiColors.navy : ThiyabiColors.line,
            width: on ? 1.3 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onChanged(!on),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 50),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              child: Row(
                children: [
                  if (single)
                    ThiyabiRadio(selected: on)
                  else
                    ThiyabiTick(on: on),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(label, style: thiyabiText(15, FontWeight.w500)),
                  ),
                  ?trailing,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two or three choices in one frame, such as cash or Bankily. A navy thumb slides under the chosen one.
class ThiyabiSegments<T> extends StatelessWidget {
  const ThiyabiSegments({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<(T, String)> options;

  /// Null, or none of the options: nothing is chosen yet.
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final chosen = options.indexWhere((option) => option.$1 == value);
    return Container(
      height: 56,
      padding: const EdgeInsetsDirectional.all(3),
      decoration: BoxDecoration(
        color: ThiyabiColors.card,
        borderRadius: ThiyabiRadius.control,
        border: Border.all(color: ThiyabiColors.line),
      ),
      child: Stack(
        children: [
          if (chosen >= 0)
            AnimatedAlign(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              alignment: AlignmentDirectional(
                options.length < 2 ? 0 : 2 * chosen / (options.length - 1) - 1,
                0,
              ),
              child: FractionallySizedBox(
                widthFactor: 1 / options.length,
                heightFactor: 1,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: ThiyabiColors.navy,
                    borderRadius: _round,
                  ),
                ),
              ),
            ),
          Material(
            type: MaterialType.transparency,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, (option, label)) in options.indexed)
                  Expanded(
                    child: Semantics(
                      selected: i == chosen,
                      button: true,
                      child: InkWell(
                        onTap: () => onChanged(option),
                        borderRadius: _round,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 8,
                          ),
                          child: Center(
                            // Three words on a small phone get smaller, never cut.
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                label,
                                style: thiyabiText(
                                  15,
                                  FontWeight.w600,
                                  color: i == chosen
                                      ? Colors.white
                                      : ThiyabiColors.muted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const _round = BorderRadius.all(Radius.circular(12));
}

/// A day to choose: its name over its number. The chosen one is navy.
class ThiyabiDayChip extends StatelessWidget {
  const ThiyabiDayChip({
    super.key,
    required this.name,
    required this.number,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final int number;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : ThiyabiColors.navy;
    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? ThiyabiColors.navy : ThiyabiColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: ThiyabiRadius.card,
          side: BorderSide(
            color: selected ? ThiyabiColors.navy : ThiyabiColors.line,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 4,
              vertical: 12,
            ),
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    name,
                    maxLines: 1,
                    style: thiyabiText(12, FontWeight.w400, color: color),
                  ),
                ),
                Text(
                  '$number',
                  style: thiyabiText(18, FontWeight.w700, color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A dark card with a promise: a small amber title and the line it is about.
class ThiyabiPromise extends StatelessWidget {
  const ThiyabiPromise({super.key, required this.title, required this.line});

  final String title;
  final String line;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsetsDirectional.all(16),
    decoration: const BoxDecoration(
      color: ThiyabiColors.navy,
      borderRadius: ThiyabiRadius.card,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: thiyabiText(12, FontWeight.w400, color: ThiyabiColors.amber),
        ),
        const SizedBox(height: 2),
        Text(
          line,
          style: thiyabiText(15, FontWeight.w600, color: Colors.white),
        ),
      ],
    ),
  );
}
