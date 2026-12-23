// الاتجاه الثاني: «نون». أزرق كامل، بطاقات بنماذج مصغرة، وخانات مربعة داخل بطاقات.
import 'package:material_ui/material_ui.dart';
import 'common.dart';
import 'logos.dart';

const ink = Color(0xFF10203A), mut = Color(0xFF64748B), sheet = Color(0xFFF4F7FC);
TextStyle t(double s, {FontWeight w = FontWeight.w400, Color c = ink, double h = 1.5}) => TextStyle(fontFamily: 'Almarai', fontSize: s, fontWeight: w, color: c, height: h, decoration: TextDecoration.none);
const xb = FontWeight.w800, bd = FontWeight.w700;

Widget emblem(double d) => Container(
  width: d,
  height: d,
  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
  child: Image.asset('assets/images/eta_emblem.png', filterQuality: FilterQuality.high),
);

final screens = <(String, Widget)>[
  ('icon', const Center(child: IconB(size: 320))),
  ('splash', const SplashB()),
  ('home', const HomeB()),
  ('fill', const FillB()),
  ('about', const AboutB()),
];

class IconB extends StatelessWidget {
  const IconB({super.key, required this.size});
  final double size;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * 0.23),
    child: Container(width: size, height: size, color: kBlue, padding: EdgeInsets.all(size * 0.09), child: const CustomPaint(painter: NoonLogo())),
  );
}

