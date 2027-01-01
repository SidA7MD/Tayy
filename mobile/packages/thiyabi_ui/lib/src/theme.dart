import 'package:material_ui/material_ui.dart';

import 'colors.dart';

/// Corners: cards 18, buttons and fields 16, the sheet over the navy header 28 (docs/02-product.md).
abstract final class ThiyabiRadius {
  static const card = BorderRadius.all(Radius.circular(18));
  static const control = BorderRadius.all(Radius.circular(16));
  static const sheet = BorderRadius.vertical(top: Radius.circular(28));
}

/// Readex Pro is a variable font: the weight is set on its axis as well as by name.
TextStyle thiyabiText(
  double size,
  FontWeight weight, {
  Color color = ThiyabiColors.navy,
  double? height,
}) => TextStyle(
  fontFamily: 'ReadexPro',
  package: 'thiyabi_ui',
  fontSize: size,
  fontWeight: weight,
  fontVariations: [FontVariation.weight(weight.value.toDouble())],
  color: color,
  height: height,
);

/// Weights: 400 for text, 600 for names and buttons, 700 for big amounts.
abstract final class ThiyabiText {
  static final amount = thiyabiText(28, FontWeight.w700);
  static final title = thiyabiText(22, FontWeight.w600);
  static final name = thiyabiText(16, FontWeight.w600);
  static final body = thiyabiText(15, FontWeight.w400, height: 1.4);
  static final second = thiyabiText(
    13,
    FontWeight.w400,
    color: ThiyabiColors.muted,
    height: 1.45,
  );
  static final button = thiyabiText(16, FontWeight.w600);
}

/// The one theme of the three apps. Widgets outside thiyabi_ui use it through Theme.of, never Material directly.
ThemeData thiyabiTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: ThiyabiColors.amber,
    primary: ThiyabiColors.amber,
    onPrimary: ThiyabiColors.navy,
    surface: ThiyabiColors.card,
    onSurface: ThiyabiColors.navy,
    error: ThiyabiColors.error,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: ThiyabiColors.page,
    fontFamily: 'packages/thiyabi_ui/ReadexPro',
    textTheme: TextTheme(
      headlineMedium: ThiyabiText.amount,
      titleLarge: ThiyabiText.title,
      titleMedium: ThiyabiText.name,
      bodyMedium: ThiyabiText.body,
      bodySmall: ThiyabiText.second,
      labelLarge: ThiyabiText.button,
    ),
    dividerColor: ThiyabiColors.line,
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: ThiyabiColors.amber,
      strokeWidth: 3,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: ThiyabiColors.navy,
      contentTextStyle: ThiyabiText.body.copyWith(color: Colors.white),
      shape: const RoundedRectangleBorder(borderRadius: ThiyabiRadius.control),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: ThiyabiColors.page,
      shape: RoundedRectangleBorder(borderRadius: ThiyabiRadius.sheet),
      showDragHandle: true,
    ),
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
}
