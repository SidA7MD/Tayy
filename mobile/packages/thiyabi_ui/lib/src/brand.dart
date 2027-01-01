import 'package:material_ui/material_ui.dart';

import 'brand_paths.dart';
import 'colors.dart';

/// The mark of Thiyabi, for navy backgrounds: clean clothes, folded, inside the two arrows of the pickup and the return.
class ThiyabiMark extends StatelessWidget {
  const ThiyabiMark({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _MarkPainter());
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 976)
      ..drawPath(markArrows, _cream)
      ..drawPath(markClothes, _cream)
      ..drawPath(markGold, _amber);
  }

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) => false;
}

/// The mark and the name, at the top of the first screen. The name is a drawing, so a screen reader needs the label.
class ThiyabiLogo extends StatelessWidget {
  const ThiyabiLogo({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'ثيابي',
    child: const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ThiyabiMark(size: 46),
        SizedBox(width: 10),
        CustomPaint(size: Size(68, 38), painter: _WordPainter()),
      ],
    ),
  );
}

class _WordPainter extends CustomPainter {
  const _WordPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 1046.5)
      ..drawPath(wordArabic, _cream)
      ..drawPath(wordLatin, _cream);
  }

  @override
  bool shouldRepaint(_WordPainter oldDelegate) => false;
}

/// The clothes of the mark without the arrows: the picture of the welcome screen.
class ThiyabiFolded extends StatelessWidget {
  const ThiyabiFolded({super.key, this.width = 218});

  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width, width * _clothes.height / _clothes.width),
    painter: const _FoldedPainter(),
  );
}

/// Where the clothes are inside the mark.
const _clothes = Rect.fromLTRB(61, 197.8, 915, 799);

class _FoldedPainter extends CustomPainter {
  const _FoldedPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / _clothes.width)
      ..translate(-_clothes.left, -_clothes.top)
      ..drawPath(markClothes, _cream)
      ..drawPath(markGold, _amber);
  }

  @override
  bool shouldRepaint(_FoldedPainter oldDelegate) => false;
}

final _cream = Paint()..color = ThiyabiColors.card;
final _amber = Paint()..color = ThiyabiColors.amber;
