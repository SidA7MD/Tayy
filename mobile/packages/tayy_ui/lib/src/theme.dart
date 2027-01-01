import 'package:material_ui/material_ui.dart';

import 'colors.dart';

/// Corners: cards 18, buttons and fields 16, the sheet over the navy header 28 (docs/02-product.md).
abstract final class TayyRadius {
  static const card = BorderRadius.all(Radius.circular(18));
  static const control = BorderRadius.all(Radius.circular(16));
  static const sheet = BorderRadius.vertical(top: Radius.circular(28));
}

/// Readex Pro is a variable font: the weight is set on its axis as well as by name.
TextStyle tayyText(
  double size,
  FontWeight weight, {
  Color color = TayyColors.navy,
  double? height,
}) => TextStyle(
  fontFamily: 'ReadexPro',
  package: 'tayy_ui',
  fontSize: size,
  fontWeight: weight,
  fontVariations: [FontVariation.weight(weight.value.toDouble())],
  color: color,
  height: height,
);

/// Weights: 400 for text, 600 for names and buttons, 700 for big amounts.
abstract final class TayyText {
  static final amount = tayyText(28, FontWeight.w700);
  static final title = tayyText(22, FontWeight.w600);
  static final name = tayyText(16, FontWeight.w600);
  static final body = tayyText(15, FontWeight.w400, height: 1.4);
  static final second = tayyText(
    13,
    FontWeight.w400,
    color: TayyColors.muted,
    height: 1.45,
  );
  static final button = tayyText(16, FontWeight.w600);
}

/// The one theme of the three apps. Widgets outside tayy_ui use it through Theme.of, never Material directly.
ThemeData tayyTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: TayyColors.amber,
    primary: TayyColors.amber,
    onPrimary: TayyColors.navy,
    surface: TayyColors.card,
    onSurface: TayyColors.navy,
    error: TayyColors.error,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: TayyColors.page,
    fontFamily: 'packages/tayy_ui/ReadexPro',
    textTheme: TextTheme(
      headlineMedium: TayyText.amount,
      titleLarge: TayyText.title,
      titleMedium: TayyText.name,
      bodyMedium: TayyText.body,
      bodySmall: TayyText.second,
      labelLarge: TayyText.button,
    ),
    dividerColor: TayyColors.line,
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: TayyColors.amber,
      strokeWidth: 3,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: TayyColors.navy,
      contentTextStyle: TayyText.body.copyWith(color: Colors.white),
      shape: const RoundedRectangleBorder(borderRadius: TayyRadius.control),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: TayyColors.page,
      shape: RoundedRectangleBorder(borderRadius: TayyRadius.sheet),
      showDragHandle: true,
    ),
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
}
