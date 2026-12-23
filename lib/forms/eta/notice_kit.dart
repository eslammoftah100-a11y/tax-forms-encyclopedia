/// أدوات مشتركة لإخطارات ومحاضر المأمورية (الموسوعة): الترويسة وبيانات الجهة ومربع الرقم المرجعي والتوقيعات والجداول.
/// المواضع ببكسل صورة الأصل؛ [c] مركز السطر، و[x] الحافة اليمنى، و[xl] اليسرى.
library;

import '../form_dsl.dart';

const gTaxpayerN = 'بيانات الممول';
const gNoticeN = 'بيانات الإخطار';
const gIssuerN = 'بيانات الجهة';

/// أعلى النص حين يكون مركز حروفه [c] (مقيس على صور الأصل).
double nTop(double c, double size) => c - 0.65 * size;

/// نص يبدأ من [x] على سطر مركزه [c].
FText nt(double x, double c, String t, double size, {bool b = false, bool u = false}) => FText(x, nTop(c, size), t, size: size, bold: b, underline: u);

/// نص يتوسط [cx].
FText nc(double cx, double c, String t, double size, {bool b = true, bool u = false}) => FText(cx, nTop(c, size), t, size: size, bold: b, underline: u, align: FAlign.center);

/// نص حافته اليسرى [x].
FText nr(double x, double c, String t, double size, {bool b = false, bool u = false}) => FText(x, nTop(c, size), t, size: size, bold: b, underline: u, align: FAlign.left);

/// «عنوان: ......» حتى [xl].
FLabeled nl(double x, double c, String label, String key, double xl, double size, {bool b = false, FKind kind = FKind.text, FSrc src = FSrc.none, String? name, String group = '', bool input = true, String hint = ''}) =>
    FLabeled(x, nTop(c, size), label, key, xl, size: size, bold: b, kind: kind, src: src, inputLabel: name, group: group, input: input, hint: hint);

const kDot = 0.272; // عرض النقطة نسبة من حجم الخط

/// خانة داخل جملة: نقط بعرضها حتى تُملأ. [dots] false: فراغ بلا نقط كما في الأصل.
FField ni(double x, double c, double xl, String key, String label, double size, {FKind kind = FKind.text, String group = '', FSrc src = FSrc.none, bool dots = true, bool input = true, bool center = false, String hint = '', bool own = false}) =>
    FField(key, label, x, nTop(c, size), x - xl, size: size, kind: kind, group: group, src: src, input: input, centerValue: center, hint: hint, own: own, empty: dots ? '.' * ((x - xl) / (size * kDot)).floor() : '');

/// تاريخ داخل جملة.
FField nd(double x, double c, double xl, String key, String label, double size, {String empty = '/      /    ٢٠م.', String group = '', bool input = true}) =>
    FField(key, label, x, nTop(c, size), x - xl, size: size, kind: FKind.date, group: group, empty: empty, input: input);

/// خانة على خط نقط موضعه [y]: الكلام يستقر على موضع النقط.
FField onDots(double x, double xl, double y, String key, String label, double size, {FKind kind = FKind.text, String group = '', FSrc src = FSrc.none, bool center = false, bool input = true, bool own = false}) =>
    FField(key, label, x, y - 1.5 - 0.976 * size, x - xl, size: size, kind: kind, group: group, src: src, centerValue: center, input: input, own: own);

/// خانة نص طويل على سطور نقط، أولها عند [y0] وبينها [gap].
List<FE> dotLines(double x, double xl, double y0, double gap, int n, String key, String label, double size, {String group = '', bool own = false}) => [
  FField(key, label, x, y0 - 1.5 - 0.7233 * gap, x - xl, size: size, kind: n > 1 ? FKind.long : FKind.text, lines: n, lineGap: gap, group: group, own: own),
  for (var i = 0; i < n; i++) FDots(x, xl, y0 + gap * i, step: 4, r: 0.75),
];

/// سطور الجهة تحت الترويسة: منطقة ومأمورية وعنوانها وتليفونها.
List<FE> nIssuer(double x, double xEnd, List<double> ys, {double size = 11.2, List<String> labels = kIssuerLong, bool bold = true}) => [
  for (final (i, k) in const [('office_region', 'المنطقة الضريبية'), ('office_name', 'المأمورية المختصة'), ('office_address', 'عنوان المأمورية'), ('office_phone', 'تليفون المأمورية')].indexed)
    nl(x, ys[i], labels[i], k.$1, xEnd, size, b: bold, name: k.$2, group: gIssuerN),
];
const kIssuerLong = ['منطقــــــــــة :', 'مأموريـــــــة :', 'عنوان المأمورية :', 'تليفون المأمورية :'];
const kIssuerShort = ['منطقـــة :', 'مأمورية :', 'عنوان المأمورية :', 'رقم التليفــون :'];

