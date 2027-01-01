import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'colors.dart';
import 'icons.dart';
import 'theme.dart';

/// One filled amber button per screen; the second action is an outline. 52 dp high, easy to hit with a thumb.
class TayyButton extends StatelessWidget {
  const TayyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.outline = false,
    this.onNavy = false,
  });

  const TayyButton.outline({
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
    const shape = RoundedRectangleBorder(borderRadius: TayyRadius.control);
    final ink = onPressed == null
        ? TayyColors.muted
        : outline && onNavy
        ? Colors.white
        : TayyColors.navy;
    final text = Text(
      label,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TayyText.button.copyWith(color: ink),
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
                ? TayyColors.navyLine
                : onPressed == null
                ? TayyColors.line
                : TayyColors.navy,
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
        backgroundColor: TayyColors.amber,
        foregroundColor: TayyColors.navy,
        disabledBackgroundColor: TayyColors.line,
      ),
      child: child,
    );
  }
}

/// A card with 16 px corners; the selected one has a 1.5 px navy border.
class TayyCard extends StatelessWidget {
  const TayyCard({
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
          padding: const EdgeInsetsDirectional.all(16),
          child: child,
        ),
      ),
    );
  }
}

/// A state, in its color. The words come from the translation files.
class TayyBadge extends StatelessWidget {
  const TayyBadge({super.key, required this.label, required this.tone});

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
          style: tayyText(12, FontWeight.w600, color: tone.text),
        ),
      ),
    );
  }
}

/// A field with its name above it. Phone numbers and codes pass [ltr] so they stay left to right in Arabic.
class TayyField extends StatelessWidget {
  const TayyField({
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
    final ink = onNavy ? Colors.white : TayyColors.navy;
    final wrong = onNavy ? TayyColors.amber : TayyColors.error;
    final text = tayyText(16, FontWeight.w400, color: ink);
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: TayyRadius.control,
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
                    color: onNavy ? TayyColors.onNavy : TayyColors.muted,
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
        fillColor: onNavy ? TayyColors.navyRaised : TayyColors.card,
        enabledBorder: border(
          error != null
              ? wrong
              : onNavy
              ? TayyColors.navyLine
              : TayyColors.line,
        ),
        focusedBorder: border(onNavy ? TayyColors.amber : TayyColors.navy, 1.3),
      ),
    );
    if (ltr) {
      field = Directionality(textDirection: TextDirection.ltr, child: field);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Read with the field itself, not twice.
        ExcludeSemantics(child: TayyLabel(label, onNavy: onNavy)),
        Semantics(label: label, child: field),
        if (error != null) _Wrong(error!, color: wrong),
      ],
    );
  }
}

class _Wrong extends StatelessWidget {
  const _Wrong(this.text, {this.color = TayyColors.error});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 2, top: 6),
    child: Text(
      text,
      style: tayyText(13, FontWeight.w400, color: color, height: 1.4),
    ),
  );
}

/// The name of a field, above it.
class TayyLabel extends StatelessWidget {
  const TayyLabel(this.text, {super.key, this.onNavy = false});

  final String text;
  final bool onNavy;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 2, bottom: 7),
    child: Text(
      text,
      style: tayyText(
        13,
        FontWeight.w400,
        color: onNavy ? TayyColors.onNavy : TayyColors.muted,
      ),
    ),
  );
}

