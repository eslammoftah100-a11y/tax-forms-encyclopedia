// الاتجاه الأول: «الفهرس». أبيض، والأزرق حبر، وألسنة الفهرس على الحافة، والخانات بنقط النموذج.
import 'package:material_ui/material_ui.dart';
import 'common.dart';
import 'logos.dart';

const ink = Color(0xFF0C1F3D), mut = Color(0xFF5B6B84), line = Color(0xFFD9E1EC), wash = Color(0xFFF2F6FB);
TextStyle t(double s, {FontWeight w = FontWeight.w400, Color c = ink, double h = 1.45}) => TextStyle(fontFamily: 'Alexandria', fontSize: s, fontWeight: w, color: c, height: h, decoration: TextDecoration.none);

Widget emblem(double d) => Image.asset('assets/images/eta_emblem.png', width: d, height: d, filterQuality: FilterQuality.high);

final screens = <(String, Widget)>[
  ('icon', const Center(child: IconA(size: 320))),
  ('splash', const SplashA()),
  ('home', const HomeA()),
  ('fill', const FillA()),
  ('about', const AboutA()),
];

class IconA extends StatelessWidget {
  const IconA({super.key, required this.size, this.radius = 0.23});
  final double size, radius;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * radius),
    child: Container(width: size, height: size, color: kBlue, padding: EdgeInsets.all(size * 0.1), child: const CustomPaint(painter: VolumeLogo())),
  );
}

class SplashA extends StatelessWidget {
  const SplashA({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: Stack(
      children: [
        Positioned(top: 56, left: 24, child: emblem(54)),
        // ألسنة الفهرس على حافة الشاشة
        for (var i = 0; i < 5; i++)
          Positioned(
            right: 0,
            top: 250 + i * 66,
            child: Container(
              width: i == 2 ? 16 : 9,
              height: 58,
              decoration: BoxDecoration(color: i == 2 ? kGreen : kBlue, borderRadius: const BorderRadius.horizontal(left: Radius.circular(7))),
            ),
          ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(width: 150, height: 150, child: CustomPaint(painter: VolumeLogo(page: kBlue, ink: Colors.white, tabs: Color(0xFF7FA3D4)))),
              const SizedBox(height: 14),
              Text('موسوعة', style: t(40, w: FontWeight.w700, c: kBlue, h: 1.2)),
              Text('النماذج الضريبية', style: t(25, w: FontWeight.w500, h: 1.3)),
              const SizedBox(height: 60),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 52,
          child: Column(children: [Text('إعداد وتصميم', style: t(13, c: mut)), const SizedBox(height: 2), Text(owner, style: t(18, w: FontWeight.w600))]),
        ),
      ],
    ),
  );
}

class _NavA extends StatelessWidget {
  const _NavA(this.on);
  final int on;
  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: line))),
    padding: const EdgeInsets.fromLTRB(8, 8, 8, 22),
    child: Row(
      children: [
        for (final (i, (ic, l)) in const [(Icons.menu_book_rounded, 'الموسوعة'), (Icons.folder_copy_outlined, 'المحفوظات'), (Icons.people_outline_rounded, 'الممولون'), (Icons.tune_rounded, 'المزيد')].indexed)
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(ic, size: 23, color: i == on ? kBlue : mut),
                const SizedBox(height: 3),
                Text(l, style: t(11.5, w: i == on ? FontWeight.w600 : FontWeight.w400, c: i == on ? kBlue : mut)),
              ],
            ),
          ),
      ],
    ),
  );
}

