import 'dart:ui';

/// The colors of docs/02-product.md, measured on the designs. Every text/background pair passes 4.5 to 1.
/// Never write amber text on a light background: 2.4 to 1.
abstract final class ThiyabiColors {
  static const navy = Color(0xFF0D131F);
  static const navyRaised = Color(0xFF1A2231);

  /// Around a small round or square mark on cream, where [line] is too light to be seen.
  static const edge = Color(0xFFCFC7B6);

  /// Borders and separators on navy.
  static const navyLine = Color(0xFF2D3748);

  /// Second lines on navy, 9 to 1.
  static const onNavy = Color(0xFFBDBAB2);
  static const amber = Color(0xFFD9963D);
  static const amberSoft = Color(0xFFF8EAD0);
  static const page = Color(0xFFF4EEE2);
  static const card = Color(0xFFFFF9F0);
  static const line = Color(0xFFE9E2D4);
  static const muted = Color(0xFF5D5C5A);

  /// The light that says someone is working. Only beside words, never as text.
  static const live = Color(0xFF2FA866);
  static const error = Color(0xFF8A2331);
}

/// Badge colors: a background and a darker text, readable at small sizes.
enum BadgeTone {
  /// À envoyer, استلام, جديد
  amber(Color(0xFFF6EEDA), Color(0xFF6B4E00)),

  /// En route, Livraison, ملغى
  orange(Color(0xFFF6E4DA), Color(0xFF8A3F12)),

  /// Lavage, إيداع, أخذ
  blue(Color(0xFFE2ECEA), Color(0xFF1F5673)),

  /// Prête, Livrée, توصيل
  green(Color(0xFFE0E6DA), Color(0xFF2F5B3C)),

  /// Problème
  red(Color(0xFFF0E2DC), Color(0xFF8A2331));

  const BadgeTone(this.background, this.text);

  final Color background;
  final Color text;
}
