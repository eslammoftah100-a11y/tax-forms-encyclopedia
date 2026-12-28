/// هوية التطبيق: شكلان بنفس اللوجو والترتيب، أبيض وأزرق. الألوان من شعار مصلحة الضرائب.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

// كل ألوان التطبيق من الشكل المختار [Look.cur]. لإضافة لون: شكلان جديدان (نهاري وليلي) في آخر [Look] واسم في [LookColor].
Color get kBlue => Look.cur.main; // اللون الأساسي: عناوين وأيقونات وأزرار
Color get kGreen => Look.cur.spark; // المختار والمكتمل: حدود وعلامات بلا كلام فوقها
Color get kGreenFill => Look.cur.sparkFill; // خلفية المختار حين يُكتب فوقها
Color get kGreenInk => Look.cur.sparkInk; // كلام بلون المختار
Color get kSoft => Look.cur.soft; // خلفية المختار الخفيفة
Color get kHit => Look.cur.hit; // خلفية المطابق للبحث
Color get kInk => Look.cur.ink;
Color get kMut => Look.cur.mut;
Color get kLine => Look.cur.line;
Color get kWash => Look.cur.wash;
Color get kDots => Look.cur.dots;
Color get kRed => Look.cur.red;
Color get kCard => Look.cur.card; // سطح القوائم والنوافذ. ورقة النموذج نفسها بيضاء دائماً

/// لون الكلام فوق خلفية ملونة: الأوضح من الأبيض والداكن.
Color onFill(Color c) => c.computeLuminance() > 0.179 ? const Color(0xFF0A1322) : Colors.white;

const kUiFont = 'Alexandria';
const w5 = FontWeight.w500, w6 = FontWeight.w600, w7 = FontWeight.w700;

TextStyle tx(double s, {FontWeight w = FontWeight.w400, Color? c, double h = 1.45}) => TextStyle(fontFamily: kUiFont, fontSize: s, fontWeight: w, color: c ?? kInk, height: h);

/// أقصى عرض للمحتوى على الشاشات الواسعة (التابلت والكمبيوتر).
const kMaxWidth = 720.0;

/// ألوان التطبيق الأربعة (قراراه 2026-12-24 00:44 و00:45). لكل لون شكل نهاري وآخر ليلي يحتفظ بطابعه.
enum LookColor {
  white(null, 'أبيض', Look.white, Look.whiteNight),
  blue('blue', 'أزرق', Look.deep, Look.deepNight),
  green('green', 'أخضر', Look.green, Look.greenNight),
  sand('sand', 'رملي', Look.sand, Look.sandNight);

  const LookColor(this.id, this.label, this.day, this.night);
  final String? id; // المحفوظ في الإعدادات؛ «أبيض» بلا قيمة، و«blue» كما حفظته 1.1
  final String label;
  final Look day, night;
  static LookColor of(Object? id) => values.firstWhere((x) => x.id == id, orElse: () => white);
  Look at(bool dark) => dark ? night : day;
}

enum LookMode {
  day(null, 'نهاري', Icons.light_mode_outlined),
  night('night', 'ليلي', Icons.dark_mode_outlined),
  auto('auto', 'حسب الموبايل', Icons.smartphone_rounded);

  const LookMode(this.id, this.label, this.icon);
  final String? id;
  final String label;
  final IconData icon;
  static LookMode of(Object? id) => values.firstWhere((x) => x.id == id, orElse: () => day);
  bool dark(Brightness phone) => this == night || (this == auto && phone == Brightness.dark);
}

/// كل ألوان شكل واحد. التباين 4.5 على الأقل لكل كلام، وعليه اختبار (test/look_test.dart).
class Look extends ThemeExtension<Look> {
  const Look({
    required this.night,
    required this.solid,
    required this.page,
    required this.card,
    required this.head,
    required this.headInk,
    required this.headMut,
    required this.headTitle,
    required this.search,
    required this.main,
    required this.spark,
    required this.sparkFill,
    required this.sparkInk,
    required this.soft,
    required this.hit,
    required this.ink,
    required this.mut,
    required this.line,
    required this.wash,
    required this.dots,
    required this.red,
    required this.rail,
    required this.mat,
    required this.hero,
    required this.heroMut,
  });
  final bool night;
  final bool solid; // الرأس ملون بلون الشكل وفوقه خطوط نموذج خافتة، وكلامه أبيض
  final Color page, card; // خلفية الشاشة، وسطح القوائم
  final Color head, headInk, headMut, headTitle, search; // الرأس وخانة البحث فيه
  final Color main, spark, sparkFill, sparkInk, soft, hit;
  final Color ink, mut, line, wash, dots, red;
  final Color rail; // ألسنة أقسام الملء غير المختارة
  final Color mat; // حول ورقة النموذج في المعاينة
  final Color hero, heroMut; // خلفية الصورة الشخصية وكلامها الثانوي

