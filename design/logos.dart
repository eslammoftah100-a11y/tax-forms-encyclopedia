import 'package:material_ui/material_ui.dart';

const kBlue = Color(0xFF00408F), kBlueDeep = Color(0xFF002F6C), kGreen = Color(0xFF00B437);

/// شعار «المجلد المفهرس»: كتاب مفتوح، صفحته اليمنى نموذج بخاناته، وعلى حافته خمسة ألسنة للمجموعات الخمس.
class VolumeLogo extends CustomPainter {
  const VolumeLogo({this.page = Colors.white, this.ink = kBlue, this.tab = kGreen, this.tabs = const Color(0xFF9DB9DF)});
  final Color page, ink, tab, tabs;
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width / 100);
    Path pg(bool right) {
      double x(double v) => right ? v : 100 - v;
      return Path()
        ..moveTo(x(50), 28)
        ..cubicTo(x(58), 20.5, x(72), 18.5, x(84), 20)
        ..lineTo(x(84), 74)
        ..cubicTo(x(72), 72.5, x(58), 74.5, x(50), 82)
        ..close();
    }

    for (var i = 0; i < 5; i++) {
      final y = 25.5 + i * 9.6;
      c.drawRRect(
        RRect.fromRectAndCorners(Rect.fromLTWH(80, y, i == 1 ? 15.5 : 11.5, 7.6), topRight: const Radius.circular(2.6), bottomRight: const Radius.circular(2.6)),
        Paint()..color = i == 1 ? tab : tabs,
      );
    }
    c.drawPath(pg(false), Paint()..color = page);
    c.drawPath(pg(true), Paint()..color = page);
    final seam = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;
    c.drawLine(const Offset(50, 28), const Offset(50, 82), seam);
    // سطور الصفحتين تتبع انحناءها
    void ln(bool right, double y, double a, double b, {double w = 3.2, Color? col}) {
      double x(double v) => right ? v : 100 - v;
      final p = Path()
        ..moveTo(x(a), y + (84 - a) * 0.10)
        ..quadraticBezierTo(x((a + b) / 2), y + (84 - (a + b) / 2) * 0.05, x(b), y);
      c.drawPath(
        p,
        Paint()
          ..color = col ?? ink
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = w,
      );
    }

    ln(true, 33, 58, 77);
    ln(true, 43, 58, 77, col: tab, w: 5.6);
    ln(true, 53, 58, 77);
    ln(true, 63, 66, 77);
    ln(false, 33, 58, 77);
    ln(false, 43, 58, 77);
    ln(false, 53, 58, 77);
    ln(false, 63, 58, 77);
    c.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

/// شعار «نون النماذج»: حرف النون، ونقطته مربع اختيار من نموذج وعليه علامة.
class NoonLogo extends CustomPainter {
  const NoonLogo({this.bowl = Colors.white, this.dot = kGreen, this.check = Colors.white});
  final Color bowl, dot, check;
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width / 100);
    final p = Path()
      ..moveTo(20, 39)
      ..lineTo(20, 48)
      ..cubicTo(20, 68, 33, 80, 50, 80)
      ..cubicTo(67, 80, 80, 68, 80, 48)
      ..lineTo(80, 31);
    c.drawPath(
      p,
      Paint()
        ..color = bowl
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 12.5,
    );
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(36.5, 24, 27, 27), const Radius.circular(5)), Paint()..color = dot);
    c.drawPath(
      Path()
        ..moveTo(43, 38)
        ..lineTo(48.2, 43.2)
        ..lineTo(57.2, 32.4),
      Paint()
        ..color = check
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    c.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}
