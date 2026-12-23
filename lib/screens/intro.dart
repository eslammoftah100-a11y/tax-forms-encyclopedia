import 'package:material_ui/material_ui.dart';

import '../catalog.dart';
import '../ui/logo.dart';
import '../ui/look.dart';
import '../ui/widgets.dart';

/// شاشات التعريف: تظهر عند أول فتح وتُقلَّب بالسحب يميناً ويساراً، ويمكن الرجوع إليها من «المزيد».
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key, required this.onDone});
  final VoidCallback onDone;
  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final _pc = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = Look.of(context), ready = catalog.where((c) => c.ready).length;
    final pages = [
      const _First(),
      _Page(
        icon: Icons.menu_book_rounded,
        title: 'المجموعات والبحث',
        text: '$ready نموذجاً جاهزاً من ${catalog.length}، في خمس مجموعات',
        points: const [
          (Icons.format_list_numbered_rounded, 'الحصر والتسجيل، والفحص والربط، والطعن، والسداد والتحصيل، وحسابات الممولين'),
          (Icons.search_rounded, 'ابحث برقم النموذج مثل «2 طعن»، أو بأي كلمة من اسمه'),
          (Icons.print_outlined, 'افتح أي نموذج فارغاً، واطبعه كما هو'),
        ],
      ),
      const _Page(
        icon: Icons.edit_note_rounded,
        title: 'ملء النموذج',
        text: 'أقسام مرقمة، تتنقل بينها بالسحب',
        points: [
          (Icons.mic_none_rounded, 'اكتب، أو اضغط الميكروفون وتكلم'),
          (Icons.straighten_rounded, 'لكل خانة عداد حروف على قدر مساحتها في النموذج'),
          (Icons.account_balance_outlined, 'سجّل جهتك مرة في «جهاتي» فتنزل بياناتها وحدها، وهي اختيارية'),
        ],
      ),
      const _Page(
        icon: Icons.print_outlined,
        title: 'المعاينة والطباعة',
        text: 'ترى الصفحة كما ستُطبع قبل أن ترسلها',
        points: [(Icons.picture_as_pdf_outlined, 'مشاركة PDF على واتساب أو البريد'), (Icons.edit_document, 'ملف Word بنفس الشكل وقابل للتعديل'), (Icons.print_outlined, 'طباعة مباشرة من الموبايل')],
      ),
      const _Page(
        icon: Icons.phonelink_lock_rounded,
        title: 'محفوظاتك على جهازك فقط',
        text: 'لا حساب ولا تسجيل دخول',
        points: [
          (Icons.folder_copy_outlined, 'ارجع لأي نموذج حفظته، وعدّله أو اطبعه مرة أخرى'),
          (Icons.save_alt_rounded, 'نسخة احتياطية في ملف، وسلة مهملات 30 يوماً'),
          (Icons.wifi_off_rounded, 'التطبيق يعمل كاملاً بلا إنترنت، والتحديث وحده يحتاجه'),
        ],
        foot: kPersonal,
      ),
    ];
    final last = _page == pages.length - 1;
    return Scaffold(
      backgroundColor: l.head,
      body: HeadBack(
        child: SafeArea(
          child: Mid(
            Column(
              children: [
                SizedBox(
                  height: 48,
                  child: last
                      ? null
                      : Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton(
                            onPressed: widget.onDone,
                            child: Text(
                              'تخطي',
                              style: tx(14.5, w: w6, c: l.headMut),
                            ),
                          ),
                        ),
                ),
                Expanded(
                  child: PageView(controller: _pc, onPageChanged: (i) => setState(() => _page = i), children: pages),
                ),
                Semantics(
                  label: 'صفحة ${_page + 1} من ${pages.length}',
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < pages.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: i == _page ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(color: i == _page ? kGreen : (l.blue ? const Color(0x55FFFFFF) : kLine), borderRadius: BorderRadius.circular(9)),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
                  child: MainBtn(
                    last ? 'ابدأ' : 'التالي',
                    color: l.blue ? kGreen : kBlue,
                    onTap: () => last ? widget.onDone() : _pc.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// أول صفحة: الترحيب، ثم «إعداد وتصميم» وبياناته ثابتة كاملة دائماً (طلبه 2026-12-24 00:04).
/// ما فوقها يصغر ليتسع على الشاشة الصغيرة أو الخط الكبير، وهي لا تُقص ولا تلتف.
class _First extends StatelessWidget {
  const _First();
  @override
  Widget build(BuildContext context) {
    final l = Look.of(context);
    return LayoutBuilder(
      builder: (context, box) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
        child: Column(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: box.maxWidth - 48,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 128,
                        height: 128,
                        child: CustomPaint(
                          painter: l.blue ? const VolumeLogo() : const VolumeLogo(page: kBlue, ink: Colors.white, tabs: Color(0xFF7FA3D4)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      OneLine('أهلاً بك في', tx(20.5, w: w7, c: l.headTitle, h: 1.45)),
                      OneLine(kAppName, tx(20.5, w: w7, c: l.headTitle, h: 1.45)),
                      const SizedBox(height: 8),
                      Text(
                        'نماذج قانون الإجراءات الضريبية الموحد في مكان واحد، تملؤها من موبايلك وتخرج بشكلها الرسمي.',
                        style: tx(14, c: l.headMut, h: 1.7),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 13, 16, 14),
              decoration: BoxDecoration(
                color: l.blue ? const Color(0x1AFFFFFF) : kWash,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: kGreen, width: 1.4),
              ),
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.2,
                child: OwnerBlock(ink: l.headInk, mut: l.headMut),
              ),
            ),
            const SizedBox(height: 10),
            OneLine('اسحب لتتعرف على التطبيق', tx(12.5, c: l.headMut, h: 1.6)),
          ],
        ),
      ),
    );
  }
}

/// صفحة تعريف: أيقونة في دائرة، عنوان وسطر، ثم نقاط في كروت بأيقونات.
class _Page extends StatelessWidget {
  const _Page({required this.icon, required this.title, required this.text, required this.points, this.foot = ''});
  final IconData icon;
  final String title, text, foot;
  final List<(IconData, String)> points;
  @override
  Widget build(BuildContext context) {
    final l = Look.of(context), card = l.blue ? const Color(0x1AFFFFFF) : kWash;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight - 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: card,
                  shape: BoxShape.circle,
                  border: Border.all(color: kGreen, width: 1.6),
                ),
                child: Icon(icon, size: 44, color: l.blue ? Colors.white : kBlue),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: tx(20.5, w: w7, c: l.headTitle, h: 1.45),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                text,
                style: tx(14, c: l.headMut, h: 1.7),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              for (final (ic, t) in points)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: [
                      Icon(ic, size: 22, color: l.blue ? Colors.white : kBlue),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(t, style: tx(13.6, c: l.headInk, h: 1.65)),
                      ),
                    ],
                  ),
                ),
              if (foot.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    foot,
                    style: tx(12.5, c: l.headMut, h: 1.6),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