  /// أبيض نهاري
  static const white = Look(
    night: false,
    solid: false,
    page: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    head: Color(0xFFFFFFFF),
    headInk: Color(0xFF0C1F3D),
    headMut: Color(0xFF55657E),
    headTitle: Color(0xFF00408F),
    search: Color(0xFFF2F6FB),
    main: Color(0xFF00408F),
    spark: Color(0xFF00B437),
    sparkFill: Color(0xFF00862B),
    sparkInk: Color(0xFF007A26),
    soft: Color(0xFFE6F8EB),
    hit: Color(0xFFCDF2D8),
    ink: Color(0xFF0C1F3D),
    mut: Color(0xFF55657E),
    line: Color(0xFFD9E1EC),
    wash: Color(0xFFF2F6FB),
    dots: Color(0xFFA9B8CD),
    red: Color(0xFFB3261E),
    rail: Color(0xFFF2F6FB),
    mat: Color(0xFFDDE4EE),
    hero: Color(0xFF00408F),
    heroMut: Color(0xFFC3D5EE),
  );

  /// أزرق نهاري
  static const deep = Look(
    night: false,
    solid: true,
    page: Color(0xFFF4F7FC),
    card: Color(0xFFFFFFFF),
    head: Color(0xFF00408F),
    headInk: Color(0xFFFFFFFF),
    headMut: Color(0xFFC3D5EE),
    headTitle: Color(0xFFFFFFFF),
    search: Color(0xFFFFFFFF),
    main: Color(0xFF00408F),
    spark: Color(0xFF00B437),
    sparkFill: Color(0xFF00862B),
    sparkInk: Color(0xFF007A26),
    soft: Color(0xFFE6F8EB),
    hit: Color(0xFFCDF2D8),
    ink: Color(0xFF0C1F3D),
    mut: Color(0xFF55657E),
    line: Color(0xFFD9E1EC),
    wash: Color(0xFFF2F6FB),
    dots: Color(0xFFA9B8CD),
    red: Color(0xFFB3261E),
    rail: Color(0xFFE3EBF7),
    mat: Color(0xFFDDE4EE),
    hero: Color(0xFF00408F),
    heroMut: Color(0xFFC3D5EE),
  );

  /// أخضر نهاري: المختار بالأزرق حتى يبان
  static const green = Look(
    night: false,
    solid: true,
    page: Color(0xFFF3F9F5),
    card: Color(0xFFFFFFFF),
    head: Color(0xFF00592B),
    headInk: Color(0xFFFFFFFF),
    headMut: Color(0xFFC6E6D1),
    headTitle: Color(0xFFFFFFFF),
    search: Color(0xFFFFFFFF),
    main: Color(0xFF00592B),
    spark: Color(0xFF1D63C4),
    sparkFill: Color(0xFF1D63C4),
    sparkInk: Color(0xFF00408F),
    soft: Color(0xFFE4EDFA),
    hit: Color(0xFFCFE0FA),
    ink: Color(0xFF0B2417),
    mut: Color(0xFF4C6255),
    line: Color(0xFFD5E5DA),
    wash: Color(0xFFF0F7F2),
    dots: Color(0xFFA3BCAC),
    red: Color(0xFFB3261E),
    rail: Color(0xFFE2EFE6),
    mat: Color(0xFFDCE8E0),
    hero: Color(0xFF00592B),
    heroMut: Color(0xFFC6E6D1),
  );