/// مربع «رقم مرجعي / التاريخ».
List<FE> nRefBox(double l, double r, double t, double b, {double size = 13, String dateLabel = 'التاريخ :', String refLabel = 'رقم مرجعي :', double? c1, double? c2, double pad = 9, double dateAt = 46, String empty = '/     /    ٢٠م.', String dateName = 'تاريخ الإخطار'}) => [
  FRect(l, t, r - l, b - t, width: 1.3),
  nl(r - pad, c1 ?? t + (b - t) * 0.27, refLabel, 'refNo', l + 12, size, group: gNoticeN, name: 'الرقم المرجعي'),
  nt(r - pad, c2 ?? t + (b - t) * 0.73, dateLabel, size),
  nd(r - pad - dateAt, c2 ?? t + (b - t) * 0.73, l + 4, 'docDate', dateName, size, empty: empty, group: gNoticeN),
];

/// اختيار بدائرة أو مربع مركزه [cx] وعنوانه يساره.
List<FE> nOpt(double cx, double c, String label, String key, {String? option, double d = 12, double size = 11.6, bool b = false, double gap = 9, bool square = false}) => [
  FMark(cx - d / 2, c - d / 2, d, key: key, option: option ?? label, width: 1, square: square),
  if (label.isNotEmpty) nt(cx - d / 2 - gap, c, label, size, b: b),
];

/// مربع أنواع الضريبة بدوائر.
List<FE> nTaxBox(double l, double r, double t, double b, List<String> opts, {double size = 11.6, double d = 12, double pad = 16.5, double gap = 9, List<double>? ys}) => [
  FRect(l, t, r - l, b - t, width: 1.3),
  for (final (i, o) in opts.indexed) ...nOpt(r - pad, ys?[i] ?? t + (b - t) * (i + 0.65) / (opts.length + 0.3), o, 'taxKind', d: d, size: size, gap: gap),
];

/// توقيع: الصفة ثم سطر نقط يوقَّع عليه.
List<FE> nSign(double cx, double c, String t, double yDots, {double w = 113, double size = 14.4, bool b = true}) => [
  nc(cx, c, t, size, b: b),
  FDots(cx + w / 2, cx - w / 2, yDots, step: 3, r: 0.6),
];

/// دائرة «خاتم شعار الجمهورية».
List<FE> nSeal(double cx, double cy, double d, {double size = 13, String l1 = 'خاتم شعار', String l2 = 'الجمهورية'}) => [
  FRect(cx - d / 2, cy - d / 2, d, d, width: 1.1, radius: d / 2),
  nc(cx, cy - size * 0.72, l1, size, b: false),
  nc(cx, cy + size * 0.72, l2, size, b: false),
];

/// خانات رقم التسجيل في مربع بفاصل «-» أو «/».
FSlots nReg(double l, double r, double t, double b, {String sep = '—', String placeholder = '', double size = 15}) =>
    FSlots(l, t, r - l, b - t, key: 'regNo', src: FSrc.regNo, sep: sep, placeholder: placeholder, size: size, sepSize: placeholder.isEmpty ? 11 : 13.4, group: gTaxpayerN);

const kPeriodNames = ['الفترة الأولى', 'الفترة الثانية', 'الفترة الثالثة', 'الفترة الرابعة'];

/// «المبلغ بالحروف» على نقط السطر، يُحسب من خانة الرقم: سطر واحد دائماً، ويصغر خطه وحده حتى يسع مكانه.
List<FE> nWords(double x, double xl, double c, String key, double size, {bool dots = true}) => [
  FField(key, 'المبلغ بالحروف', x, nTop(c, size), x - xl, size: size, input: false),
  if (dots) FDots(x, xl, c + 0.32 * size, step: 3.6, r: 0.7),
];

/// خانة ضيقة لكلام طويل على نقط السطر: يصغر الكلام حتى سطرين داخل ارتفاع الصف [row].
List<FE> nFit(double x, double xl, double c, String key, String label, double size, {double row = 26, String group = '', FSrc src = FSrc.none, bool dots = true, bool center = false, bool own = false, bool input = true, String hint = ''}) => [
  FField(key, label, x, nTop(c, size), x - xl, size: size, lineGap: row, fit: true, group: group, src: src, centerValue: center, own: own, input: input, hint: hint),
  if (dots) FDots(x, xl, c + 0.32 * size, step: 3.6, r: 0.7),
];