/// A field that is chosen from a short list instead of typed.
class TayyPicker<T> extends StatelessWidget {
  const TayyPicker({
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
              Text(label, style: tayyText(20, FontWeight.w700)),
              const SizedBox(height: 14),
              for (final option in options) ...[
                TayyCard(
                  selected: option.value == value,
                  onTap: () => Navigator.pop(context, option.value),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          option.label,
                          style: tayyText(15, FontWeight.w600),
                        ),
                      ),
                      if (option.note case final note?) ...[
                        TayyBadge(label: note, tone: BadgeTone.amber),
                        const SizedBox(width: 10),
                      ],
                      TayyRadio(selected: option.value == value),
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
        TayyLabel(label),
        Material(
          color: TayyColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: TayyRadius.control,
            side: BorderSide(
              color: error == null ? TayyColors.line : TayyColors.error,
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
                        style: tayyText(
                          16,
                          FontWeight.w400,
                          color: current == null
                              ? TayyColors.muted
                              : TayyColors.navy,
                        ),
                      ),
                    ),
                    if (current?.note case final note?) ...[
                      TayyBadge(label: note, tone: BadgeTone.amber),
                      const SizedBox(width: 10),
                    ],
                    const Icon(
                      TayyIcons.chevronDown,
                      size: 18,
                      color: TayyColors.muted,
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
class TayyCode extends StatefulWidget {
  const TayyCode({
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
  State<TayyCode> createState() => _TayyCodeState();
}

class _TayyCodeState extends State<TayyCode> {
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
        ExcludeSemantics(child: TayyLabel(widget.label)),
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
                            color: TayyColors.card,
                            borderRadius: TayyRadius.control,
                            border: Border.all(
                              color: widget.error != null
                                  ? TayyColors.error
                                  : i == _code.text.length
                                  ? TayyColors.navy
                                  : TayyColors.line,
                              width: i == _code.text.length ? 1.3 : 1,
                            ),
                          ),
                          child: Text(
                            i < _code.text.length ? _code.text[i] : '',
                            style: tayyText(24, FontWeight.w700),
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
class TayyStepper extends StatelessWidget {
  const TayyStepper({super.key, required this.steps, required this.current});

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
                    color: i <= current ? TayyColors.amber : TayyColors.line,
                    borderRadius: const BorderRadius.all(Radius.circular(2)),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  steps[i],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: i == current
                      ? tayyText(12, FontWeight.w600)
                      : tayyText(12, FontWeight.w400, color: TayyColors.muted),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A number between a minus and a plus. A button at its limit is grey. [emphasis] is the large one, for the bags.
class TayyCounter extends StatelessWidget {
  const TayyCounter({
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
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled && allowed ? TayyColors.amber : null,
            border: filled && allowed
                ? null
                : Border.all(
                    color: allowed ? TayyColors.muted : TayyColors.line,
                  ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: allowed ? TayyColors.navy : TayyColors.line,
          ),
        ),
      );
    }

    final number = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        '$value',
        style: emphasis ? tayyText(36, FontWeight.w700) : TayyText.name,
      ),
    );
    return Row(
      mainAxisSize: emphasis ? MainAxisSize.max : MainAxisSize.min,
      children: [
        button(TayyIcons.minus, lessLabel, value - 1),
        if (emphasis)
          Expanded(
            child: Column(
              children: [
                number,
                if (caption != null) Text(caption!, style: TayyText.second),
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
                    borderRadius: TayyRadius.control,
                    child: Center(child: number),
                  ),
          ),
        button(TayyIcons.plus, moreLabel, value + 1, filled: emphasis),
      ],
    );
  }
}

/// The round mark at the end of something that is chosen alone.
class TayyRadio extends StatelessWidget {
  const TayyRadio({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: selected ? TayyColors.navy : null,
      border: selected ? null : Border.all(color: TayyColors.edge, width: 1.3),
    ),
    child: selected
        ? const DecoratedBox(
            decoration: BoxDecoration(
              color: TayyColors.amber,
              shape: BoxShape.circle,
            ),
            child: SizedBox.square(dimension: 8),
          )
        : null,
  );
}

/// The square mark of something that can be ticked, as beside the terms and the bags.
class TayyTick extends StatelessWidget {
  const TayyTick({super.key, required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) => Container(
    width: 22,
    height: 22,
    decoration: BoxDecoration(
      color: on ? TayyColors.navy : TayyColors.card,
      borderRadius: const BorderRadius.all(Radius.circular(7)),
      border: Border.all(
        color: on ? TayyColors.navy : TayyColors.edge,
        width: 1.2,
      ),
    ),
    child: on
        ? const Icon(TayyIcons.check, size: 14, color: Colors.white)
        : null,
  );
}

/// A choice that is on or off, such as "whites apart", or one of a few when [single].
class TayyToggle extends StatelessWidget {
  const TayyToggle({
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
        color: TayyColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: TayyRadius.control,
          side: BorderSide(
            color: on ? TayyColors.navy : TayyColors.line,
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
                  if (single) TayyRadio(selected: on) else TayyTick(on: on),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(label, style: tayyText(15, FontWeight.w500)),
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

/// Two or three choices side by side, such as cash or Bankily. The chosen one is navy.
class TayySegments<T> extends StatelessWidget {
  const TayySegments({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (i, (option, label)) in options.indexed) ...[
        if (i > 0) const SizedBox(width: 10),
        Expanded(
          child: Semantics(
            selected: option == value,
            button: true,
            child: Material(
              color: option == value ? TayyColors.navy : TayyColors.card,
              shape: RoundedRectangleBorder(
                borderRadius: TayyRadius.control,
                side: BorderSide(
                  color: option == value ? TayyColors.navy : TayyColors.line,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onChanged(option),
                child: SizedBox(
                  height: 48,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 8,
                    ),
                    // Three words on a small phone get smaller, never cut.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: tayyText(
                          15,
                          FontWeight.w600,
                          color: option == value
                              ? Colors.white
                              : TayyColors.navy,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ],
  );
}

/// A day to choose: its name over its number. The chosen one is navy.
class TayyDayChip extends StatelessWidget {
  const TayyDayChip({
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
    final color = selected ? Colors.white : TayyColors.navy;
    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? TayyColors.navy : TayyColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: TayyRadius.card,
          side: BorderSide(color: selected ? TayyColors.navy : TayyColors.line),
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
                    style: tayyText(12, FontWeight.w400, color: color),
                  ),
                ),
                Text(
                  '$number',
                  style: tayyText(18, FontWeight.w700, color: color),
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
class TayyPromise extends StatelessWidget {
  const TayyPromise({super.key, required this.title, required this.line});

  final String title;
  final String line;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsetsDirectional.all(16),
    decoration: const BoxDecoration(
      color: TayyColors.navy,
      borderRadius: TayyRadius.card,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: tayyText(12, FontWeight.w400, color: TayyColors.amber),
        ),
        const SizedBox(height: 2),
        Text(line, style: tayyText(15, FontWeight.w600, color: Colors.white)),
      ],
    ),
  );
}