  /// رملي نهاري
  static const sand = Look(
    night: false,
    solid: false,
    page: Color(0xFFFBF5E8),
    card: Color(0xFFFFFCF5),
    head: Color(0xFFF1E6CF),
    headInk: Color(0xFF1C2333),
    headMut: Color(0xFF655943),
    headTitle: Color(0xFF16325C),
    search: Color(0xFFFFFCF5),
    main: Color(0xFF16325C),
    spark: Color(0xFF267C3E),
    sparkFill: Color(0xFF267C3E),
    sparkInk: Color(0xFF1E6632),
    soft: Color(0xFFE4EFD8),
    hit: Color(0xFFD3E8C2),
    ink: Color(0xFF1C2333),
    mut: Color(0xFF655943),
    line: Color(0xFFE3D7BF),
    wash: Color(0xFFF6EEDD),
    dots: Color(0xFFB8A98B),
    red: Color(0xFFB3261E),
    rail: Color(0xFFF6EEDD),
    mat: Color(0xFFE6DBC3),
    hero: Color(0xFF16325C),
    heroMut: Color(0xFFC3D5EE),
  );

  /// أبيض ليلي: من صورته الليلية
  static const whiteNight = Look(
    night: true,
    solid: false,
    page: Color(0xFF0B1426),
    card: Color(0xFF0F1A2E),
    head: Color(0xFF0B1426),
    headInk: Color(0xFFEAF0FA),
    headMut: Color(0xFFA5B3C9),
    headTitle: Color(0xFF7FAEF5),
    search: Color(0xFF17233A),
    main: Color(0xFF7FAEF5),
    spark: Color(0xFF3CCB66),
    sparkFill: Color(0xFF3CCB66),
    sparkInk: Color(0xFF62DD86),
    soft: Color(0xFF14352A),
    hit: Color(0xFF1E5236),
    ink: Color(0xFFEAF0FA),
    mut: Color(0xFFA5B3C9),
    line: Color(0xFF26344D),
    wash: Color(0xFF17233A),
    dots: Color(0xFF5E6F8A),
    red: Color(0xFFFF9A8F),
    rail: Color(0xFF17233A),
    mat: Color(0xFF17233A),
    hero: Color(0xFF12305F),
    heroMut: Color(0xFFC3D5EE),
  );

  /// أزرق ليلي
  static const deepNight = Look(
    night: true,
    solid: true,
    page: Color(0xFF071733),
    card: Color(0xFF0C2145),
    head: Color(0xFF0B357A),
    headInk: Color(0xFFFFFFFF),
    headMut: Color(0xFFC3D5EE),
    headTitle: Color(0xFFFFFFFF),
    search: Color(0xFF0C2145),
    main: Color(0xFF9CC2FF),
    spark: Color(0xFF3CCB66),
    sparkFill: Color(0xFF3CCB66),
    sparkInk: Color(0xFF62DD86),
    soft: Color(0xFF0F3D3A),
    hit: Color(0xFF1E5236),
    ink: Color(0xFFEAF0FA),
    mut: Color(0xFFAFC2E0),
    line: Color(0xFF1E3E72),
    wash: Color(0xFF13305F),
    dots: Color(0xFF5F7CAB),
    red: Color(0xFFFF9A8F),
    rail: Color(0xFF13305F),
    mat: Color(0xFF13305F),
    hero: Color(0xFF0B357A),
    heroMut: Color(0xFFC3D5EE),
  );

  /// أخضر ليلي
  static const greenNight = Look(
    night: true,
    solid: true,
    page: Color(0xFF07170F),
    card: Color(0xFF0D2318),
    head: Color(0xFF0B4527),
    headInk: Color(0xFFFFFFFF),
    headMut: Color(0xFFC6E6D1),
    headTitle: Color(0xFFFFFFFF),
    search: Color(0xFF0D2318),
    main: Color(0xFF7FDBA2),
    spark: Color(0xFF6FA8FF),
    sparkFill: Color(0xFF6FA8FF),
    sparkInk: Color(0xFF8CBAFF),
    soft: Color(0xFF152F55),
    hit: Color(0xFF1F3F70),
    ink: Color(0xFFE9F5EE),
    mut: Color(0xFFA8C3B4),
    line: Color(0xFF1F4431),
    wash: Color(0xFF143224),
    dots: Color(0xFF5A7D6B),
    red: Color(0xFFFF9A8F),
    rail: Color(0xFF143224),
    mat: Color(0xFF143224),
    hero: Color(0xFF0B4527),
    heroMut: Color(0xFFC6E6D1),
  );

