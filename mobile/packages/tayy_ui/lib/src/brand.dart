import 'package:material_ui/material_ui.dart';

import 'colors.dart';

/// The mark of Tayy, a folded cloth: the corner turns over and shows its amber side.
class TayyMark extends StatelessWidget {
  const TayyMark({super.key, this.size = 28, this.child});

  final double size;

  /// On the cloth, such as the check of a booking.
  final Widget? child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: const _MarkPainter(),
    child: child == null
        ? null
        : SizedBox.square(
            dimension: size,
            child: Center(child: child),
          ),
  );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    final cloth = Path()
      ..moveTo(14, 0)
      ..lineTo(62, 0)
      ..lineTo(100, 38)
      ..lineTo(100, 86)
      ..arcToPoint(const Offset(86, 100), radius: const Radius.circular(14))
      ..lineTo(14, 100)
      ..arcToPoint(const Offset(0, 86), radius: const Radius.circular(14))
      ..lineTo(0, 14)
      ..arcToPoint(const Offset(14, 0), radius: const Radius.circular(14))
      ..close();
    final corner = Path()
      ..moveTo(62, 0)
      ..lineTo(100, 38)
      ..lineTo(74, 38)
      ..arcToPoint(const Offset(62, 26), radius: const Radius.circular(12))
      ..close();
    canvas
      ..drawPath(cloth, Paint()..color = TayyColors.card)
      ..drawPath(corner, Paint()..color = TayyColors.amber);
  }

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) => false;
}

/// The mark and the name, at the top of the first screen.
class TayyLogo extends StatelessWidget {
  const TayyLogo({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const TayyMark(),
      const SizedBox(width: 10),
      Text(
        'طيّ',
        style: const TextStyle(
          fontFamily: 'ReadexPro',
          package: 'tayy_ui',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          fontVariations: [FontVariation.weight(700)],
          color: Colors.white,
        ),
      ),
    ],
  );
}

/// Three pieces of clean linen, folded: the picture of the welcome screen.
class TayyFolded extends StatelessWidget {
  const TayyFolded({super.key, this.width = 218});

  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width, width * 144 / 218),
    painter: const _FoldedPainter(),
  );
}

class _FoldedPainter extends CustomPainter {
  const _FoldedPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 218);
    final cloth = Paint()..color = TayyColors.card;
    final seam = Paint()
      ..color = const Color(0xFFE3D9C4)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    RRect piece(double left, double top, double width) =>
        RRect.fromLTRBR(left, top, left + width, top + 39, _round);
    canvas
      ..drawRRect(
        RRect.fromLTRBAndCorners(
          37,
          0,
          181,
          58,
          topLeft: _round,
          topRight: _round,
        ),
        cloth,
      )
      ..drawPath(
        Path()
          ..moveTo(81, 0)
          ..lineTo(137, 0)
          ..lineTo(109, 27)
          ..close(),
        Paint()..color = TayyColors.amber,
      )
      ..drawRRect(piece(12, 62, 194), cloth)
      ..drawRRect(piece(0, 105, 218), cloth)
      ..drawLine(const Offset(20, 81), const Offset(159, 81), seam)
      ..drawLine(const Offset(9, 124), const Offset(176, 124), seam);
  }

  static const _round = Radius.circular(10);

  @override
  bool shouldRepaint(_FoldedPainter oldDelegate) => false;
}
