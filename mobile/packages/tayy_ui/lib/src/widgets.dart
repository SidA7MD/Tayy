import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'colors.dart';
import 'theme.dart';

/// One filled amber button per screen; the second action is an outline. At least 48 dp high, 56 in the driver app.
class TayyButton extends StatelessWidget {
  const TayyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outline = false,
    this.large = false,
  });

  const TayyButton.outline({
    super.key,
    required this.label,
    required this.onPressed,
    this.large = false,
  }) : outline = true;

  final String label;
  final VoidCallback? onPressed;
  final bool outline;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final size = Size.fromHeight(large ? 56 : 48);
    final shape = const RoundedRectangleBorder(
      borderRadius: TayyRadius.control,
    );
    final text = Text(label, style: TayyText.button);
    if (outline) {
      return OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: size,
          shape: shape,
          foregroundColor: TayyColors.navy,
          side: const BorderSide(color: TayyColors.navy, width: 1.5),
        ),
        child: text,
      );
    }
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: size,
        shape: shape,
        backgroundColor: TayyColors.amber,
        foregroundColor: TayyColors.navy,
        disabledBackgroundColor: TayyColors.line,
      ),
      child: text,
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
      color: selected ? TayyColors.amberSoft : TayyColors.card,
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

/// A field with 12 px corners. Phone numbers and codes pass [ltr] so they stay left to right in Arabic.
class TayyField extends StatelessWidget {
  const TayyField({
    super.key,
    required this.label,
    this.controller,
    this.error,
    this.keyboardType,
    this.ltr = false,
    this.onChanged,
    this.autofillHints,
    this.prefix,
    this.maxLength,
    this.obscure = false,
    this.onNavy = false,
  });

  final String label;
  final TextEditingController? controller;
  final String? error;
  final TextInputType? keyboardType;
  final bool ltr;
  final ValueChanged<String>? onChanged;
  final Iterable<String>? autofillHints;

  /// Fixed text before what is typed, such as +222.
  final String? prefix;

  /// Typing stops there. No counter is shown.
  final int? maxLength;

  /// Dots instead of what is typed, for a PIN.
  final bool obscure;

  /// Light text on the raised navy, for a field on a dark screen.
  final bool onNavy;

  @override
  Widget build(BuildContext context) {
    final ink = onNavy ? Colors.white : TayyColors.navy;
    final text = TayyText.body.copyWith(color: ink);
    final border = OutlineInputBorder(
      borderRadius: TayyRadius.control,
      borderSide: BorderSide(
        color: onNavy ? TayyColors.muted : TayyColors.line,
      ),
    );
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      autofillHints: autofillHints,
      maxLength: maxLength,
      obscureText: obscure,
      textDirection: ltr ? TextDirection.ltr : null,
      cursorColor: ink,
      style: text,
      decoration: InputDecoration(
        labelText: label,
        errorText: error,
        counterText: maxLength == null ? null : '',
        prefixText: prefix,
        labelStyle: onNavy ? text.copyWith(color: TayyColors.line) : null,
        errorStyle: onNavy ? text.copyWith(color: TayyColors.amber) : null,
        prefixStyle: text,
        filled: true,
        fillColor: onNavy ? TayyColors.navyRaised : TayyColors.card,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(
            color: onNavy ? TayyColors.amber : TayyColors.navy,
            width: 1.5,
          ),
        ),
      ),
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
        Text(widget.label, style: TayyText.name),
        const SizedBox(height: 8),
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
                          height: 64,
                          margin: EdgeInsetsDirectional.only(
                            end: i == widget.length - 1 ? 0 : 8,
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
                              width: i == _code.text.length ? 1.5 : 1,
                            ),
                          ),
                          child: Text(
                            i < _code.text.length ? _code.text[i] : '',
                            style: TayyText.amount,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (widget.error != null) ...[
          const SizedBox(height: 6),
          Text(
            widget.error!,
            style: tayyText(14, FontWeight.w400, color: TayyColors.error),
          ),
        ],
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
        button(Icons.remove, lessLabel, value - 1),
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
          SizedBox(width: 30, child: number),
        button(Icons.add, moreLabel, value + 1, filled: emphasis),
      ],
    );
  }
}

/// The round mark at the end of a card that can be chosen.
class TayyRadio extends StatelessWidget {
  const TayyRadio({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: selected ? TayyColors.amber : null,
      border: Border.all(color: selected ? TayyColors.amber : TayyColors.line),
    ),
    child: selected
        ? const Icon(Icons.circle, size: 8, color: TayyColors.navy)
        : null,
  );
}

/// A choice that is on or off, such as "whites apart". On, it has the navy border and a check.
class TayyToggle extends StatelessWidget {
  const TayyToggle({
    super.key,
    required this.label,
    required this.on,
    required this.onChanged,
  });

  final String label;
  final bool on;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: on,
      child: Material(
        color: on ? TayyColors.amberSoft : TayyColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: TayyRadius.control,
          side: BorderSide(
            color: on ? TayyColors.navy : TayyColors.line,
            width: on ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onChanged(!on),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              child: Row(
                children: [
                  Icon(
                    on ? Icons.check_circle : Icons.circle_outlined,
                    size: 18,
                    color: on ? TayyColors.navy : TayyColors.muted,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(label, style: tayyText(14, FontWeight.w600)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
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
        Text(line, style: tayyText(16, FontWeight.w600, color: Colors.white)),
      ],
    ),
  );
}