  /// رملي ليلي
  static const sandNight = Look(
    night: true,
    solid: false,
    page: Color(0xFF17120A),
    card: Color(0xFF1F180E),
    head: Color(0xFF2A2113),
    headInk: Color(0xFFF5EBD8),
    headMut: Color(0xFFC9B896),
    headTitle: Color(0xFFE8C583),
    search: Color(0xFF1F180E),
    main: Color(0xFFE8C583),
    spark: Color(0xFF6CC987),
    sparkFill: Color(0xFF6CC987),
    sparkInk: Color(0xFF86D89D),
    soft: Color(0xFF22361F),
    hit: Color(0xFF35502C),
    ink: Color(0xFFF5EBD8),
    mut: Color(0xFFC9B896),
    line: Color(0xFF403420),
    wash: Color(0xFF2B2214),
    dots: Color(0xFF7D6E52),
    red: Color(0xFFFF9A8F),
    rail: Color(0xFF2B2214),
    mat: Color(0xFF2B2214),
    hero: Color(0xFF3A2D17),
    heroMut: Color(0xFFE8D9B8),
  );

  /// الشكل الظاهر الآن. يضبطه التطبيق وحده قبل إعادة بناء الشاشات (main.dart).
  static Look cur = white;

  static Look of(BuildContext c) => Theme.of(c).extension<Look>() ?? cur;

  Color get headTile => solid ? const Color(0x1AFFFFFF) : wash; // كرت فوق خلفية الرأس
  Color get headIcon => solid ? Colors.white : main;
  Color get headBtn => solid ? sparkFill : main;
  Color get headTab => solid ? Color.lerp(head, Colors.white, 0.5)! : main;

  @override
  Look copyWith() => this;
  @override
  Look lerp(Look? other, double t) => t < 0.5 ? this : (other ?? this);
}

/// شعار المصلحة صغيراً بألوانه في كل الأشكال، على خلفية بيضاء مستديرة.
class Emblem extends StatelessWidget {
  const Emblem(this.d, {super.key});
  final double d;
  @override
  Widget build(BuildContext context) => Container(
    width: d,
    height: d,
    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
    child: Image.asset('assets/images/eta_emblem.png', filterQuality: FilterQuality.medium, semanticLabel: 'شعار مصلحة الضرائب المصرية'),
  );
}

/// خلفية الرأس: بلون الشكل، وفي الأشكال ذات الرأس الملون خطوط نموذج خافتة.
class HeadBack extends StatelessWidget {
  const HeadBack({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final l = Look.of(context);
    return ColoredBox(
      color: l.head,
      child: l.solid ? CustomPaint(painter: const FormGrid(), child: child) : child,
    );
  }
}

class FormGrid extends CustomPainter {
  const FormGrid();
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = const Color(0x14FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    const h = 46.0;
    for (var i = 0; i * h < s.height; i++) {
      final y = i * h, cut = [0.62, 0.35, 0.78, 0.5, 0.25][i % 5] * s.width, b = (y + h).clamp(0.0, s.height);
      c.drawLine(Offset(0, y), Offset(s.width, y), p);
      c.drawLine(Offset(cut, y), Offset(cut, b), p);
      if (i.isEven) c.drawLine(Offset(cut * 0.5, y), Offset(cut * 0.5, b), p);
    }
  }

  @override
  bool shouldRepaint(FormGrid o) => false;
}

ThemeData appTheme(Look l) => ThemeData(
  useMaterial3: true,
  fontFamily: kUiFont,
  colorScheme: ColorScheme.fromSeed(seedColor: l.main, brightness: l.night ? Brightness.dark : Brightness.light).copyWith(
    primary: l.main,
    onPrimary: onFill(l.main),
    secondary: l.spark,
    surface: l.card,
    onSurface: l.ink,
    onSurfaceVariant: l.mut,
    surfaceContainerHigh: l.card,
    surfaceTint: Colors.transparent,
    outlineVariant: l.line,
    error: l.red,
  ),
  scaffoldBackgroundColor: l.page,
  extensions: [l],
  textSelectionTheme: TextSelectionThemeData(cursorColor: l.spark, selectionColor: l.main.withValues(alpha: 0.2), selectionHandleColor: l.main),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: l.night ? const Color(0xFFE8EDF5) : const Color(0xFF0C1F3D),
    contentTextStyle: tx(13.5, c: l.night ? const Color(0xFF0C1F3D) : Colors.white),
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  ),
);

