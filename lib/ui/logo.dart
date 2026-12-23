import 'package:material_ui/material_ui.dart';

import 'look.dart';

/// شعار «المجلد المفهرس»: كتاب مفتوح، صفحته اليمنى نموذج بخاناته، وعلى حافته خمسة ألسنة للمجموعات الخمس.
class VolumeLogo extends CustomPainter {
  // ألوان اللوجو ثابتة في كل الأشكال: كتاب أزرق على الفاتح، وأبيض على الملون والليلي
  const VolumeLogo({this.page = Colors.white, this.ink = const Color(0xFF00408F), this.tab = const Color(0xFF00B437), this.tabs = const Color(0xFF9DB9DF)});
  static const onLight = VolumeLogo(page: Color(0xFF00408F), ink: Colors.white, tabs: Color(0xFF7FA3D4));
  static VolumeLogo onHead(Look l) => l.solid || l.night ? const VolumeLogo() : onLight;
  static VolumeLogo onPage(Look l) => l.night ? const VolumeLogo() : onLight;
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
  bool shouldRepaint(VolumeLogo o) => o.page != page || o.ink != ink;
}
