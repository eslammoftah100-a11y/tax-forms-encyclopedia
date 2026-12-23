/// هوية التطبيق: شكلان بنفس اللوجو والترتيب، أبيض وأزرق. الألوان من شعار مصلحة الضرائب.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const kBlue = Color(0xFF00408F), kGreen = Color(0xFF00B437);
const kGreenInk = Color(0xFF007A26); // أخضر للكلام على الأبيض
const kInk = Color(0xFF0C1F3D), kMut = Color(0xFF55657E), kLine = Color(0xFFD9E1EC), kWash = Color(0xFFF2F6FB);
const kDots = Color(0xFFA9B8CD), kRed = Color(0xFFB3261E);
const kPale = Color(0xFFC3D5EE); // كلام ثانوي على الأزرق

const kUiFont = 'Alexandria';
const w5 = FontWeight.w500, w6 = FontWeight.w600, w7 = FontWeight.w700;

TextStyle tx(double s, {FontWeight w = FontWeight.w400, Color c = kInk, double h = 1.45}) => TextStyle(fontFamily: kUiFont, fontSize: s, fontWeight: w, color: c, height: h);

/// أقصى عرض للمحتوى على الشاشات الواسعة (التابلت والكمبيوتر).
const kMaxWidth = 720.0;

/// ما يختلف بين الشكلين. المحتوى يُكتب بحبر داكن على أبيض في الشكلين.
class Look extends ThemeExtension<Look> {
  const Look({required this.blue, required this.page, required this.head, required this.headInk, required this.headMut, required this.headTitle, required this.search});
  final bool blue;
  final Color page; // خلفية الشاشة
  final Color head, headInk, headMut, headTitle; // الرأس
  final Color search; // خانة البحث

  static const white = Look(blue: false, page: Colors.white, head: Colors.white, headInk: kInk, headMut: kMut, headTitle: kBlue, search: kWash);
  static const deep = Look(blue: true, page: Color(0xFFF4F7FC), head: kBlue, headInk: Colors.white, headMut: kPale, headTitle: Colors.white, search: Colors.white);

  static Look of(BuildContext c) => Theme.of(c).extension<Look>() ?? white;

  @override
  Look copyWith() => this;
  @override
  Look lerp(Look? other, double t) => t < 0.5 ? this : (other ?? this);
}

/// شعار المصلحة صغيراً. على الأزرق له خلفية بيضاء مستديرة.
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

/// خلفية الرأس: بيضاء، أو زرقاء بخطوط نموذج خافتة.
class HeadBack extends StatelessWidget {
  const HeadBack({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final l = Look.of(context);
    return ColoredBox(
      color: l.head,
      child: l.blue ? CustomPaint(painter: const FormGrid(), child: child) : child,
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

ThemeData appTheme(Look look) => ThemeData(
  useMaterial3: true,
  fontFamily: kUiFont,
  colorScheme: ColorScheme.fromSeed(seedColor: kBlue, primary: kBlue, secondary: kGreen, surface: Colors.white, error: kRed),
  scaffoldBackgroundColor: look.page,
  extensions: [look],
  textSelectionTheme: const TextSelectionThemeData(cursorColor: kGreen, selectionColor: Color(0x3300408F), selectionHandleColor: kBlue),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: kInk,
    contentTextStyle: tx(13.5, c: Colors.white),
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
const kPrayer = 'وهو عمل خالص لوجه الله تعالى واجتهاد شخصي، أسأل الله أن يوفقنا فيه، وأن ينفع به، وأن يجعله في ميزان حسناتنا.';
const kRightsAr = 'كافة الحقوق محفوظة', kRightsEn = '© 2027 Eslam Moftah';

/// رقم الإصدار من ملف البناء نفسه («1.0.0+1» ← «1.0»)، يُقرأ مرة عند الفتح.
String appVersion = '';
Future<void> loadVersion() async {
  final m = RegExp(r'^version:\s*(\d+\.\d+)(?:\.(\d+))?', multiLine: true).firstMatch(await rootBundle.loadString('pubspec.yaml'));
  if (m != null) appVersion = m[2] == null || m[2] == '0' ? m[1]! : '${m[1]}.${m[2]}';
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