class HomeA extends StatelessWidget {
  const HomeA({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    bottomNavigationBar: const _NavA(0),
    body: ListView(
      padding: const EdgeInsets.only(top: 54),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text('موسوعة النماذج الضريبية', style: t(20, w: FontWeight.w700, c: kBlue)), Text('43 نموذجاً في خمس مجموعات', style: t(13, c: mut))],
                ),
              ),
              emblem(46),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: wash, borderRadius: BorderRadius.circular(12)),
            child: Row(children: [const Icon(Icons.search_rounded, color: kBlue, size: 22), const SizedBox(width: 10), Text('ابحث برقم النموذج أو اسمه', style: t(14, c: mut))]),
          ),
        ),
        const SizedBox(height: 14),
        for (final (i, (g, d, n, r)) in groups.indexed)
          Container(
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: line))),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: i == 2 ? 58 : 46,
                    margin: const EdgeInsets.symmetric(vertical: 7),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: i == 2 ? kGreen : kBlue, borderRadius: const BorderRadius.horizontal(left: Radius.circular(12))),
                    child: Text('${i + 1}', style: t(21, w: FontWeight.w700, c: Colors.white, h: 1)),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 13, 14, 13),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [Text(g, style: t(16.5, w: FontWeight.w600)), const SizedBox(height: 1), Text(d, style: t(12.2, c: mut), maxLines: 1, overflow: TextOverflow.ellipsis)],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [Text('$n', style: t(18, w: FontWeight.w600, c: kBlue, h: 1.1)), Text(n > 10 ? 'نموذجاً' : (n == 2 ? 'نموذجان' : 'نماذج'), style: t(10.5, c: mut))],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
          child: Text('آخر ما عملت عليه', style: t(14.5, w: FontWeight.w600)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              const Icon(Icons.description_outlined, color: kBlue, size: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text('إخطار بالحضور لجلسة نظر الطعن', style: t(13.5, w: FontWeight.w500)), Text('شركة النموذج التوضيحي للتجارة، 2020 / 2023', style: t(11.8, c: mut))],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class FillA extends StatelessWidget {
  const FillA({super.key});
  @override
  Widget build(BuildContext context) {
    Widget field(String l, String v, {bool focus = false, String? count}) => Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [Expanded(child: Text(l, style: t(12.5, c: focus ? kBlue : mut, w: focus ? FontWeight.w600 : FontWeight.w400))), if (count != null) Text(count, style: t(11, c: mut))]),
          const SizedBox(height: 3),
          Row(
            children: [
              Text(v, style: t(16, w: FontWeight.w500)),
              if (focus) Container(width: 2, height: 21, color: kGreen, margin: const EdgeInsets.only(right: 2)),
            ],
          ),
          const SizedBox(height: 5),
          SizedBox(height: 3, child: CustomPaint(painter: _Dots(focus ? kBlue : const Color(0xFFA9B8CD), focus))),
        ],
      ),
    );
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 54, 20, 12),
            child: Row(
              children: [
                const Icon(Icons.arrow_back_rounded, color: ink),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text('إخطار بالحضور لجلسة نظر الطعن', style: t(15.5, w: FontWeight.w700)), Text('نموذج رقم (2) طعن', style: t(12, c: mut))],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ألسنة الأقسام
                SizedBox(
                  width: 58,
                  child: Column(
                    children: [
                      for (final (i, s) in ['الممول', 'الطعن', 'الإخطار', 'الجلسة', 'الجهة'].indexed)
                        Container(
                          height: 76,
                          margin: EdgeInsets.only(bottom: 6, left: i == 0 ? 0 : 8),
                          decoration: BoxDecoration(color: i == 0 ? kBlue : wash, borderRadius: const BorderRadius.horizontal(left: Radius.circular(12))),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('${i + 1}', style: t(17, w: FontWeight.w700, c: i == 0 ? Colors.white : kBlue, h: 1.2)),
                              Text(s, style: t(10.5, c: i == 0 ? Colors.white : mut)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 2, 18, 0),
                    children: [
                      Text('بيانات الممول', style: t(19, w: FontWeight.w700, c: kBlue)),
                      const SizedBox(height: 14),
                      field('رقم التسجيل الضريبي', '123456789', count: '9 / 9'),
                      field('اسم الممول / المكلف', 'شركة النموذج', focus: true, count: '12 / 31'),
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(border: Border.all(color: line), borderRadius: BorderRadius.circular(10)),
                        child: Column(
                          children: [
                            for (final (n, r) in [('شركة النموذج التوضيحي للتجارة', '123456789'), ('شركة النموذج للمقاولات', '987654321')])
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                child: Row(
                                  children: [
                                    const Icon(Icons.person_search_rounded, size: 19, color: kGreen),
                                    const SizedBox(width: 9),
                                    Expanded(child: Text(n, style: t(12.8, w: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                    Text(r, style: t(11.3, c: mut)),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      field('النشاط', 'تجارة أدوات مكتبية', count: '18 / 38'),
                      field('العنوان', 'شارع التجربة، الإسكندرية', count: '24 / 45'),
                      field('الكيان القانوني', 'شركة تضامن', count: '10 / 35'),
                      field('المأمورية', 'كبار ومتوسطي الممولين وجه بحري', count: '30 / 35'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: line))),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 50,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(border: Border.all(color: kBlue, width: 1.4), borderRadius: BorderRadius.circular(12)),
                    child: Text('معاينة', style: t(15, w: FontWeight.w600, c: kBlue)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Container(
                    height: 50,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: kBlue, borderRadius: BorderRadius.circular(12)),
                    child: Text('حفظ النموذج', style: t(15, w: FontWeight.w600, c: Colors.white)),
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

class _Dots extends CustomPainter {
  const _Dots(this.c, this.solid);
  final Color c;
  final bool solid;
  @override
  void paint(Canvas k, Size s) {
    final p = Paint()..color = c;
    if (solid) {
      k.drawRect(Rect.fromLTWH(0, 0.6, s.width, 1.8), p);
      return;
    }
    for (var x = 1.0; x < s.width; x += 4.6) {
      k.drawCircle(Offset(x, 1.5), 0.95, p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

class AboutA extends StatelessWidget {
  const AboutA({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: ListView(
      padding: EdgeInsets.zero,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 54, 20, 14),
          child: Row(children: [const Icon(Icons.arrow_back_rounded, color: ink), const SizedBox(width: 12), Expanded(child: Text('عن الموسوعة', style: t(17, w: FontWeight.w700))), emblem(38)]),
        ),
        SizedBox(
          height: 238,
          child: Stack(
            children: [
              Positioned(right: 0, left: 0, bottom: 0, height: 176, child: Container(color: kBlue)),
              Positioned(
                right: 20,
                top: 0,
                child: ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.asset('assets/images/about_portrait.jpg', width: 214, height: 214, filterQuality: FilterQuality.high)),
              ),
              Positioned(
                left: 18,
                right: 248,
                bottom: 26,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('إعداد وتصميم', style: t(12, c: const Color(0xFFBFD3EE))),
                    FittedBox(child: Text(owner, style: t(21, w: FontWeight.w700, c: Colors.white, h: 1.35))),
                    const SizedBox(height: 4),
                    Text(ownerRole, style: t(12, c: Colors.white, h: 1.6)),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('إهداء', style: t(17, w: FontWeight.w700, c: kBlue)),
              const SizedBox(height: 6),
              Text(dedication, style: t(14.2, h: 1.85)),
              const SizedBox(height: 10),
              Text(prayer, style: t(14.2, h: 1.85, w: FontWeight.w500)),
              const SizedBox(height: 18),
              Text('الدعم الفني والتواصل', style: t(13, c: mut)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _Btn(Icons.call_rounded, 'اتصال', kBlue)),
                  const SizedBox(width: 10),
                  Expanded(child: _Btn(Icons.chat_rounded, 'واتساب', kGreen)),
                ],
              ),
              const SizedBox(height: 8),
              Center(child: Text(support, style: t(14.5, w: FontWeight.w600))),
              const SizedBox(height: 12),
              Center(child: Text(personal, style: t(11, c: mut))),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Btn extends StatelessWidget {
  const _Btn(this.i, this.l, this.c);
  final IconData i;
  final String l;
  final Color c;
  @override
  Widget build(BuildContext context) => Container(
    height: 48,
    decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(12)),
    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(i, color: Colors.white, size: 20), const SizedBox(width: 8), Text(l, style: t(14.5, w: FontWeight.w600, c: Colors.white))]),
  );
}