/// شبكة خانات خافتة كأنها ورقة نموذج.
class _Grid extends CustomPainter {
  const _Grid();
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = const Color(0x14FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    const h = 46.0;
    for (var i = 0; i * h < s.height; i++) {
      final y = i * h;
      c.drawLine(Offset(0, y), Offset(s.width, y), p);
      final cut = [0.62, 0.35, 0.78, 0.5, 0.25][i % 5] * s.width;
      c.drawLine(Offset(cut, y), Offset(cut, y + h), p);
      if (i.isEven) c.drawLine(Offset(cut * 0.5, y), Offset(cut * 0.5, y + h), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

class SplashB extends StatelessWidget {
  const SplashB({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: kBlue,
    body: Stack(
      children: [
        const Positioned.fill(child: CustomPaint(painter: _Grid())),
        Positioned(top: 56, left: 24, child: emblem(54)),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(width: 168, height: 168, child: CustomPaint(painter: NoonLogo())),
              const SizedBox(height: 10),
              Text('موسوعة النماذج', style: t(33, w: xb, c: Colors.white, h: 1.35)),
              Text('الضريبية', style: t(33, w: xb, c: Colors.white, h: 1.35)),
              const SizedBox(height: 50),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 52,
          child: Column(children: [Text('إعداد وتصميم', style: t(13.5, c: const Color(0xFFC3D5EE))), Text(owner, style: t(19, w: bd, c: Colors.white))]),
        ),
      ],
    ),
  );
}

/// نموذج مصغر يميز كل مجموعة.
class _Mini extends CustomPainter {
  const _Mini(this.k);
  final int k;
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width / 44);
    final paper = RRect.fromRectAndRadius(const Rect.fromLTWH(4, 1, 36, 48), const Radius.circular(3));
    c.drawRRect(paper, Paint()..color = Colors.white);
    c.drawRRect(
      paper,
      Paint()
        ..color = kBlue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    final b = Paint()..color = kBlue, l = Paint()..color = const Color(0xFFB9CBE6), g = Paint()..color = kGreen;
    void bar(double x, double y, double w, [double h = 2.4, Paint? p]) => c.drawRect(Rect.fromLTWH(x, y, w, h), p ?? l);
    final st = Paint()
      ..color = kBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    bar(22, 6, 14, 2.6, b);
    switch (k) {
      case 0: // بطاقة
        c.drawRect(const Rect.fromLTWH(9, 14, 26, 14), st);
        c.drawRect(const Rect.fromLTWH(27, 17, 5.5, 8), g);
        bar(12, 18, 12);
        bar(12, 23, 9);
        bar(9, 34, 26);
        bar(16, 40, 19);
      case 1: // جدول
        for (var i = 0; i < 5; i++) {
          c.drawRect(Rect.fromLTWH(9, 13 + i * 6, 26, 6), st);
        }
        c.drawLine(const Offset(18, 13), const Offset(18, 43), st);
        c.drawRect(const Rect.fromLTWH(9.6, 37.6, 7.8, 4.8), g);
      case 2: // ميعاد جلسة
        bar(9, 13, 26);
        bar(9, 18, 26);
        c.drawRect(const Rect.fromLTWH(12, 24, 20, 13), Paint()..color = kGreen);
        bar(15, 27.5, 14, 2, Paint()..color = Colors.white);
        bar(18, 31.5, 11, 2, Paint()..color = Colors.white);
        bar(9, 42, 10);
        bar(25, 42, 10);
      case 3: // مبلغ
        bar(9, 13, 26);
        c.drawRect(const Rect.fromLTWH(9, 19, 26, 9), Paint()..color = kGreen);
        bar(13, 22.4, 18, 2.4, Paint()..color = Colors.white);
        bar(9, 33, 26);
        bar(15, 39, 20);
      default: // شهادة
        bar(12, 13, 20);
        bar(9, 19, 26);
        bar(9, 24.5, 26);
        c.drawCircle(const Offset(22, 37), 6, g);
        c.drawPath(
          Path()
            ..moveTo(19, 37)
            ..lineTo(21.3, 39.3)
            ..lineTo(25.2, 34.8),
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.7,
        );
    }
    c.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

class HomeB extends StatelessWidget {
  const HomeB({super.key});
  @override
  Widget build(BuildContext context) {
    Widget tile(int i, {bool wide = false}) {
      final (g, d, n, _) = groups[i];
      final cnt = '$n ${n > 10 ? 'نموذجاً' : (n == 2 ? 'نموذجان' : 'نماذج')}'.replaceFirst('2 نموذجان', 'نموذجان');
      return Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: const [BoxShadow(color: Color(0x12002F6C), blurRadius: 14, offset: Offset(0, 4))]),
        child: wide
            ? Row(
                children: [
                  SizedBox(width: 52, height: 60, child: CustomPaint(painter: _Mini(i))),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Text(g, style: t(17.5, w: xb)), Text(d, style: t(12.5, c: mut), maxLines: 1, overflow: TextOverflow.ellipsis), Text(cnt, style: t(13, w: bd, c: kBlue))],
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 46, height: 53, child: CustomPaint(painter: _Mini(i))),
                  const SizedBox(height: 12),
                  Text(g, style: t(16, w: xb, h: 1.35)),
                  const SizedBox(height: 3),
                  Text(cnt, style: t(13, w: bd, c: kBlue)),
                ],
              ),
      );
    }

    return Scaffold(
      backgroundColor: sheet,
      bottomNavigationBar: Container(
        color: sheet,
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 22),
        child: Container(
          height: 62,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Color(0x1A002F6C), blurRadius: 18, offset: Offset(0, 4))]),
          child: Row(
            children: [
              for (final (i, (ic, l)) in const [(Icons.auto_stories_rounded, 'الموسوعة'), (Icons.inventory_2_outlined, 'المحفوظات'), (Icons.badge_outlined, 'الممولون'), (Icons.menu_rounded, 'المزيد')].indexed)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(ic, size: 23, color: i == 0 ? kBlue : mut),
                      Text(l, style: t(11.5, w: i == 0 ? xb : FontWeight.w400, c: i == 0 ? kBlue : mut)),
                      Container(width: 18, height: 3, decoration: BoxDecoration(color: i == 0 ? kGreen : Colors.transparent, borderRadius: BorderRadius.circular(2))),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 236,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
              child: Container(color: kBlue, child: const CustomPaint(painter: _Grid())),
            ),
          ),
          ListView(
            padding: const EdgeInsets.fromLTRB(18, 52, 18, 10),
            children: [
              Row(
                children: [
                  const SizedBox(width: 46, height: 46, child: CustomPaint(painter: NoonLogo())),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Text('موسوعة النماذج الضريبية', style: t(19, w: xb, c: Colors.white, h: 1.35)), Text('43 نموذجاً في خمس مجموعات', style: t(13, c: const Color(0xFFC3D5EE)))],
                    ),
                  ),
                  emblem(44),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [Expanded(child: Text('ابحث برقم النموذج أو اسمه', style: t(14.5, c: mut))), const Icon(Icons.search_rounded, color: kBlue)]),
              ),
              const SizedBox(height: 18),
              tile(0, wide: true),
              const SizedBox(height: 12),
              IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Expanded(child: tile(1)), const SizedBox(width: 12), Expanded(child: tile(2))])),
              const SizedBox(height: 12),
              IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Expanded(child: tile(3)), const SizedBox(width: 12), Expanded(child: tile(4))])),
            ],
          ),
        ],
      ),
    );
  }
}