/// أسماء ونصوص ثابتة.
const kAppName = 'موسوعة النماذج الضريبية';
const kOwner = 'إسلام مفتاح';
const kOwnerJob = 'مأمور ضرائب', kOwnerCenter = 'مركز كبار ومتوسطي الممولين وجه بحري';
const kSupport = '01200533683';
const kPersonal = 'عمل شخصي، وليس تطبيقاً رسمياً لمصلحة الضرائب المصرية.';
const kDedication = 'هذا العمل إهداء إلى زملائي الأعزاء بمصلحة الضرائب المصرية، والسادة الزملاء المحاسبين القانونيين، وكل السادة المتعاملين مع مصلحة الضرائب.';
/// صيغته المعتمدة 2026-12-25 (الصيغة 1).
const kSuggest = 'يسعدني تلقي مقترحاتكم بإضافة نماذج جديدة، وملاحظاتكم بشأن أي تعديل ترونه.';
const kPrayer = 'وهو عمل خالص لوجه الله تعالى واجتهاد شخصي، أسأل الله أن يوفقنا فيه، وأن ينفع به، وأن يجعله في ميزان حسناتنا.';
const kRightsAr = 'كافة الحقوق محفوظة', kRightsEn = '© 2027 Eslam Moftah';

/// رقم الإصدار من ملف البناء نفسه («1.0.0+1» ← «1.0»)، يُقرأ مرة عند الفتح.
String appVersion = '';
Future<void> loadVersion() async {
  final m = RegExp(r'^version:\s*(\d+\.\d+)(?:\.(\d+))?', multiLine: true).firstMatch(await rootBundle.loadString('pubspec.yaml'));
  if (m != null) appVersion = '${m[2] == null || m[2] == '0' ? m[1]! : '${m[1]}.${m[2]}'}${const bool.fromEnvironment('TRIAL') ? ' تجريبي' : ''}';
}

/// نص في سطر واحد دائماً: يصغر ليتسع، ولا يلتف ولا يُقطع.
class OneLine extends StatelessWidget {
  const OneLine(this.text, this.style, {super.key, this.start = false});
  final bool start; // من أول السطر بدل المنتصف
  final String text;
  final TextStyle style;
  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: start ? AlignmentDirectional.centerStart : Alignment.center,
    child: Text(text, style: style, maxLines: 1, softWrap: false),
  );
}

/// اسم الموسوعة وفوق آخره علامة TM صغيرة.
class NameTm extends StatelessWidget {
  const NameTm(this.text, this.style, {super.key});
  final String text;
  final TextStyle style;
  @override
  Widget build(BuildContext context) {
    final s = style.fontSize!;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: style, maxLines: 1, softWrap: false),
          Padding(
            padding: EdgeInsetsDirectional.only(start: s * 0.1),
            child: Text(
              'TM',
              textDirection: TextDirection.ltr,
              style: tx((s * 0.32).clamp(7.0, 12.0), w: w6, c: style.color!, h: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}

/// «إعداد وتصميم» ثم بياناته في ثلاثة سطور لا يلتف أي منها، بنفس خطوط «عن الموسوعة».
class OwnerBlock extends StatelessWidget {
  const OwnerBlock({super.key, required this.ink, required this.mut});
  final Color ink, mut;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('إعداد وتصميم', style: tx(13.5, c: mut)),
      const SizedBox(height: 5),
      OneLine(kOwner, tx(17, w: w6, c: ink, h: 1.4)),
      const SizedBox(height: 4),
      OneLine(kOwnerJob, tx(17, w: w6, c: ink, h: 1.4)),
      const SizedBox(height: 4),
      OneLine(kOwnerCenter, tx(14.5, c: mut, h: 1.4)),
    ],
  );
}

/// الإصدار والحقوق. الجزء الإنجليزي معزول الاتجاه حتى لا يختلط بالعربي.
class RightsLine extends StatelessWidget {
  const RightsLine({super.key, required this.color, this.size = 11});
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      OneLine('الإصدار $appVersion', tx(size, c: color)),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.rtl,
          children: [
            Text(
              kRightsAr,
              style: tx(size, c: color),
              textDirection: TextDirection.rtl,
            ),
            SizedBox(width: size * 0.4),
            Text(
              kRightsEn,
              style: tx(size, c: color),
              textDirection: TextDirection.ltr,
            ),
          ],
        ),
      ),
    ],
  );
}
