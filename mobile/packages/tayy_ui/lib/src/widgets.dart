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

  @override
  Widget build(BuildContext context) {
    const border = OutlineInputBorder(
      borderRadius: TayyRadius.control,
      borderSide: BorderSide(color: TayyColors.line),
    );
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      autofillHints: autofillHints,
      textDirection: ltr ? TextDirection.ltr : null,
      style: TayyText.body,
      decoration: InputDecoration(
        labelText: label,
        errorText: error,
        prefixText: prefix,
        prefixStyle: TayyText.body,
        filled: true,
        fillColor: TayyColors.card,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: TayyColors.navy, width: 1.5),
        ),
      ),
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