class FillB extends StatelessWidget {
  const FillB({super.key});
  @override
  Widget build(BuildContext context) {
    Widget field(String l, String v, {bool focus = false, String? count}) => Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l, style: t(13, w: bd, c: focus ? kBlue : ink)),
          const SizedBox(height: 4),
          Container(
            height: 47,
            padding: const EdgeInsets.symmetric(horizontal: 13),
            decoration: BoxDecoration(color: focus ? Colors.white : sheet, borderRadius: BorderRadius.circular(12), border: Border.all(color: focus ? kBlue : const Color(0xFFDFE6F1), width: focus ? 1.8 : 1)),
            child: Row(children: [Expanded(child: Text(v, style: t(15.5))), if (count != null) Text(count, style: t(11.5, c: mut))]),
          ),
        ],
      ),
    );
    return Scaffold(
      backgroundColor: sheet,
      body: Column(
        children: [
          Container(
            color: kBlue,
            padding: const EdgeInsets.fromLTRB(16, 54, 18, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.arrow_back_rounded, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [Text('إخطار بالحضور لجلسة نظر الطعن', style: t(16.5, w: xb, c: Colors.white)), Text('نموذج رقم (2) طعن', style: t(12.5, c: const Color(0xFFC3D5EE)))],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    for (var i = 0; i < 5; i++)
                      Expanded(
                        child: Container(height: 5, margin: const EdgeInsets.symmetric(horizontal: 2.5), decoration: BoxDecoration(color: i == 0 ? kGreen : const Color(0x40FFFFFF), borderRadius: BorderRadius.circular(3))),
                      ),
                  ],
                ),
                const SizedBox(height: 7),
                Row(children: [Expanded(child: Text('بيانات الممول', style: t(13, w: bd, c: Colors.white))), Text('القسم 1 من 5', style: t(12.5, c: const Color(0xFFC3D5EE)))]),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      field('رقم التسجيل الضريبي', '123456789', count: '9 / 9'),
                      field('اسم الممول / المكلف', 'شركة النموذج', focus: true, count: '12 / 31'),
                      for (final (n, r) in [('شركة النموذج التوضيحي للتجارة', '123456789'), ('شركة النموذج للمقاولات', '987654321')])
                        Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(color: const Color(0xFFE7F7EC), borderRadius: BorderRadius.circular(10)),
                          child: Row(
                            children: [
                              const Icon(Icons.how_to_reg_rounded, size: 18, color: Color(0xFF008A2B)),
                              const SizedBox(width: 8),
                              Expanded(child: Text(n, style: t(13, w: bd), maxLines: 1, overflow: TextOverflow.ellipsis)),
                              Text(r, style: t(12, c: mut)),
                            ],
                          ),
                        ),
                      const SizedBox(height: 6),
                      field('النشاط', 'تجارة أدوات مكتبية', count: '18 / 38'),
                      field('العنوان', 'شارع التجربة، الإسكندرية', count: '24 / 45'),
                      field('الكيان القانوني', 'شركة تضامن', count: '10 / 35'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(color: sheet, borderRadius: BorderRadius.circular(15)),
                  child: const Icon(Icons.visibility_outlined, color: kBlue),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: kBlue, borderRadius: BorderRadius.circular(15)),
                    child: Text('التالي: بيانات الطعن', style: t(16, w: xb, c: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AboutB extends StatelessWidget {
  const AboutB({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: sheet,
    body: Stack(
      children: [
        Positioned(top: 0, left: 0, right: 0, height: 262, child: Container(color: kBlue, child: const CustomPaint(painter: _Grid()))),
        ListView(
          padding: const EdgeInsets.fromLTRB(18, 54, 18, 0),
          children: [
            Row(children: [const Icon(Icons.arrow_back_rounded, color: Colors.white), const SizedBox(width: 12), Expanded(child: Text('عن الموسوعة', style: t(18, w: xb, c: Colors.white))), emblem(38)]),
            Center(
              child: Container(margin: const EdgeInsets.only(top: 14, bottom: 10), width: 250, height: 250, padding: const EdgeInsets.all(5), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26)), child: ClipRRect(borderRadius: BorderRadius.circular(21), child: Image.asset('assets/images/about_portrait.jpg', filterQuality: FilterQuality.high))),
            ),
            Center(child: Text(owner, style: t(23, w: xb, h: 1.3))),
            Center(child: Text(ownerRole, style: t(13.2, c: mut))),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.fromLTRB(18, 15, 18, 16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Column(
                children: [
                  Text('إهداء', style: t(17, w: xb, c: kBlue)),
                  const SizedBox(height: 4),
                  Text(dedication, textAlign: TextAlign.center, style: t(14.3, h: 1.8)),
                  const SizedBox(height: 8),
                  Text(prayer, textAlign: TextAlign.center, style: t(14.3, h: 1.8, w: bd)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final (ic, l, c) in [(Icons.call_rounded, 'اتصال', kBlue), (Icons.chat_rounded, 'واتساب', kGreen)]) ...[
                  Expanded(
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(15)),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(ic, color: Colors.white, size: 20), const SizedBox(width: 8), Text(l, style: t(15.5, w: xb, c: Colors.white))]),
                    ),
                  ),
                  if (l == 'اتصال') const SizedBox(width: 10),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Center(child: Text('الدعم الفني: $support', style: t(14, w: bd))),
            const SizedBox(height: 4),
            Center(child: Text(personal, style: t(11.3, c: mut))),
          ],
        ),
      ],
    ),
  );
}
