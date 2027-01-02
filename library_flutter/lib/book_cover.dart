import 'package:flutter/material.dart';
import 'book.dart';

class BookCover extends StatelessWidget {
  final Book book;
  final String? title;
  const BookCover(this.book, {super.key, this.title});

  static const List<List<Color>> _palettes = [
    [Color(0xFFA4552F), Color(0xFFF3DDB0), Color(0xFFD08A55), Color(0xFF6E3519), Color(0xFFFFFFFF)],
    [Color(0xFFD0A24C), Color(0xFFF8E9BD), Color(0xFF9A5F2B), Color(0xFF63391A), Color(0xFF2A1608)],
    [Color(0xFF3C5A66), Color(0xFFBFD0D0), Color(0xFF6B8C96), Color(0xFF263C45), Color(0xFFFFFFFF)],
    [Color(0xFF6B2F33), Color(0xFFE3B39C), Color(0xFF98504C), Color(0xFF471C20), Color(0xFFFFFFFF)],
    [Color(0xFF4F6A4C), Color(0xFFEFDCA6), Color(0xFF33492F), Color(0xFF22331F), Color(0xFFFFFFFF)],
    [Color(0xFF574A6B), Color(0xFFE4CDB5), Color(0xFF3B3150), Color(0xFF292038), Color(0xFFFFFFFF)],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = _palettes[book.id % _palettes.length];
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: CustomPaint(
        painter: _CoverPainter(colors, book.categoryName(true)),
        child: SizedBox.expand(
          child: title == null
              ? null
              : LayoutBuilder(builder: (_, box) => _title(box.maxWidth, colors[4])),
        ),
      ),
    );
  }

  Widget _title(double width, Color color) {
    return Padding(
      padding: EdgeInsets.fromLTRB(width * .08, width * .09, width * .15, 0),
      child: ExcludeSemantics(
        child: Text(
          title!,
          textScaler: TextScaler.noScaling,
          maxLines: width < 120 ? 2 : 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: (width * .105).clamp(14.0, 20.0),
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class _CoverPainter extends CustomPainter {
  final List<Color> colors;
  final String category;
  const _CoverPainter(this.colors, this.category);

  @override
  void paint(Canvas canvas, Size size) {
    final light = Paint()..color = colors[1];
    final mid = Paint()..color = colors[2];
    final dark = Paint()..color = colors[3];
    final scale = size.width / 64;

    canvas.drawRect(Offset.zero & size, Paint()..color = colors[0]);
    canvas.save();
    canvas.translate(0, size.height - 90 * scale);
    canvas.scale(scale);
    switch (category) {
      case 'سيرة':
        canvas.drawCircle(const Offset(27, 90), 46, dark);
        canvas.drawCircle(const Offset(27, 90), 32, mid);
        canvas.drawCircle(const Offset(27, 90), 18, light);
      case 'رواية':
        canvas.drawCircle(const Offset(28, 48), 13, light);
        canvas.drawPath(
          Path()
            ..moveTo(0, 68)
            ..quadraticBezierTo(18, 56, 38, 66)
            ..quadraticBezierTo(58, 76, 64, 62)
            ..lineTo(64, 90)
            ..lineTo(0, 90)
            ..close(),
          mid,
        );
        canvas.drawPath(
          Path()
            ..moveTo(0, 80)
            ..quadraticBezierTo(22, 70, 64, 78)
            ..lineTo(64, 90)
            ..lineTo(0, 90)
            ..close(),
          dark,
        );
      case 'تاريخ':
        canvas.drawRect(const Rect.fromLTWH(6, 44, 46, 4), light);
        canvas.drawRRect(_arch(6, 52, 20), light);
        canvas.drawRRect(_arch(32, 52, 20), light);
        canvas.drawRRect(_arch(11, 61, 10), dark);
        canvas.drawRRect(_arch(37, 61, 10), dark);
      default:
        final vein = Paint()
          ..color = colors[0]
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round;
        canvas.drawPath(
          Path()
            ..moveTo(29, 84)
            ..cubicTo(12, 86, 13, 58, 29, 38)
            ..cubicTo(45, 58, 46, 86, 29, 84)
            ..close(),
          light,
        );
        canvas.drawLine(const Offset(29, 86), const Offset(29, 52), vein);
        canvas.drawLine(const Offset(29, 68), const Offset(36, 62), vein);
        canvas.drawLine(const Offset(29, 78), const Offset(37, 71), vein);
        canvas.drawLine(const Offset(29, 68), const Offset(22, 62), vein);
        canvas.drawLine(const Offset(29, 78), const Offset(21, 71), vein);
    }
    canvas.restore();
    canvas.drawRect(
      Rect.fromLTWH(size.width - 5 * scale, 0, 5 * scale, size.height),
      dark,
    );
  }

  RRect _arch(double left, double top, double width) =>
      RRect.fromRectAndCorners(
        Rect.fromLTRB(left, top, left + width, 90),
        topLeft: Radius.circular(width / 2),
        topRight: Radius.circular(width / 2),
      );

  @override
  bool shouldRepaint(_CoverPainter old) =>
      old.colors != colors || old.category != category;
}
