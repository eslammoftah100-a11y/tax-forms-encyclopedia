/// نماذج ضريبة الدمغة الثمانية عشر (قانون 111 لسنة 1980): 1 إلى 16، و15 مكرر، و15 مكرر أ.
/// الأصل: مسح أرسله أستاذ إسلام 2026-12-24. النص منقول حرفياً كما طُبع، مع تصحيح الأخطاء الإملائية فقط،
/// وشعار المصلحة تحت رقم النموذج كباقي الموسوعة، وبلا ألوان الأصل: أبيض والكلام أسود، والشعار وحده ملون (قراره 2026-12-24 19:40).
/// يُولَّد من قالب بمقاسات الأصل، والمواضع ببكسل المسح (1378 × 2000 لنماذج 6 إلى 14 و16).
library;

import '../arabic_words.dart';
import '../form_dsl.dart';
import 'notice_kit.dart';

const _cat = 'ضريبة الدمغة';
const _crop = [0.0, 25.0, 1378.0, 1974.0];
const _gPay = 'السداد', _gOut = 'بيانات الصادر', _gSign = 'التوقيعات', _gPeriod = 'الفترة', _gVisit = 'موعد الفحص', _gClaim = 'أساس المطالبة', _gDebt = 'بيان المستحق';


const _fileNo = FInput(key: 'fileNo', label: 'رقم الملف', group: gTaxpayerN, limit: 20, hint: 'الأجزاء بينها /، مثل 5/123/456/78/9');
const _regNo = FInput(key: 'regNo', label: 'رقم التسجيل الضريبي', kind: FKind.regNo, src: FSrc.regNo, group: gTaxpayerN);
const _payDate = FInput(key: 'payDate', label: 'تاريخ السداد', kind: FKind.date, group: _gPay);
const _docDate = FInput(key: 'docDate', label: 'تحريراً في', kind: FKind.date, group: _gSign);

/// نص يبدأ من [x]، ونص يتوسط [cx]؛ مركز السطر [c].
FText _t(double x, double c, String t, double size, {bool b = false, bool u = false, String showIf = ''}) => FText(x, nTop(c, size), t, size: size, bold: b, underline: u, showIf: showIf);
FText _m(double cx, double c, String t, double size, {bool b = false, bool u = false}) => FText(cx, nTop(c, size), t, size: size, bold: b, underline: u, align: FAlign.center);

/// كل حرف في خانته؛ والأطول من الخانات يُقسم عليها بالتساوي، فيُقرأ الرقم كاملاً بترتيبه من اليسار.
List<String> _spread(String t, int n) {
  if (t.length <= n) return [...List.filled(n - t.length, ''), ...t.split('')];
  final q = t.length ~/ n, r = t.length % n, out = <String>[];
  for (var i = 0, at = 0; i < n; i++) {
    final k = q + (i < r ? 1 : 0);
    out.add(t.substring(at, at + k));
    at += k;
  }
  return out;
}

/// ما يُطبع مقسوماً على مربعاته: رقما الملف والتسجيل (5 خانات)، والتواريخ (يوم، شهر، سنة)، وعلامة «✓» المطبوعة.
Map<String, String> _cells(FValues v, {List<String> dates = const ['payDate', 'docDate']}) {
  final f = fv(v, 'fileNo').split(RegExp(r'[/\\\-\s]+')).where((x) => x.isNotEmpty).toList(), r = fv(v, 'regNo').replaceAll(RegExp(r'\s'), '');
  final fc = f.length == 1 ? _spread(f.first, 5) : (f.length <= 5 ? [...f, ...List.filled(5 - f.length, '')] : [...f.take(4), f.skip(4).join('/')]), rc = _spread(r, 5);
  final out = {'tick': '1', for (var i = 0; i < 5; i++) ...{'fileNo_$i': fc[i], 'regNo_$i': rc[i]}};
  for (final k in dates) {
    final d = fv(v, k).split('/');
    for (final (i, p) in const ['d', 'm', 'y'].indexed) {
      out['$k$p'] = d.length == 3 ? d[i].trim() : '';
    }
  }
  return out;
}

/// خانة مكتوبة في مساحة حدودها [l] و[r] ومركزها [c].
FField _in(double l, double r, double c, String key, String label, {double size = 25, FKind kind = FKind.text, FSrc src = FSrc.none, String group = '', bool center = false, bool input = true, int? limit, String hint = '', double row = 0, List<String> options = const [], String empty = '', double? es}) =>
    FField(key, label, r - 7, nTop(c, size), r - l - 14, size: size, kind: kind, src: src, group: group, centerValue: center, input: input, own: true, limit: limit, hint: hint, fit: row > 0, lineGap: row, options: options, empty: empty, emptySize: es);

/// مربع أبيض مفتوح من أعلى وفيه خانته.
List<FE> _box(double l, double r, double t, double b, String key, String label, {double size = 25, FKind kind = FKind.text, FSrc src = FSrc.none, String group = '', bool center = false, int? limit, String hint = '', double width = 1.8, bool open = true, bool fit = true, List<String> options = const [], String empty = '', double? es}) => [
  FRect(l, t, r - l, b - t, width: width, openTop: open),
  if (key.isNotEmpty) _in(l, r, (t + b) / 2 + 1, key, label, size: size, kind: kind, src: src, group: group, center: center, limit: limit, hint: hint, row: fit && kind == FKind.text ? (b - t) * (b - t < 30 ? 1 : .82) : 0, options: options, empty: empty, es: es),
];

/// خانة مبلغ في جدول.
List<FE> _amt(double l, double r, double t, double b, String key, String label, String group, {double size = 23, FKind kind = FKind.amount, bool open = true, double width = 1.5, int limit = 12}) =>
    _box(l, r, t, b, key, label, size: size, kind: kind, group: group, center: true, limit: kind == FKind.text ? null : limit, width: width, open: open);

/// مربع بفواصل قصيرة، وأجزاؤه من مفاتيح محسوبة: [xs] الحدود من اليسار إلى اليمين.
List<FE> _comb(List<double> xs, double t, double b, List<String> keys, {double size = 24, double width = 1.8}) => [
  FRect(xs.first, t, xs.last - xs.first, b - t, width: width, comb: [for (final x in xs.sublist(1, xs.length - 1)) (x - xs.first, false)]),
  for (final (i, k) in keys.indexed) FField(k, '', xs[i + 1] - 3, nTop((t + b) / 2 + 3, size), xs[i + 1] - xs[i] - 6, size: size, input: false, own: true, centerValue: true),
];

/// «يوم شهر سنة» فوق مربع التاريخ. [xs] حدوده من اليسار: السنة ثم الشهر ثم اليوم.
List<FE> _date(List<double> xs, double t, double b, double c, String key, {List<double>? at}) => [
  for (final (i, s) in const ['سنة', 'شهر', 'يوم'].indexed) _m(at?[i] ?? (xs[i] + xs[i + 1]) / 2, c, s, 23),
  ..._comb(xs, t, b, ['${key}y', '${key}m', '${key}d']),
];

/// إطار الصفحة.
List<FE> _page({double l = 73.5, double r = 1303.5, double t = 95, double b = 1901, double width = 2.4}) => [
  FTint(l, t, r - l, b - t, width: width),
];

/// الشريط العلوي: الوزارة والمصلحة والمأمورية يميناً، ورقم النموذج والشعار يساراً. [dy] إزاحة السطور.
List<FE> _head(FText no, {double b = 360, double cx = 235, double ow = 318}) => [
  FRect(73.5, 95, 1230, b - 95, width: 2.4),
  _m(1126, 136, 'وزارة الماليـــــــة', 27.7, b: true),
  const FLineE(1168, 160, 1084, 160, width: 1.5),
  _m(1126, 181, 'مصلحة الضرائب المصرية', 29.7, b: true),
  no,
  FEmblem(cx - 82, 166, 165),
  _t(1283, 215, 'مأمورية ضرائب :', 26.6),
  const FDots(1118, 965, 222, step: 9, r: 1.3),
  FField('office', 'المأمورية', 1118, nTop(214, 20), ow, size: 20, src: FSrc.office, group: gTaxpayerN, own: true, fit: true, lineGap: 40),
];

/// بيانات الممول: مربع الاسم أعلاه [y]، ثم رقما الملف والتسجيل، ثم عنوان المركز الرئيسي.
List<FE> _payer(double dx, double y, {String label = 'اســـــــــــم الممــــــــــول :', String name = 'اسم الممول', double size = 26, double end = 1087}) => [
  _t(1295 + dx, y + 26, label, size),
  ..._box(107 + dx, end + dx, y, y + 45, 'taxpayer', name, src: FSrc.taxpayer, group: gTaxpayerN, width: 2.6),
  _t(1295 + dx, y + 90, 'رقــــــــــــــــــم الملـــــــــــــــــف :', 24),
  ..._comb([642 + dx, 738 + dx, 827 + dx, 916 + dx, 1005 + dx, 1091 + dx], y + 66, y + 111, const ['fileNo_0', 'fileNo_1', 'fileNo_2', 'fileNo_3', 'fileNo_4']),
  _t(618 + dx, y + 91, 'رقم التسجيل الضريبي', 24.5),
  ..._comb([106 + dx, 166 + dx, 223 + dx, 279 + dx, 335 + dx, 389 + dx], y + 68, y + 113, const ['regNo_0', 'regNo_1', 'regNo_2', 'regNo_3', 'regNo_4']),
  _t(1295 + dx, y + 138, 'عنوان المركز الرئيسي :', 23.5),
  ..._box(104 + dx, 1076 + dx, y + 120, y + 165, 'address', 'عنوان المركز الرئيسي', src: FSrc.address, group: gTaxpayerN, width: 2.6),
];

/// تحية النموذج. [c] مركز «السيد الأستاذ»، و[c2] مركز «تحية طيبة».
List<FE> _hello(double c, double c2, {double cx = 689}) => [
  _t(1292, c, 'السيد الأستاذ / رئيس المأمورية', 30, b: true),
  _m(cx, c2, 'تحية طيبة وبعد ،،،', 25.7, b: true),
];

/// السداد: الشيك أعلاه [y1]، والنقدي أعلاه [y2]، والتاريخ أعلاه [yd] حدوده [xs].
List<FE> _payment(double r, double l, double y1, double y2, double yd, List<double> xs, double cLab, {double h = 45, double hd = 45, double dateX = 467}) => [
  _t(1281, y1 + h / 2, 'بالشيك رقم :', 28.8),
  ..._box(l, r, y1, y1 + h, 'chequeNo', 'رقم الشيك', group: _gPay),
  _t(1281, y2 + h / 2 - 1, 'نقداً   بمبلغ', 28.8),
  ..._box(l, r, y2, y2 + h, 'cash', 'نقداً بمبلغ', kind: FKind.amount, group: _gPay, limit: 12),
  _t(dateX, yd + hd / 2 + 4, 'بتاريخ', 26.9),
  ..._date(xs, yd, yd + hd, cLab, 'payDate'),
];

/// شريط «إقرار» من [t] إلى [b] ولسانه أعلاه [tp]. [lines] خطاه.
List<FE> _decl(double t, double b, double tp, double c1, double c2, FText l1, FText l2, {double l = 74, double r = 1303, bool lines = true, double pl = 1106, double pr = 1271, double ph = 42}) => [
  if (lines) ...[FTint(l, t, r - l, 0, width: 1.6), FTint(l, b, r - l, 0, width: 1.6)],
  FPill(pl, tp, pr - pl, ph, 'إقـــــــــــــــــــرار', size: 27, width: lines ? 1.8 : 0, round: true),
  l1,
  l2,
];

/// توقيعا «الإدارة المالية» و«المدير العام». [c] مركز العنوانين، و[y] أعلى مربع الاسم، و[y2] أعلى مربع التوقيع.
List<FE> _signers(double c, double y, double y2, {double dx = 0, double dl = 0, double dy = 0, double h = 45}) => [
  _t(1250 + dx, c, 'الإدارة المالية للشخص الاعتباري :', 29, b: true),
  _t(521 + dx, c, 'المدير العام / رئيس مجلس الإدارة :', 29, b: true),
  for (final (rx, d, k, n) in [(1155.0 + dx, 0.0, 'finName', 'اسم مسئول الإدارة المالية'), (421.0 + dx + dl, dy, 'gmName', 'اسم المدير العام / رئيس مجلس الإدارة')]) ...[
    _t(rx + 122, y + d + h / 2 + 2, 'الاســـــــــــم :', 28.8),
    ..._box(rx - 317, rx, y + d, y + d + h, k, n, group: _gSign),
    _t(rx + 124, y2 + d + h / 2 - 1, 'التوقيـــــــــع :', 27.6),
    ..._box(rx - 317, rx, y2 + d, y2 + d + h, '', ''),
  ],
];

/// «تحريراً في» ومربع تاريخها.
List<FE> _written(double x, List<double> xs, double y, double cLab, {double h = 45}) => [
  _t(x, y + h / 2 + 2, 'تحريراً في', 30),
  ..._date(xs, y, y + h, cLab, 'docDate'),
];

/// الشريط السفلي: موقع المصلحة وبريدها.
List<FE> _foot({double l = 73.5, double r = 1303.5, double t = 1859, double b = 1901, double s = 20}) => [
  FRect(l, t, r - l, b - t, width: 2.4),
  _t(r - 18, (t + b) / 2, 'موقع المصلحة:', s),
  FText(r - 162, nTop((t + b) / 2, s), 'www.incometax.gov.eg', size: s),
  _t(l + 494, (t + b) / 2, 'البريد الإلكتروني:', s),
  FText(l + 20, nTop((t + b) / 2, s), 'tpservice@incometax.gov.eg', size: s, align: FAlign.left),
];

/// رأس عمود: مربع مظلل وسطوره بمراكزها.
List<FE> _th(double l, double r, double t, double b, List<(double, String)> lines, double size, {double width = 1.8, bool open = false}) => [
  FRect(l, t, r - l, b - t, width: width, openTop: open),
  for (final (c, s) in lines) _m((l + r) / 2, c, s.replaceFirst('~', ''), s.startsWith('~') ? size * .84 : size, b: true),
];

/// صفوف مربعات: [cols] (يسار، يمين، مفتاح، اسم، نوع)، و[rows] (أعلى، بادئة، اسم الصف).
List<FE> _rows(List<(double, double, String, String, FKind)> cols, List<(double, String, String)> rows, double h, {double size = 23, bool open = true}) => [
  for (final (t, p, g) in rows)
    for (final (l, r, k, n, kind) in cols) ..._amt(l, r, t, t + h, '${p}_$k', n, g, size: size, kind: kind, open: open),
];

const _a = FKind.amount, _n = FKind.number, _x = FKind.text;

FormDef _def(String id, String title, String no, List<String> sources, List<List<FE>> pages, {List<FInput> extra = const [_regNo, _fileNo, _payDate, _docDate], List<double> crop = _crop, Map<int, List<double>> crops = const {}, Set<int> wide = const {}, List<String> dates = const ['payDate', 'docDate'], Map<String, String> Function(FValues v)? more, List<FWordsOf> words = const []}) => FormDef(
  id: 'eta-stamp-$id',
  title: title,
  formNo: no,
  category: _cat,
  dense: true,
  sources: sources,
  crop: crop,
  pageCrops: crops,
  landscapePages: wide,
  extraInputs: extra,
  amountWords: words,
  derive: (v) => {..._cells(v, dates: dates), ...?more?.call(v)},
  pages: pages,
);

// ---------------- 1 إلى 5: نماذج المأمورية (شريط أخضر غامق) ----------------

/// الشريط الغامق. [w] عرض الصفحة في المسح.
List<FE> _darkHead(double l, double r, double b, List<double> cs, List<FE> left, {double cx = 210, double ey = 138, double ed = 92, double t = 6}) => [
  FRect(l, t, r - l, b - t, width: 2.4),
  _m(r - 145, cs[0], 'وزارة المالية', 30, b: true),
  FLineE(r - 100, cs[0] + 25, r - 190, cs[0] + 25, width: 1.4),
  _m(r - 147, cs[1], 'مصلحة الضرائب المصرية', 27.5, b: true),
  ...left,
  FEmblem(cx - ed / 2, ey, ed),
];

const _fileDash = '- - - -  /  - - - -  /  - - -  /  - - - - - -  /  - - -', _regDash = '- - - -   /  - - - -  /  - - - - - -   /   - - - -';

/// بيانات المأمورية والممول في نماذج 1 إلى 5. [ys] أعلى المربعات السبعة، و[k] إزاحتها الأفقية (حدود المربعات: يمين الكبير ويساره، يمين الصغير ويساره).
List<FE> _office(List<double> ys, double rx, double r1, double l1, double r2, double l2, double r3, double l3, double r4, {String last = 'عنــــــــوان النشـــــــاط :', String lastName = 'عنوان النشاط', double h = 45, String lastKey = 'activityAddress'}) {
  double c(int i) => ys[i] + h / 2 + 3;
  return [
    _t(rx, c(0), 'مأمورية ضرائب :', 25.9),
    ..._box(l1, r1, ys[0], ys[0] + h, 'office_name', 'المأمورية المختصة', group: gIssuerN),
    _t(r2 + 97, c(0), 'شــــعبة :', 25.9),
    ..._box(l2, r2, ys[0], ys[0] + h, 'office_unit', 'الشعبة', group: gIssuerN),
    _t(rx, c(1), 'العنـــــــــــــــــــــــــــــــــوان :', 25.9),
    ..._box(l1, r1, ys[1], ys[1] + h, 'office_address', 'عنوان المأمورية', group: gIssuerN),
    _t(r2 + 97, c(1), 'تليفون :', 25.9),
    ..._box(l2, r2, ys[1], ys[1] + h, 'office_phone', 'تليفون المأمورية', group: gIssuerN, fit: false),
    _t(rx, c(2), 'البريد الإلكتروني :', 25.9),
    ..._box(l1, r1, ys[2], ys[2] + h, 'office_email', 'بريد المأمورية الإلكتروني', group: gIssuerN, fit: false),
    _t(r2 + 97, c(2), 'فاكس :', 25.9),
    ..._box(l2, r2, ys[2], ys[2] + h, 'office_fax', 'فاكس المأمورية', group: gIssuerN, fit: false),
    _t(rx, c(3), 'رقــــــــــــم الملـــــــــــف :', 25.9),
    ..._box(r3 + 98, r1 - 6, ys[3], ys[3] + h, 'fileNo', 'رقم الملف', group: gTaxpayerN, center: true, fit: false, empty: _fileDash, es: 23, hint: 'الأجزاء بينها /، مثل 5/123/456/78/9'),
    _t(r4 + 246, c(3), 'رقم التسجيل الضريبي', 25.9),
    ..._box(l3, r4, ys[3], ys[3] + h, 'regNo', 'رقم التسجيل الضريبي', kind: FKind.regNo, src: FSrc.regNo, group: gTaxpayerN, center: true, empty: _regDash, es: 24),
    _t(rx, c(4), 'رقــــــــــــم الصــــــــــــادر :', 25.9),
    ..._box(r3, r1 - 6, ys[4], ys[4] + h, 'outNo', 'رقم الصادر', group: _gOut),
    _t(r4 + 153, c(4), 'تاريخ الصادر :', 25.9),
    ..._box(l3, r4, ys[4], ys[4] + h, 'outDate', 'تاريخ الصادر', kind: FKind.date, group: _gOut),
    _t(rx, c(5), 'اســــــــــم الممـــــــــول :', 25.9),
    ..._box(r3, r1 - 6, ys[5], ys[5] + h, 'taxpayer', 'اسم الممول', src: FSrc.taxpayer, group: gTaxpayerN),
    _t(r4 + 158, c(5), 'النشــــــــــــــــــــاط :', 25.9),
    ..._box(l3, r4, ys[5], ys[5] + h, 'activity', 'النشاط', src: FSrc.activity, group: gTaxpayerN),
    _t(rx, c(6), last, 24.6),
    ..._box(l3, r1 - 6, ys[6], ys[6] + h, lastKey, lastName, group: gTaxpayerN),
  ];
}

/// «رئيس المأمورية» و«التوقيع» وتاريخ التحرير أسفل 1 و2.
List<FE> _chief(double x, double r, double l, double y1, double y2, double xd, List<double> xs, double yd, double cd) => [
  _t(x, y1 + 24, 'رئيس المأمورية', 26.4),
  ..._box(l, r, y1, y1 + 45, 'manager', 'رئيس المأمورية', group: _gSign),
  _t(x, y2 + 24, 'التوقيع', 26.4),
  ..._box(l, r, y2, y2 + 45, '', ''),
  _t(xd, yd + 14, 'تحريراً في', 27.6),
  ..._date(xs, yd - 1, yd + 43, cd, 'docDate'),
];

const _c1 = [-80.0, -51.0, 1390.0, 2028.0];
final formStamp1 = _def('1-audit-date', 'إخطار بتحديد موعد الفحص', 'نموذج رقم 1 فحص ضريبة دمغة', const ['c-01'], [
  [
    ..._page(l: 4, r: 1305, t: 6, b: 1972),
    FTint(4, 1746, 1301, 0, width: 2),
    FTint(4, 1883, 1301, 0, width: 2),
    ..._darkHead(4, 1305, 282, const [62, 106], [
      _t(426, 62, 'نموذج رقم ١ فحص ضريبة دمغة', 31.1, b: true),
      _t(435, 107, '(يرسل بالبريد المسجل مصحوباً بعلم الوصول)', 22.4, b: true),
    ], ey: 128, ed: 146, cx: 232),
    _m(643, 164, 'إخطــــــــــــار', 38.8, b: true),
    _m(635, 232, 'بتحديد موعد الفحص', 43.4, b: true),
    ..._office(const [338, 418, 499, 584, 673, 755, 838], 1293, 1100, 400, 278, 19, 595, 20, 428),
    _t(1292, 964, 'أتشرف بإخطاركم بأن السيد :', 29.3),
    ..._box(21, 967, 942, 987, 'officer', 'مأمور الفحص', group: _gVisit),
    _t(1292, 1074, 'مأمور الفحص بالمأمورية سيحضر لكم في', 29.2),
    ..._date(const [435, 573, 659, 724], 1061, 1106, 1041, 'visitDate', at: const [502, 620, 693]),
    _t(1292, 1177, 'لفحص الدفاتر والسجلات عن الفترة الضريبية', 28.9),
    _t(772, 1170, 'من', 27.6),
    ..._box(440, 724, 1146, 1191, 'periodFrom', 'الفترة الضريبية من', group: _gPeriod, center: true, fit: false, empty: '............... / ....................', es: 25, hint: 'مثل: 1/2025'),
    _t(382, 1168, 'إلى', 27.6),
    ..._box(22, 322, 1146, 1191, 'periodTo', 'الفترة الضريبية إلى', group: _gPeriod, center: true, fit: false, empty: '............... / ....................', es: 25, hint: 'مثل: 12/2025'),
    _t(1292, 1278, 'وأن الفحص سيكون اعتباراً من', 26.9),
    ..._date(const [436, 574, 660, 724], 1257, 1302, 1239, 'auditFrom', at: const [502, 620, 693]),
    _t(388, 1284, 'إلى', 27.6),
    ..._date(const [22, 159, 245, 310], 1257, 1302, 1239, 'auditTo', at: const [88, 204, 279]),
    _t(1292, 1394, 'وذلك لمدة', 26),
    ..._box(749, 1164, 1371, 1416, 'duration', 'مدة الفحص', group: _gVisit, hint: 'مثل: 15 يوماً'),
    _t(720, 1394, 'تقريباً', 28.8),
    _m(635, 1530, 'وتفضلوا بقبول فائق الاحترام ،،،', 31.7, b: true),
    ..._chief(719, 525, 22, 1617, 1673, 1292, const [809, 946, 1032, 1097], 1627, 1608),
    _t(1292, 1787, 'يراعى إرسال هذا النموذج قبل عشرة أيام من تاريخ بدء الفحص وفقاً لحكم المادة (٣) من اللائحة التنفيذية لقانون ضريبة الدمغة', 27.7),
    _t(1292, 1843, 'الصادر بالقانون رقم ١١١ لسنة ١٩٨٠ وتعديلاته .', 29.8),
    ..._foot(l: 4, r: 1305, t: 1926, b: 1972, s: 21),
  ],
], crop: _c1, extra: const [
  _docDate,
  FInput(key: 'visitDate', label: 'تاريخ حضور مأمور الفحص', kind: FKind.date, group: _gVisit),
  FInput(key: 'auditFrom', label: 'الفحص اعتباراً من', kind: FKind.date, group: _gVisit),
  FInput(key: 'auditTo', label: 'الفحص إلى', kind: FKind.date, group: _gVisit),
], dates: const ['docDate', 'visitDate', 'auditFrom', 'auditTo']);

const _c2 = [-83.0, -51.0, 1398.0, 2044.0];
final formStamp2 = _def('2-access-request', 'طلب بالاطلاع على المحررات والمستندات والدفاتر والسجلات', 'نموذج رقم 2 / ف / دمغة', const ['c-02'], [
  [
    ..._page(l: 2, r: 1315, t: 6, b: 1988),
    ..._darkHead(2, 1315, 287, const [48, 95], [
      _t(380, 47, 'نموذج رقم ٢ / ف / دمغة', 30, b: true),
      _t(436, 93, '(يرسل بالبريد المسجل مصحوباً بعلم الوصول)', 22.5, b: true),
      _m(235, 131, '(صورة كربون)', 27.9, b: true),
    ], ey: 153, ed: 126, cx: 235),
    _m(656, 124, 'طلب', 36.2, b: true),
    _m(652, 184, 'بالاطلاع على المحررات والمستندات', 40.6, b: true),
    _m(652, 244, 'والدفاتر والسجلات', 40.2, b: true),
    ..._office(const [328, 413, 496, 580, 671, 753, 839], 1303, 1103, 398, 282, 16, 598, 17, 429),
    FRect(18, 916, 1281, 740, width: 2.4),
    _t(1288, 962, 'تسهيلاً للفحص الذي تجريه المأمورية وتطبيقاً للمادة (١٠) من قانون ضريبة الدمغة الصادر بالقانون رقم ١١١ لسنة ١٩٨٠ وتعديلاته', 27.8),
    _t(1282, 1021, 'ولائحته التنفيذية ، برجاء موافاتنا بالبيانات الآتية :', 27.9),
    ...dotLines(1290, 27, 1080, 57, 10, 'request', 'البيانات المطلوبة', 26, group: 'البيانات المطلوبة', own: true),
    ..._chief(717, 523, 20, 1734, 1791, 1302, const [807, 945, 1031, 1096], 1747, 1727),
    ..._foot(l: 2, r: 1315, t: 1938, b: 1988, s: 21),
  ],
], crop: _c2, extra: const [_docDate], dates: const ['docDate']);

const _c3 = [-83.0, -60.0, 1398.0, 2035.0], _c3b = [-83.0, -54.0, 1398.0, 2041.0];
final formStamp3 = _def('3-access-minutes', 'محضر اطلاع', 'نموذج رقم 3 / ف / دمغة', const ['c-03', 'c-24'], [
  [
    ..._page(l: 4, r: 1315, t: 2, b: 1976),
    ..._darkHead(4, 1315, 276, const [28, 74], [
      _t(341, 28, 'نموذج رقم ٣ / ف / دمغة', 29.6, b: true),
    ], ey: 66, ed: 180, cx: 193, t: 2),
    _m(656, 158, 'محضر اطلاع', 44.5, b: true),
    ..._office(const [320, 404, 486, 570, 654, 736, 822], 1301, 1100, 397, 282, 17, 597, 18, 429),
    _t(1299, 958, 'أنه في يوم', 27.6),
    ..._date(const [809, 947, 1034, 1100], 942, 987, 915, 'accessDate', at: const [876, 992, 1069]),
    _t(727, 957, 'بمعرفتي أنا', 27.6),
    ..._box(17, 565, 939, 984, 'officer', 'بمعرفتي أنا (مأمور الضرائب)', group: 'المحضر'),
    _t(1298, 1140, 'وبصفتي من مأموري الضبط القضائي طبقاً لأحكام القانون رقم ١١١ لسنة ١٩٨٠ بإصدار قانون ضريبة الدمغة، وتعديلاته ،', 30.8),
    _t(1300, 1218, 'ولائحته التنفيذية انتقلت إلى مقر نشاط الممول:', 28.6),
    _t(1300, 1297, 'وقد تم الاطلاع على ما يلي:', 30, b: true),
    ...dotLines(1290, 30, 1343, 57, 11, 'seen1', 'ما تم الاطلاع عليه', 26, group: 'المحضر', own: true),
    ..._foot(l: 4, r: 1315, t: 1930, b: 1976, s: 21),
  ],
  [
    ..._page(l: 2, r: 1310, t: 8, b: 1982),
    ...dotLines(1289, 30, 48, 57.3, 12, 'seen2', 'تابع ما تم الاطلاع عليه', 26, group: 'المحضر', own: true),
    _t(1297, 747, 'هذا وأسفر الاطلاع عن وجود المخالفات التالية:', 30.8, b: true),
    ...dotLines(1289, 30, 819, 56, 13, 'violations', 'المخالفات', 26, group: 'المحضر', own: true),
    _m(653, 1595, 'وقد تحرر هذا المحضر إثباتاً للاطلاع الذي انتهى اليوم.', 29.4, b: true),
    _t(1268, 1752, 'تحريراً في', 28.8),
    ..._date(const [803, 944, 1032, 1099], 1725, 1770, 1700, 'docDate', at: const [871, 990, 1067]),
    _t(712, 1746, 'مأمور الضرائب', 28.8),
    ..._box(14, 526, 1721, 1766, 'taxOfficer', 'مأمور الضرائب', group: _gSign),
    FRect(2, 1924, 1308, 58, width: 2.4),
  ],
], crop: _c3, crops: const {1: _c3b}, extra: const [_docDate, FInput(key: 'accessDate', label: 'أنه في يوم', kind: FKind.date, group: 'المحضر')], dates: const ['docDate', 'accessDate']);

/// الرصيد بالحروف من خانته المملوءة (مدين، وإلا دائن)، والمختار من «مدين / دائن» مسطر.
Map<String, String> _balance(FValues v) {
  final d = fv(v, 'debit'), c = fv(v, 'credit');
  return {'balanceWords': amountText(d.isNotEmpty ? d : c), 'side': d.isNotEmpty ? 'مدين' : (c.isNotEmpty ? 'دائن' : '')};
}

/// جدول المطالبة في 4 و5: [ys] خطوط الصفوف العشرة، و[xs] حدود الأعمدة من اليسار.
List<FE> _claim(List<double> ys, List<double> xs, double head, double tx) => [
  FRect(xs[0], head, xs[1] - xs[0], ys[0] - head, width: 2.4),
  _m((xs[0] + xs[1]) / 2, (head + ys[0]) / 2, 'جنيـــــــه', 26.4),
  for (final (i, (s, no, k)) in const [
    ('الضريبة المستحقة', '١', 'due'),
    ('مقابل التأخير', '٢', 'delay'),
    ('', '٣', 'previous'),
    ('إجمالي المستحق (١+٢+٣)', '٤', 'totalDue'),
    ('يخصم', '', ''),
    ('تسديدات الممول خلال العام', '٥', 'paid'),
    ('', '', 'other1'),
    ('', '', 'other2'),
    ('الرصيد بعد خصم التسديدات (٤-٥)', '٦', 'balance'),
  ].indexed) ...[
    FRect(xs[2], ys[i], xs[3] - xs[2], ys[i + 1] - ys[i], width: 2.2),
    if (s.isNotEmpty) _t(tx, (ys[i] + ys[i + 1]) / 2 + 3, s, 27.6, u: s == 'يخصم'),
    if (k.startsWith('other')) ...[
      FField('${k}_item', 'بند تسديد آخر', tx, nTop((ys[i] + ys[i + 1]) / 2 + 1, 26), tx - xs[2] - 60, size: 26, group: _gDebt, own: true),
      FDots(tx, xs[2] + 60, (ys[i] + ys[i + 1]) / 2 + 9, step: 4.2, r: 0.9),
    ],
    if (k == 'previous') ...[
      _t(tx, (ys[i] + ys[i + 1]) / 2 + 3, 'رصيد سابق مدين بالتسوية رقم', 25.7),
      FField('settlementNo', 'رقم التسوية', tx - 318, nTop((ys[i] + ys[i + 1]) / 2 + 3, 24), 92, size: 24, group: _gDebt, own: true, centerValue: true, limit: 10),
      FDots(tx - 318, tx - 408, (ys[i] + ys[i + 1]) / 2 + 11, step: 4.2, r: 0.9),
      _t(tx - 412, (ys[i] + ys[i + 1]) / 2 + 3, 'بتاريخ :', 25.7),
      FField('settlementDate', 'تاريخ التسوية', tx - 496, nTop((ys[i] + ys[i + 1]) / 2 + 3, 20), 306, size: 24, emptySize: 20, kind: FKind.date, group: _gDebt, own: true, empty: '........... / ............... / ............................'),
    ],
    FRect(xs[1], ys[i], xs[2] - xs[1], ys[i + 1] - ys[i], width: 2.2),
    if (no.isNotEmpty) _m((xs[1] + xs[2]) / 2, (ys[i] + ys[i + 1]) / 2 + 3, no, 24, b: true),
    ..._amt(xs[0], xs[1], ys[i], ys[i + 1], k, const {'due': 'الضريبة المستحقة', 'delay': 'مقابل التأخير', 'previous': 'رصيد سابق مدين', 'totalDue': 'إجمالي المستحق', 'paid': 'تسديدات الممول خلال العام', 'other1': 'مبلغ التسديد الآخر', 'other2': 'مبلغ التسديد الآخر', 'balance': 'الرصيد بعد خصم التسديدات', '': ''}[k]!, _gDebt, size: 26, open: false, width: 2.2),
  ],
];

const _c4 = [-75.0, -56.0, 1425.0, 2065.0];
List<FE> _claimPage(List<double> crop, double fr, double b, FText no, List<FText> titles, List<FE> office, double yBasis, double yOpt, List<double> optX, List<double> optR, List<FE> years, List<FE> table, double yBal, List<double> balX, double yWords, double yT, double yN, double yS, List<double> sx, List<double> dx, double fTop) => [
  ..._page(l: 2, r: fr, t: 8, b: fTop + 48),
  ..._darkHead(2, fr, b, const [54, 100], [
    no,
    _t(434, 90, '( يرسل بالبريد المسجل مصحوباً بعلم الوصول )', 22, b: true),
  ], ey: 116, ed: 168, cx: 150, t: 8),
  ...titles,
  ...office,
  _t(fr - 30, yBasis, '( ضع علامة (', 28.1),
  FMark(fr - 192, yBasis - 14, 28, key: 'tick', option: '1', square: true, width: 0),
  _t(fr - 200, yBasis, ') أمام أساس المطالبة )', 28.1),
  ...years,
  for (final (i, s) in const ['عدم الطعن', 'اتفاق مباشر', 'قرار لجنة طعن', 'حكم محكمة'].indexed) ...[
    _t(optR[i], yOpt, s, 30),
    FMark(optX[i], yOpt - 18, 36, key: 'basis', option: s, square: true, width: 2),
  ],
  ...table,
  _t(fr - 6, yBal + 28, 'رصيد مدين واجب السداد', 25),
  ..._amt(balX[0], balX[1], yBal, yBal + 47, 'debit', 'رصيد مدين واجب السداد', 'الرصيد', size: 26, width: 1.8),
  _t(balX[0] - 15, yBal + 28, 'رصيد دائن (مسدد بالزيادة)', 26.4),
  ..._amt(balX[2], balX[3], yBal, yBal + 47, 'credit', 'رصيد دائن (مسدد بالزيادة)', 'الرصيد', size: 26, width: 1.8),
  _t(fr - 8, yWords, 'الرصيد (', 26),
  _t(fr - 94, yWords, 'مدين', 26, showIf: '!side=مدين'),
  _t(fr - 94, yWords, 'مدين', 26, u: true, showIf: 'side=مدين'),
  _t(fr - 154, yWords, '/', 26),
  _t(fr - 172, yWords, 'دائن', 26, showIf: '!side=دائن'),
  _t(fr - 172, yWords, 'دائن', 26, u: true, showIf: 'side=دائن'),
  _t(fr - 222, yWords, ') بالحروف ( فقط', 26),
  FField('balanceWords', 'الرصيد بالحروف', fr - 392, nTop(yWords, 26), fr - 392 - 62, size: 26, input: false),
  FDots(fr - 392, 62, yWords + 9, step: 4.2, r: 0.9),
  _t(48, yWords, ')', 26),
  for (final (i, (s, k)) in const [('مأمور الفحص', 'auditor'), ('مأمور التحصيل', 'collector'), ('رئيس المأمورية', 'manager')].indexed) ...[
    _m(sx[i * 2] + (sx[i * 2 + 1] - sx[i * 2]) * 0.5 - (i == 0 ? 2 : 0), yT, s, 27.6),
    _t(sx[i * 2 + 1] + 94, yN + 27, 'الاســـــــم :', 25.9),
    ..._box(sx[i * 2], sx[i * 2 + 1], yN, yN + 49, k, s, group: _gSign),
    _t(sx[i * 2 + 1] + 97, yS + 26, 'التوقيــــع :', 25.9),
    ..._box(sx[i * 2], sx[i * 2 + 1], yS, yS + 49, '', ''),
  ],
  _t(fr - 13, yS + 30, 'تحريراً في', 26.4),
  ..._date(dx, yS - 1, yS + 47, yN + 34, 'docDate'),
  ..._foot(l: 2, r: fr, t: fTop, b: fTop + 48, s: 21),
];

final formStamp4 = _def('4-claim-natural', 'مطالبة وتنبيه بسداد الضريبة المستحقة على الأشخاص الطبيعيين', 'نموذج رقم 4 / س / دمغة', const ['c-04'], [
  _claimPage(
    _c4, 1350, 299,
    _t(354, 55, 'نموذج رقم ٤ / س / دمغة', 25.2, b: true),
    [
      _m(669, 172, 'مطالبة وتنبيه بسداد الضريبة المستحقة على الأشخاص', 36.2, b: true),
      _m(677, 215, 'الطبيعيين وفقاً لأحكام المادتين (٦) ، (١٠) من', 37.2, b: true),
      _m(669, 258, 'القانون رقم ١١١ لسنة ١٩٨٠ وتعديلاته', 37.2, b: true),
    ],
    _office(const [325, 408, 491, 576, 668, 753, 839], 1339, 1134, 390, 275, 22, 603, 22, 426, last: 'عنوان المركز الرئيسي :', lastName: 'عنوان المركز الرئيسي', lastKey: 'address'),
    923, 989, const [1128, 807, 449, 55], const [1314, 1038, 706, 285],
    [_t(538, 922, 'ســـــنوات المطالبـــــة :', 27.6), ..._box(22, 324, 897, 942, 'years', 'سنوات المطالبة', group: _gClaim, hint: 'مثل: 2023 / 2025')],
    _claim(const [1058, 1118, 1177, 1235, 1291, 1350, 1407, 1464, 1522, 1590], const [22, 339, 439, 1335], 1018, 1319),
    1599, const [688, 1092, 22, 399], 1713, 1775, 1804, 1863, const [685, 911, 350, 575, 13, 238], const [1044, 1127, 1183, 1240], 1942,
  ),
], crop: _c4, extra: const [_docDate, FInput(key: 'basis', label: 'أساس المطالبة', kind: FKind.choice, options: ['عدم الطعن', 'اتفاق مباشر', 'قرار لجنة طعن', 'حكم محكمة'], group: _gClaim)], dates: const ['docDate'], more: _balance, words: const [FWordsOf('balanceWords', 'debit'), FWordsOf('creditWords', 'credit')]);

const _c5 = [-75.0, -46.0, 1395.0, 2033.0];
final formStamp5 = _def('5-claim-legal', 'مطالبة وتنبيه بسداد الضريبة المستحقة على الأشخاص الاعتبارية', 'نموذج رقم 5 / س / دمغة', const ['c-05'], [
  _claimPage(
    _c5, 1325, 296,
    _t(362, 52, 'نموذج رقم ٥ / س / دمغة', 24.8, b: true),
    [
      _m(654, 176, 'مطالبة وتنبيه بسداد الضريبة المستحقة على الأشخاص', 35.8, b: true),
      _m(654, 217, 'الاعتبارية وفقاً لأحكام المادتين (٦) ، (١٠)', 37.2, b: true),
      _m(654, 259, 'من القانون رقم ١١١ لسنة ١٩٨٠ وتعديلاته', 37.2, b: true),
    ],
    _office(const [321, 408, 494, 577, 668, 754, 839], 1314, 1113, 384, 268, 22, 590, 22, 416, last: 'عنوان المركز الرئيسي :', lastName: 'عنوان المركز الرئيسي', lastKey: 'address'),
    944, 1002, const [1128, 812, 460, 71], const [1313, 1038, 713, 295],
    [_t(545, 944, 'ســـــنوات المطالبـــــة :', 27.6), ..._box(20, 330, 921, 966, 'years', 'سنوات المطالبة', group: _gClaim, hint: 'مثل: 2023 / 2025')],
    _claim(const [1069, 1129, 1187, 1242, 1299, 1358, 1415, 1471, 1529, 1598], const [22, 333, 430, 1317], 1028, 1302),
    1611, const [668, 1066, 27, 384], 1706, 1775, 1804, 1863, const [677, 899, 346, 568, 13, 235], const [1032, 1113, 1169, 1222], 1927,
  ),
], crop: _c5, extra: const [_docDate, FInput(key: 'basis', label: 'أساس المطالبة', kind: FKind.choice, options: ['عدم الطعن', 'اتفاق مباشر', 'قرار لجنة طعن', 'حكم محكمة'], group: _gClaim)], dates: const ['docDate'], more: _balance, words: const [FWordsOf('balanceWords', 'debit'), FWordsOf('creditWords', 'credit')]);

// ---------------- 6 و7: التأمين ----------------

const _c6p1 = [(657.0, 822.0, 'value', 'قيمة الأقساط', _a), (475.0, 640.0, 'sum', 'قيمة الأقساط عن الشهور السابقة والشهر الحالي', _a), (297.0, 462.0, 'due', 'الضريبة المستحقة', _a), (117.0, 281.0, 'paid', 'الضريبة المسددة', _a)];
const _c6p2 = [(702.0, 881.0, 'value', 'قيمة الأقساط', _a), (505.0, 684.0, 'sum', 'قيمة الأقساط عن الشهور السابقة والشهر الحالي', _a), (311.0, 490.0, 'due', 'الضريبة المستحقة', _a), (115.0, 294.0, 'paid', 'الضريبة المسددة', _a)];

final formStamp6 = _def('6-insurance', 'إخطار بالضريبة المستحقة على أقساط ومقابل التأمين', 'نموذج رقم 6 / خ / دمغة', const ['17-1', '17-2'], [
  [
    ..._page(),
    FTint(104.5, 977, 1185, 850, width: 5),
    ..._head(
      _t(405, 136, 'نموذج رقم ٦ / خ / دمغة', 26.1, b: true),
      cx: 280),
    _m(682, 263, 'إخطـــــــــــــار', 32.7, b: true),
    _m(687, 311, 'بالضريبة المستحقة على أقساط ومقابل التأمين', 31.1, b: true),
    ..._hello(415, 460),
    ..._payer(0, 491),
    _t(1279, 693, 'تطبيقاً لحكم المادة (٥٠) بنود [١]، [٢]، [٣] من قانون ضريبة الدمغة الصادر بالقانون رقم (١١١) لسنة ١٩٨٠ وتعديلاته', 29.4),
    _t(1286, 752, 'ولائحته التنفيذية، نتشرف بأن نرفق بياناً بأقساط ومقابل التأمين عن شهر', 30.5),
    ..._box(177, 402, 729, 774, 'month', 'عن شهر', group: _gPeriod, hint: 'مثل: يناير 2026'),
    _t(161, 752, 'وقيمة', 29.3),
    _t(1284, 812, 'الضريبة المستحقة والمسددة عن الفترة المشار إليها .', 29.9),
    ..._payment(1115, 733, 850, 915, 915, const [104, 235, 317, 379], 899),
    ..._th(836, 1288, 979, 1110, const [(1046, 'بيــــــــــــان')], 35.8),
    ..._th(657, 822, 979, 1110, const [(1003, 'قيمة الأقساط'), (1086, 'جنيه')], 22),
    ..._th(475, 640, 979, 1110, const [(1003, 'قيمة الأقساط عن'), (1024, 'الشهور السابقة'), (1045, 'والشهر الحالي'), (1086, 'جنيه')], 20.6),
    ..._th(297, 462, 979, 1110, const [(1003, 'الضريبة'), (1024, 'المستحقة'), (1086, 'جنيه')], 22),
    ..._th(107, 281, 979, 1110, const [(1003, 'الضريبة'), (1024, 'المسددة'), (1086, 'جنيه')], 22),
    _t(1281, 1144, 'أولاً:', 26.2, b: true),
    _t(1235.9, 1144, 'أقساط تأمين الأشخاص م (٥٠) بند [ ١ ]', 26.2, b: true, u: true),
    _m(490, 1150, '(قيمة الأقساط × سعر الضريبة ١٪)', 26.4, b: true),
    _t(1281, 1233, '(أ) التأمين على الحياة (ويشمل جميع أنواع', 26.5, b: true),
    _t(1274, 1277, 'التأميـــــــــــــن التــــــــــــي تتعلــــــــــــق بالحيــــــــــــاة)', 27.7, b: true),
    _t(1281, 1365, '(ب) التأميـــــن ضـــــد الأمـــــراض أو الإصـــــابات', 26.5, b: true),
    _t(1281, 1409, 'الجســـــــــــــدية أو المســــــــــــئولية المدنيــــــــــــة', 27.6, b: true),
    _t(1281, 1497, '(ج) التأميــــــن الإجبــــــاري أيــــــاً كــــــان نوعــــــه', 27.7, b: true),
    _t(1281, 1541, '(مثل تأمينات السيارات ، تأمينات على حياة', 26.8, b: true),
    _t(1276, 1585, 'العاملين ، التأمين على عمال المناجم والمحاجر)', 23.3, b: true),
    _t(1281, 1672, '(د) أقساط تأمين أخرى', 25.6, b: true),
    _t(1281, 1760, 'الإجمالــــــي (١)', 27.8, b: true),
    ..._rows(_c6p1, const [(1232, 'a1', 'أولاً (أ) التأمين على الحياة'), (1367, 'a2', 'أولاً (ب) الأمراض أو الإصابات'), (1539, 'a3', 'أولاً (ج) التأمين الإجباري'), (1627, 'a4', 'أولاً (د) أقساط أخرى'), (1717, 'a9', 'الإجمالي (1)')], 58, size: 25),
    _t(402, 1873, 'انظر خلفه', 32, b: true),
    const FTint(130, 1866.5, 126, 13, fill: 0x000000),
    for (var i = -14; i < 14; i++) FTint(106 + 27 * (i + .5).abs() / 14, 1873.0 + i, 28 - 27 * (i + .5).abs() / 14, 1.2, fill: 0x000000),
  ],
  [
    ..._page(t: 97, b: 1859),
    _t(1247, 164, 'ثانياً:', 27, b: true),
    _t(1194.7, 164, 'أقساط التأمين المتعلقة بمقابل', 27, b: true, u: true),
    _t(1247, 202, 'التأمين على أعمال النقل البري والنهري', 26.2, b: true, u: true),
    _t(1247, 246, 'والبحري والجوي م (٥٠) بند [ ٢ ]', 25.4, b: true, u: true),
    _m(531, 242, '(قيمة الأقساط × سعر الضريبة ١٠٪)', 23.8, b: true),
    _t(1252, 347, '(أ) تأمين ضد الحريق', 24.4, b: true),
    _t(1252, 410, '(ب) التأمين ضد أخطار النقل', 24.1, b: true),
    _t(1252, 442, 'البري والنهري والبحري والجوي', 23.9, b: true),
    _t(1252, 504, '(ج) التأمين على البضائع والمنقولات', 24.3, b: true),
    _t(1252, 537, 'والركاب وأمور الشحن', 22.8, b: true),
    _t(1252, 600, '(د) التأمين على أجسام السفن', 23.2, b: true),
    _t(1252, 632, 'والطائرات ومهماتها', 23.3, b: true),
    _t(1252, 693, '(هـ) تأمينات الحوادث الشخصية', 24.1, b: true),
    _t(1252, 757, '(و) التأمينات الشخصية', 24.4, b: true),
    _t(1252, 820, '(ز) التأمينات الهندسية', 24.4, b: true),
    _t(1252, 883, '(ي) تأمين سيارات (إجباري / تكميلي)', 24.4, b: true),
    _t(1252, 947, 'الإجمالي (٢)', 24.4, b: true),
    _t(1252, 1020, 'ثالثاً:', 24.5, b: true),
    _t(1204.6, 1020, 'أقساط التأمينات الأخرى ومقابل هذه', 24.5, b: true, u: true),
    _t(1250, 1063, 'التأمينات م (٥٠) بند [ ٣ ]', 24.8, b: true, u: true),
    _m(531, 1046, '(قيمة الأقساط × سعر الضريبة ١٠٪)', 23.8, b: true),
    _t(1252, 1172, 'الإجمالي (٣)', 24.4, b: true),
    _t(1252, 1246, 'إجمالي (١) + (٢) + (٣)', 24.4, b: true),
    ..._rows(_c6p2, const [(317, 'b1', 'ثانياً (أ) الحريق'), (415, 'b2', 'ثانياً (ب) أخطار النقل'), (510, 'b3', 'ثانياً (ج) البضائع والمنقولات'), (606, 'b4', 'ثانياً (د) السفن والطائرات'), (671, 'b5', 'ثانياً (هـ) الحوادث الشخصية'), (736, 'b6', 'ثانياً (و) التأمينات الشخصية'), (799, 'b7', 'ثانياً (ز) التأمينات الهندسية'), (865, 'b8', 'ثانياً (ي) تأمين سيارات'), (932, 'b9', 'الإجمالي (2)'), (1083, 'c1', 'ثالثاً: التأمينات الأخرى'), (1142, 'c9', 'الإجمالي (3)'), (1206, 't', 'إجمالي (1) + (2) + (3)')], 34, open: false, size: 21),
    ..._decl(1381, 1553, 1359, 1443, 1497,
      _t(1253, 1443, 'أقر أنا الموقع أدناه بأن البيانات الواردة بالإخطار مطابقة لحجم التعاملات خلال الشهر ومن واقع الدفاتر والمستندات', 28),
      _t(1267, 1497, 'المؤيدة لذلك، وقد تم إعدادها وفقاً لأحكام قانون ضريبة الدمغة وتعديلاته ولائحته التنفيذية.', 27.2),
    ),
    ..._signers(1592, 1631, 1686),
    ..._written(970, const [550, 681, 763, 825], 1788, 1772),
    ..._foot(),
  ],
], crops: const {});

final formStamp7 = _def('7-insurance-annual', 'إخطار سنوي بالضريبة المستحقة على أقساط ومقابل التأمين', 'نموذج رقم 7 / خ / دمغة', const ['18-1'], [
  [
    ..._page(),
    ..._head(
      _t(358, 136, 'نموذج رقم ٧ / خ / دمغة', 26, b: true),
      ),
    _m(686, 269, 'إخطار سنوي', 36.9, b: true),
    _m(689, 321, 'بالضريبة المستحقة على أقساط ومقابل التأمين', 37.5, b: true),
    ..._hello(395, 439),
    ..._payer(-20, 458),
    _t(1294, 663, 'تطبيقاً لحكم المادة (٥٠) بند [٤] من قانون ضريبة الدمغة الصادر بالقانون رقم (١١١) لسنة ١٩٨٠ وتعديلاته', 33),
    _t(1294, 713, 'ولائحته التنفيذية ، نتشرف بأن نرفق بياناً بأقساط التأمين ومقابل التأمين التي تحصلها شركات التأمين سنوياً', 31.8),
    _t(1294, 762, 'وقيمة ضريبة الدمغة المستحقة والمسددة .', 30.3),
    ..._payment(1117, 735, 804, 860, 802, const [106, 237, 319, 381], 786, dateX: 471),
    ..._th(1006, 1300, 945, 1069, const [(1000, 'عدد الأقساط')], 25.8),
    ..._th(733, 984, 945, 1069, const [(965, 'قيمة'), (995, 'الأقساط'), (1042, 'جنيه')], 23.5),
    ..._th(627, 711, 945, 1069, const [(998, 'سعر'), (1017, 'الضريبة')], 19),
    ..._th(356, 607, 945, 1069, const [(983, 'الضريبة المستحقة'), (1032, 'جنيه')], 24.6),
    ..._th(79, 329, 945, 1069, const [(983, 'الضريبة المسددة'), (1032, 'جنيه')], 24.6),
    ..._amt(1009, 1300, 1093, 1183, 'count', 'عدد الأقساط', 'بيان الضريبة', kind: _n, open: false, size: 26, width: 2.6),
    ..._amt(735, 984, 1093, 1183, 'value', 'قيمة الأقساط', 'بيان الضريبة', open: false, size: 26, width: 2.6),
    const FRect(628, 1093, 83, 90, width: 1.8),
    _m(669.5, 1140, '٠٫٠٠٨', 30, b: true),
    ..._amt(359, 607, 1093, 1183, 'due', 'الضريبة المستحقة', 'بيان الضريبة', open: false, size: 26, width: 2.6),
    ..._amt(81, 329, 1093, 1183, 'paid', 'الضريبة المسددة', 'بيان الضريبة', open: false, size: 26, width: 2.6),
    ..._decl(1301, 1473, 1279, 1364, 1418,
      _t(1251, 1364, 'أقر أنا الموقع أدناه بأن البيانات الواردة بالإخطار مطابقة لحجم التعاملات خلال السنة ومن واقع الدفاتر والمستندات', 27.9),
      _t(1266, 1418, 'المؤيدة لذلك، وقد تم إعدادها وفقاً لأحكام قانون ضريبة الدمغة وتعديلاته ولائحته التنفيذية.', 27.2),
    ),
    ..._signers(1558, 1598, 1653),
    ..._written(886, const [473, 604, 686, 748], 1784, 1769),
    ..._foot(),
  ],
]);

// ---------------- 8: التسهيلات الائتمانية ----------------

const _c8 = [(835.0, 1018.0, 'value', 'الرصيد', _a), (586.0, 770.0, 'due', 'الضريبة المستحقة', _a), (341.0, 525.0, 'paid', 'الضريبة المسددة', _a), (99.0, 283.0, 'sum', 'إجمالي قيمة الرصيد المجمع', _a)];
const _quarters = ['الأولى', 'الثانية', 'الثالثة', 'الرابعة'];

/// كلمة الفترة المطبوعة: المختارة مسطرة، والباقي كما طُبع.
List<FE> _quarter(double x, double c, String q, double size) => [_t(x, c, q, size, showIf: '!quarter=$q'), _t(x, c, q, size, b: true, u: true, showIf: 'quarter=$q')];

final formStamp8 = _def('8-credit', 'إخطار ربع سنوي بالضريبة المستحقة على الأرصدة المجمعة للتسهيلات الائتمانية والقروض والسلف', 'نموذج رقم 8 / خ / دمغة', const ['19-1'], [
  [
    ..._page(),
    ..._head(
      _t(358, 138, 'نموذج رقم ٨ / خ / دمغة', 20.2, b: true),
      cx: 220),
    _m(690, 240, 'إخطار ربع سنوي', 26, b: true),
    _m(690, 278, 'بالضريبة المستحقة على الأرصدة المجمعة للتسهيلات الائتمانية', 26.5, b: true),
    _m(690, 318, 'والقروض والسلف وما تقدمه البنوك من صور التمويل الأخرى', 26.4, b: true),
    ..._hello(395, 440),
    ..._payer(-14, 477, label: 'اســــــــــــــم البنـــــــــــــك :', name: 'اسم البنك'),
    _t(1273, 681, 'تطبيقاً لحكم المادة (٥٧) من قانون ضريبة الدمغة الصادر بالقانون رقم (١١١) لسنة ١٩٨٠ وتعديلاته ولائحته التنفيذية،', 28.9),
    _t(1279, 740, 'نتشرف بأن نرفق بياناً بالرصيد المجمع للتسهيلات الائتمانية والقروض والسلف عن الفترة', 28.7),
    ..._quarter(364, 740, 'الأولى', 28.4),
    _t(300, 740, '/', 28.4),
    ..._quarter(281, 740, 'الثانية', 28.4),
    _t(1279, 800, '/', 28.4),
    ..._quarter(1259, 800, 'الثالثة', 28.4),
    _t(1188, 800, '/', 28.4),
    ..._quarter(1168, 800, 'الرابعة', 28.4),
    _t(1092, 800, 'وقيمة الضريبة المستحقة والمسددة عن الفترة المشار إليها .', 30.5),
    ..._payment(1104, 722, 843, 899, 900, const [102, 211, 285, 361], 876, dateX: 459),
    ..._th(1087, 1279, 956, 1080, const [(1019, 'بيـــــــــان')], 26.9),
    ..._th(835, 1018, 956, 1080, const [(1000, 'الرصيد'), (1049, 'جنيه')], 23.5),
    ..._th(586, 770, 956, 1080, const [(1000, 'الضريبة المستحقة'), (1049, 'جنيه')], 23.1),
    ..._th(341, 525, 956, 1080, const [(1000, 'الضريبة المسددة'), (1049, 'جنيه')], 23.1),
    FRect(99, 956, 184, 124, width: 1.8),
    _m(191, 969, 'إجمالي قيمة الرصيد', 19.4, b: true),
    _m(191, 994, 'المجمع عن الفترة', 19.4, b: true),
    _m(191, 1018, 'المبينة والفترات السابقة', 18.9, b: true),
    _m(191, 1054, 'جنيه', 25.2, b: true),
    for (final (t, s) in const [(1093.0, 'تسهيلات ائتمانية'), (1136.0, 'قــــــــــــروض'), (1178.0, 'ســــــــــــــــلف'), (1223.0, 'أي صور تمويل أخرى'), (1314.0, 'الإجمالـــــــــــــــــي')]) ..._th(1087, 1279, t, t + 36, [(t + 18, s)], 22.4),
    ..._rows(_c8, const [(1093, 'a', 'تسهيلات ائتمانية'), (1136, 'b', 'قروض'), (1178, 'c', 'سلف'), (1223, 'd', 'أي صور تمويل أخرى'), (1268, 'e', 'أي صور تمويل أخرى (صف ثان)'), (1314, 't', 'الإجمالي')], 36),
    ..._decl(1409, 1581, 1387, 1470, 1525,
      _t(1253, 1470, 'أقر أنا الموقع أدناه بأن البيانات الواردة بالإخطار مطابقة لحجم التعاملات خلال الربع سنة ومن واقع الدفاتر والمستندات', 27.1),
      _t(1265, 1525, 'المؤيدة لذلك، وقد تم إعدادها وفقاً لأحكام قانون ضريبة الدمغة وتعديلاته ولائحته التنفيذية.', 27.2),
    ),
    ..._signers(1625, 1665, 1720, dx: 5),
    ..._written(887, const [474, 605, 687, 749], 1797, 1781),
    ..._foot(),
  ],
], extra: const [_regNo, _fileNo, FInput(key: 'quarter', label: 'عن الفترة', kind: FKind.choice, options: _quarters, group: _gPeriod), _payDate, _docDate]);

// ---------------- 9 و10: الإعلانات ----------------

/// جدول ظهر 9 و10: 21 صفاً. [xs] حدود الأعمدة (يسار، يمين) من اليمين.
List<FE> _ads(FText t1, FText t2, List<(double, double)> xs, String fee, double hT, double y0, double dy, double h) => [
  t1,
  t2,
  ..._th(xs[0].$1, xs[0].$2, hT, hT + 32, [(hT + 16, 'اسم الجهة صاحبة الإعلان')], 16.4, width: 1.2),
  ..._th(xs[1].$1, xs[1].$2, hT, hT + 32, [(hT + 16, 'العنوان')], 16.4, width: 1.2),
  ..._th(xs[2].$1, xs[2].$2, hT, hT + 32, [(hT + 8.5, fee), (hT + 24, 'جنيه')], 13.6, width: 1.2),
  ..._th(xs[3].$1, xs[3].$2, hT, hT + 32, [(hT + 16, 'مدة الإعلان')], 16.4, width: 1.2),
  ..._th(xs[4].$1, xs[4].$2, hT, hT + 32, [(hT + 16, 'تاريخ النشر')], 16.4, width: 1.2),
  for (var i = 0; i < 21; i++)
    for (final (j, (k, n, kind)) in [('name', 'اسم الجهة صاحبة الإعلان', _x), ('address', 'العنوان', _x), ('fee', '$fee جنيه', _a), ('period', 'مدة الإعلان', _x), ('date', 'تاريخ النشر', FKind.date)].indexed)
      ..._box(xs[j].$1, xs[j].$2, y0 + dy * i, y0 + dy * i + h, 'r${i + 1}_$k', n, size: 13, kind: kind, group: 'الإعلان ${i + 1}', center: j > 1, limit: j == 2 ? 12 : null, width: 1, open: j > 1),
];

const _cAds = [150.0, 155.0, 1293.0, 963.2];
final formStamp9 = _def('9-ads-natural', 'إخطار عن الإعلانات التي تم عرضها أو إذاعتها أو نشرها (أشخاص طبيعيون)', 'نموذج رقم 9 / خ / دمغة', const ['20-1', '20-2'], [
  [
    ..._page(),
    ..._head(
      _t(366, 136, 'نموذج رقم ٩ / خ / دمغة', 26.1, b: true),
      ow: 160),
    _m(682, 231, 'إخطار عن الإعلانات التي تم عرضها', 32, b: true),
    _m(682, 275, 'أو إذاعتها أو نشرها والضريبة المستحقة', 33.3, b: true),
    _m(682, 320, 'والمسددة - أشخاص طبيعيين', 32.4, b: true),
    ..._hello(400, 442),
    ..._payer(-10, 462, label: 'اسم وكالة الإعلان :', name: 'اسم وكالة الإعلان', size: 24),
    _t(1286, 663, 'تطبيقاً لحكم المادة (٦١) من قانون ضريبة الدمغة الصادر بالقانون رقم (١١١) لسنة ١٩٨٠ وتعديلاته ولائحته التنفيذية،', 29.2),
    _t(1286, 724, 'نتشرف بأن نرفق بياناً بالإعلانات عن شهر', 30.5),
    ..._box(578, 796, 701, 746, 'month', 'عن شهر', group: _gPeriod, hint: 'مثل: يناير 2026'),
    _t(557, 724, 'وقيمة الضريبة المستحقة والمسددة عن', 30.5),
    _t(1290, 786, 'الفترة المشار إليها .', 30.5),
    ..._payment(1115, 730, 859, 915, 850, const [105, 237, 319, 381], 836, dateX: 465),
    ..._th(594, 1196, 1025, 1079, const [(1053, 'بيــــــــــــــــــــــــــــان')], 33.6),
    ..._th(195, 549, 1025, 1075, const [(1050, 'جنيـــــــــــــــــــــــه')], 29.1),
    FRect(594, 1102, 602, 54, width: 1.8),
    _m(886, 1127, 'أجور الإعلانات عن الفترة المشار إليها', 31.8),
    FRect(594, 1180, 602, 53, width: 1.8),
    _m(886, 1209, 'ضريبة الدمغة المستحقة', 31.3),
    FRect(594, 1263, 602, 54, width: 1.8),
    _m(886, 1291, 'ضريبة الدمغة المسددة', 31),
    ..._amt(195, 549, 1111, 1152, 'value', 'أجور الإعلانات عن الفترة المشار إليها', 'بيان الضريبة', size: 27),
    ..._amt(195, 549, 1190, 1231, 'due', 'ضريبة الدمغة المستحقة', 'بيان الضريبة', size: 27),
    ..._amt(195, 549, 1272, 1313, 'paid', 'ضريبة الدمغة المسددة', 'بيان الضريبة', size: 27),
    ..._decl(1377, 1550, 1355, 1438, 1493,
      _t(1262, 1438, 'أقر أنا الموقع أدناه بأن البيانات الواردة بالإخطار مطابقة لحجم التعاملات خلال شهرين من شهر الإعلان ومن واقع', 28.8),
      _t(1277, 1493, 'الدفاتر والمستندات المؤيدة لذلك، وقد تم إعدادها وفقاً لأحكام قانون ضريبة الدمغة وتعديلاته ولائحته التنفيذية.', 27.4),
    pl: 1116, pr: 1281),
    ..._signers(1598, 1640, 1693, dx: 9),
    ..._written(897, const [487, 619, 701, 763], 1797, 1781),
    ..._foot(),
  ],
  _ads(
    _m(708, 203, 'بيان بالإعلانات التي تم عرضها أو إذاعتها أو نشرها', 24.8, b: true),
    _m(713, 233, 'والضريبة المستحقة والمسددة من الأشخاص الطبيعيين', 24.8, b: true),
    const [(1019, 1272), (684, 996), (513, 658), (353, 498), (193, 338)], 'أجر الإعلان', 267, 305, 30.9, 23),
], crops: const {1: _cAds}, wide: const {1});

final formStamp10 = _def('10-ads-legal', 'إخطار عن الإعلانات التي تم عرضها أو إذاعتها أو نشرها (أشخاص اعتبارية)', 'نموذج رقم 10 / خ / دمغة', const ['21-1', '21-2'], [
  [
    ..._page(),
    ..._head(
      _t(365, 136, 'نموذج رقم ١٠ / خ / دمغة', 27.4, b: true),
      ow: 160),
    _m(685, 245, 'إخطار عن الإعلانات التي تم عرضها', 36.4, b: true),
    _m(685, 289, 'أو إذاعتها أو نشرها والضريبة المستحقة', 35.9, b: true),
    _m(685, 334, 'والمسددة - أشخاص اعتبارية', 34.6, b: true),
    ..._hello(398, 440),
    ..._payer(-14, 460, label: 'اسم الجهة صاحبة الإعلانات:', name: 'اسم الجهة صاحبة الإعلانات', size: 23.4, end: 1000),
    _t(1285, 660, 'تطبيقاً لحكم المادة (٦١) من قانون ضريبة الدمغة الصادر بالقانون رقم (١١١) لسنة ١٩٨٠ وتعديلاته ولائحته التنفيذية،', 29.1),
    _t(1285, 722, 'نتشرف بأن نرفق بياناً بالإعلانات عن شهر', 30.5),
    ..._box(583, 799, 696, 741, 'month', 'عن شهر', group: _gPeriod, hint: 'مثل: يناير 2026'),
    _t(561, 722, 'وقيمة الضريبة المستحقة والمسددة عن', 30.5),
    _t(1290, 783, 'الفترة المشار إليها .', 30.5),
    ..._payment(1117, 735, 880, 935, 874, const [112, 244, 326, 388], 858, dateX: 471),
    ..._th(585, 1187, 1019, 1072, const [(1046, 'بيــــــــــــــــــــــــــــان')], 33.6),
    ..._th(189, 542, 1019, 1068, const [(1044, 'جنيـــــــــــــــــــــــه')], 29.1),
    FRect(585, 1096, 602, 53, width: 1.8),
    _m(876, 1121, 'تكلفة الإعلانات عن الفترة المشار إليها', 31.8),
    FRect(585, 1174, 602, 53, width: 1.8),
    _m(876, 1202, 'ضريبة الدمغة المستحقة', 31.3),
    FRect(585, 1256, 602, 52, width: 1.8),
    _m(876, 1284, 'ضريبة الدمغة المسددة', 31),
    ..._amt(189, 543, 1105, 1146, 'value', 'تكلفة الإعلانات عن الفترة المشار إليها', 'بيان الضريبة', size: 27),
    ..._amt(189, 543, 1182, 1223, 'due', 'ضريبة الدمغة المستحقة', 'بيان الضريبة', size: 27),
    ..._amt(189, 543, 1265, 1306, 'paid', 'ضريبة الدمغة المسددة', 'بيان الضريبة', size: 27),
    ..._decl(1372, 1547, 1351, 1433, 1488,
      _t(1251, 1433, 'أقر أنا الموقع أدناه بأن البيانات الواردة بالإخطار مطابقة لحجم التعاملات خلال شهرين من شهر الإعلان ومن واقع', 28.6),
      _t(1265, 1488, 'الدفاتر والمستندات المؤيدة لذلك، وقد تم إعدادها وفقاً لأحكام قانون ضريبة الدمغة وتعديلاته ولائحته التنفيذية.', 27.3),
    ),
    ..._signers(1595, 1635, 1689),
    ..._written(887, const [479, 610, 692, 753], 1786, 1768),
    ..._foot(),
  ],
  _ads(
    _m(702, 188, 'بيان بالإعلانات التي تم عرضها أو إذاعتها أو نشرها', 25.4, b: true),
    _m(703, 218, 'والضريبة المستحقة والمسددة من الأشخاص الاعتبارية', 25.4, b: true),
    const [(1012, 1270), (672, 990), (498, 645), (335, 483), (174, 321)], 'تكلفة الإعلان', 256, 296, 31.4, 24),
], crops: const {1: _cAds}, wide: const {1});

// ---------------- 11 و12: النقل ----------------

const _c11 = [(822.0, 1005.0, 'count', 'العدد', _n), (582.0, 765.0, 'value', 'القيمة', _a), (352.0, 535.0, 'due', 'الضريبة المستحقة', _a), (115.0, 298.0, 'paid', 'الضريبة المسددة', _a)];

final formStamp11 = _def('11-travel', 'إخطار بالضريبة المستحقة على الاشتراكات وتصاريح السفر وتذاكر السفر', 'نموذج رقم 11 / خ / دمغة', const ['22-1'], [
  [
    ..._page(),
    ..._head(
      _t(422, 136, 'نموذج رقم ١١ / خ / دمغة', 27.5, b: true),
      cx: 290),
    _m(686, 243, 'إخطار', 30.6, b: true),
    _m(690, 288, 'بالضريبة المستحقة على الاشتراكات وتصاريح', 28.6, b: true),
    _m(690, 332, 'السفر وتذاكر سفر بالطائرات والقطارات والسفن', 27.5, b: true),
    ..._hello(395, 426),
    ..._payer(-11, 453),
    _t(1293, 644, 'تطبيقاً لحكم المادة (٧٠) من قانون ضريبة الدمغة الصادر بالقانون رقم (١١١) لسنة ١٩٨٠ وتعديلاته ولائحته', 31),
    _t(1293, 693, 'التنفيذية ، نتشرف بأن نرفق البيانات المتعلقة بنقل الأشخاص عن شهر', 30.4),
    ..._box(272, 522, 669, 713, 'month', 'عن شهر', group: _gPeriod, hint: 'مثل: يناير 2026'),
    _t(266, 693, 'وقيمة الضريبة', 31),
    _t(1293, 743, 'المستحقة والمسددة عن الفترة المشار إليها .', 29.4),
    ..._payment(1113, 732, 779, 835, 835, const [115, 246, 328, 390], 819, dateX: 468),
    _m(1192, 962, 'بيـــــــــــان', 30, b: true),
    ..._th(822, 1005, 895, 1025, const [(962, 'عـــــــــــدد')], 28, width: 4),
    ..._th(582, 765, 895, 1025, const [(918, 'القيمة'), (1003, 'جنيه')], 26.9, width: 4),
    ..._th(352, 535, 895, 1025, const [(918, 'الضريبة'), (946, 'المستحقة'), (1003, 'جنيه')], 26.9, width: 4),
    ..._th(116, 299, 895, 1025, const [(918, 'الضريبة'), (946, 'المسددة'), (1003, 'جنيه')], 26.9, width: 4),
    for (final (c, s) in const [(1056.0, 'الاشتراكات'), (1100.0, 'تصاريح السفر'), (1142.0, 'تذاكر سفر بالسفن'), (1183.0, 'تذاكر سفر بالطائرات'), (1225.0, 'تذاكر عربات النوم'), (1266.0, 'تذاكر درجة أولى وثانية ممتازة'), (1308.0, 'أخرى'), (1392.0, 'الإجمالـــــــــــــي')]) _t(1289, c, s, 23.4, b: true),
    ..._rows(_c11, const [(1033, 'a', 'الاشتراكات'), (1076, 'b', 'تصاريح السفر'), (1119, 'c', 'تذاكر سفر بالسفن'), (1162, 'd', 'تذاكر سفر بالطائرات'), (1205, 'e', 'تذاكر عربات النوم'), (1247, 'f', 'تذاكر درجة أولى وثانية ممتازة'), (1290, 'g', 'أخرى'), (1335, 'h', 'أخرى (صف ثان)'), (1381, 't', 'الإجمالي')], 36),
    ..._decl(1445, 1617, 1423, 1506, 1561,
      _t(1253, 1506, 'أقر أنا الموقع أدناه بأن البيانات الواردة بالإخطار مطابقة لحجم التعاملات خلال الشهر ومن واقع الدفاتر والمستندات', 28),
      _t(1265, 1561, 'المؤيدة لذلك، وقد تم إعدادها وفقاً لأحكام قانون ضريبة الدمغة وتعديلاته ولائحته التنفيذية.', 27.2),
    ),
    ..._signers(1636, 1676, 1730, dx: 2),
    ..._written(889, const [480, 612, 694, 756], 1799, 1783),
    ..._foot(),
  ],
]);

const _c12 = [(864.0, 1034.0, 'docs', 'عدد الوثائق', _n), (674.0, 844.0, 'papers', 'عدد الأوراق', _n), (484.0, 655.0, 'value', 'قيمة أجر النقل', _a), (294.0, 465.0, 'due', 'الضريبة المستحقة', _a), (104.0, 275.0, 'paid', 'الضريبة المسددة', _a)];

final formStamp12 = _def('12-freight', 'إخطار بالضريبة المستحقة على وثائق وأوراق الشحن وتذاكر نقل البضائع والمنقولات', 'نموذج رقم 12 / خ / دمغة', const ['23-1'], [
  [
    ..._page(),
    ..._head(
      _t(366, 138, 'نموذج رقم ١٢ / خ / دمغة', 26.2, b: true),
      ),
    _m(685, 273, 'إخطار بالضريبة المستحقة على وثائق وأوراق الشحن', 31.2, b: true),
    _m(688, 323, 'وتذاكر نقل البضائع والمنقولات', 31.5, b: true),
    ..._hello(384, 408),
    ..._payer(-6, 432),
    _t(1283, 619, 'تطبيقاً لحكم المادة (٧٠) من قانون ضريبة الدمغة الصادر بالقانون رقم (١١١) لسنة ١٩٨٠ وتعديلاته ولائحته', 31),
    _t(1290, 680, 'التنفيذية ، نتشرف بأن نرفق البيانات المتعلقة بنقل البضائع عن شهر', 30.9),
    ..._box(341, 529, 656, 701, 'month', 'عن شهر', group: _gPeriod, hint: 'مثل: يناير 2026'),
    _t(321, 680, 'والضريبة المستحقة', 30.7),
    _t(1290, 741, 'والمسددة عن الفترة المشار إليها .', 30),
    ..._payment(1117, 736, 770, 826, 826, const [105, 236, 318, 380], 810, dateX: 454),
    ..._th(1055, 1287, 887, 998, const [(945, 'بيـــــــــــان')], 32.5, width: 1),
    ..._th(866, 1032, 887, 998, const [(944, 'عدد الوثائق')], 24, width: 1),
    ..._th(676, 843, 887, 998, const [(944, 'عدد الأوراق')], 24, width: 1),
    ..._th(487, 653, 887, 998, const [(909, 'قيمة'), (945, 'أجر النقل'), (980, 'جنيه')], 24.6, width: 1),
    ..._th(297, 463, 887, 998, const [(909, 'الضريبة'), (945, 'المستحقة'), (980, 'جنيه')], 24.6, width: 1),
    ..._th(106, 273, 887, 998, const [(909, 'الضريبة'), (945, 'المسددة'), (980, 'جنيه')], 24.6, width: 1),
    for (final (c, s) in const [(1032.0, 'وثائق الشحن البحري'), (1071.0, 'وثائق نقل البضائع برياً'), (1110.0, 'وثائق نقل البضائع جوياً'), (1149.0, 'وثائق نقل البضائع -'), (1188.0, 'ملاحة بحرية داخلية'), (1226.0, 'تذاكر نقل الأمتعة'), (1265.0, 'تذاكر نقل المنقولات'), (1304.0, 'أخرى')]) _t(1287, c, s, 23.4, b: true),
    ..._rows(_c12, const [(1008, 'a', 'وثائق الشحن البحري'), (1048, 'b', 'وثائق نقل البضائع برياً'), (1088, 'c', 'وثائق نقل البضائع جوياً'), (1164, 'd', 'وثائق نقل البضائع: ملاحة بحرية داخلية'), (1202, 'e', 'تذاكر نقل الأمتعة'), (1241, 'f', 'تذاكر نقل المنقولات'), (1279, 'g', 'أخرى'), (1318, 'h', 'أخرى (صف ثان)'), (1356, 'i', 'أخرى (صف ثالث)'), (1395, 'j', 'أخرى (صف رابع)')], 35),
    ..._decl(1466, 1637, 1444, 1527, 1581,
      _t(1251, 1527, 'أقر أنا الموقع أدناه بأن البيانات الواردة بالإخطار مطابقة لحجم التعاملات خلال الشهر ومن واقع الدفاتر والمستندات', 28),
      _t(1265, 1581, 'المؤيدة لذلك، وقد تم إعدادها وفقاً لأحكام قانون ضريبة الدمغة وتعديلاته ولائحته التنفيذية.', 27.2),
    ),
    ..._signers(1660, 1700, 1755, dl: -8, dy: -24),
    ..._written(890, const [482, 614, 696, 758], 1801, 1786),
    ..._foot(),
  ],
]);

// ---------------- 13: المراهنات واليانصيب ----------------

const _c13 = [(650.0, 850.0, 'value', 'القيمة', _a), (377.0, 643.0, 'due', 'الضريبة المستحقة', _a), (104.0, 370.0, 'paid', 'الضريبة المسددة', _a)];

/// جدول ظهر 13: رؤوس الأعمدة، والصفوف المتساوية بنسبتها المطبوعة، ثم الإجمالي. [cols] (يسار، يمين، مفتاح، اسم، نوع، سطور الرأس).
List<FE> _lots(FText title, List<(double, double, String, String, FKind, List<(double, String)>)> cols, String p, String rate, int n, double dy, double h, double yT, FText? note, String group) => [
  title,
  for (final (l, r, _, _, _, head) in cols) ..._th(l, r, 140, 248, head, 24),
  for (var i = 0; i < n; i++)
    for (final (j, (l, r, k, name, kind, _)) in cols.indexed)
      if (k == 'rate') ...[
        FRect(l, 263 + dy * i, r - l, h, width: 1.4, openTop: true),
        _m((l + r) / 2, 263 + dy * i + h / 2, rate, 24, b: true),
      ] else
        ..._amt(l, r, 263 + dy * i, 263 + dy * i + h, '$p${i + 1}_$k', name, '$group ${i + 1}', size: 24, kind: kind, open: j > 0),
  FRect(cols.first.$1, yT, cols.first.$2 - cols.first.$1, 42, width: 1.8),
  _t(cols.first.$2 - 20, yT + 20, 'الإجمالي', 24, b: true),
  for (final (l, r, k, name, kind, _) in cols.skip(1))
    if (k == 'rate' || kind == _x) FRect(l, yT, r - l, 42, width: 1.4, openTop: true) else ..._amt(l, r, yT, yT + 42, '${p}T_$k', name, '$group: الإجمالي', size: 24, kind: kind),
  ?note,
];

const _cLots = [0.0, -18.0, 2000.0, 1396.0];
const _hDue = [(178.0, 'الضريبة المستحقة'), (212.0, 'جنيه')], _hPaid = [(178.0, 'الضريبة المسددة'), (212.0, 'جنيه')];

final formStamp13 = _def('13-lottery', 'إخطار بالضريبة المستحقة على المراهنات واليانصيب والمسابقات والأنصبة والمزايا', 'نموذج رقم 13 / خ / دمغة', const ['24-1', '24-2', '24-3', '24-4'], [
  [
    ..._page(),
    ..._head(
      _t(366, 136, 'نموذج رقم ١٣ / خ / دمغة', 21.1, b: true),
      cx: 260),
    _m(686, 232, 'إخطار', 34.2, b: true),
    _m(690, 281, 'بالضريبة المستحقة على المراهنات', 31.7, b: true),
    _m(690, 330, 'واليانصيب والمسابقات والأنصبة والمزايا', 30.8, b: true),
    ..._hello(415, 460),
    ..._payer(-11, 499),
    _t(1278, 703, 'تطبيقاً لحكم المادة (٧٤) من قانون ضريبة الدمغة الصادر بالقانون رقم (١١١) لسنة ١٩٨٠ وتعديلاته ولائحته التنفيذية ،', 28.6),
    _t(1292, 757, 'نتشرف بأن نرفق بياناً بأرباح المراهنات / اليانصيب / المسابقات / الأنصبة والمزايا خلال فترة سبعة أيام من تاريخ انتهاء', 28.3),
    _t(1292, 809, 'إجراء المراهنة أو السحب أو المسابقة والضريبة المستحقة والمسددة خلال الفترة المشار إليها .', 27.1),
    ..._payment(1116, 735, 874, 938, 877, const [115, 225, 297, 374], 852, dateX: 471),
    _t(1291, 1045, '( ضع علامة', 30),
    const FMark(1118, 1030, 30, key: 'tick', option: '1', square: true, width: 0),
    _t(1108, 1045, 'أمام كل من )', 29.5),
    for (final (x, xb, s) in const [(959.0, 796.0, 'المراهنات'), (745.0, 587.0, 'اليانصيب'), (549.0, 378.0, 'المسابقات'), (331.0, 104.0, 'الأنصبة والمزايا')]) ...[
      _t(x, 1045, s, 30),
      FMark(xb, 1027, 34, key: 'kinds', option: s, square: true, width: 1.6),
    ],
    ..._th(857, 1289, 1090, 1173, const [(1132, 'بيـــــــــــــــــــــــــــــــــــــــــــــــــان')], 26.9),
    ..._th(650, 850, 1090, 1173, const [(1114, 'القيمة'), (1151, 'جنيه')], 24.2, open: true),
    ..._th(377, 643, 1090, 1173, const [(1114, 'الضريبة المستحقة'), (1152, 'جنيه')], 24.2, open: true),
    ..._th(104, 370, 1090, 1173, const [(1112, 'الضريبة المسددة'), (1154, 'جنيه')], 24.2, open: true),
    for (final (y, s) in const [(1185.0, 'المبالغ المعدة للأداء للمراهنين'), (1242.0, 'المبالغ المعدة للأداء لليانصيب'), (1300.0, 'المسابقات'), (1358.0, 'الأنصبة والمزايا')]) ...[
      FRect(857, y, 432, 45, width: 1.8),
      _t(1275, y + 24, s, 28.8),
    ],
    ..._rows(_c13, const [(1185, 'a', 'المبالغ المعدة للأداء للمراهنين'), (1242, 'b', 'المبالغ المعدة للأداء لليانصيب'), (1300, 'c', 'المسابقات'), (1358, 'd', 'الأنصبة والمزايا')], 45, size: 26),
    ..._decl(1455, 1597, 1433, 1514, 1558,
      _t(1253, 1514, 'أقر أنا الموقع أدناه بأن البيانات الواردة بالإخطار مطابقة لحجم التعاملات خلال الفترة ومن واقع الدفاتر والمستندات', 28.1),
      _t(1267, 1558, 'المؤيدة لذلك، وقد تم إعدادها وفقاً لأحكام قانون ضريبة الدمغة ولائحته التنفيذية.', 27.1),
    ),
    ..._signers(1627, 1672, 1727, dx: 5),
    ..._written(894, const [502, 612, 684, 761], 1800, 1786),
    ..._foot(),
  ],
  _lots(_m(997, 90, '(أ) اليانصيب والمراهنات', 34, b: true), const [
    (1538, 1902, 'name', 'اسم الجهة / الأفراد المنظمين', _x, [(195, 'اسم الجهة / الأفراد المنظمين')]),
    (1331, 1522, 'value', 'قيمة المبالغ المعدة للأداء', _a, [(161, 'قيمة المبالغ'), (195, 'المعدة للأداء'), (229, 'جنيه')]),
    (1127, 1318, 'pool', 'حصيلة المراهنات', _a, [(178, 'حصيلة المراهنات'), (212, 'جنيه')]),
    (921, 1113, 'winNo', 'رقم النمرة الرابحة', _x, [(178, 'رقم النمرة'), (212, 'الرابحة')]),
    (713, 904, 'win', 'الربح الخاص بالنمرة', _a, [(174, '~الربح الخاص بالنمرة'), (214, 'جنيه')]),
    (506, 697, 'rate', '', _x, [(178, 'نسبة'), (212, 'الضريبة *')]),
    (299, 491, 'due', 'الضريبة المستحقة', _a, _hDue),
    (90, 282, 'paid', 'الضريبة المسددة', _a, _hPaid),
  ], 'l', '٦٠ ٪', 16, 56.25, 41, 1163,
    _t(1894, 1247, '* تخفض الضريبة إلى النصف إذا وقع المبلغ في نصيب الجهة المصدرة لليانصيب .', 25, b: true),
    'اليانصيب والمراهنات'),
  _lots(_m(997, 90, '(ب) المسابقات', 34, b: true), const [
    (1289, 1902, 'name', 'اسم الجهة / الأفراد المنظمين للمسابقة', _x, [(195, 'اسم الجهة / الأفراد المنظمين للمسابقة')]),
    (997, 1260, 'value', 'قيمة المبالغ / الجوائز المعدة للأداء (نقداً / عيناً)', _a, [(161, 'قيمة المبالغ/الجوائز'), (195, 'المعدة للأداء'), (229, '(نقداً / عيناً)')]),
    (701, 963, 'rate', '', _x, [(178, 'نسبة'), (212, 'الضريبة *')]),
    (407, 669, 'due', 'الضريبة المستحقة', _a, _hDue),
    (113, 375, 'paid', 'الضريبة المسددة', _a, _hPaid),
  ], 'm', '٢٠ ٪', 15, 56.25, 41, 1106,
    _t(1899, 1203, '* تخفض الضريبة إلى النصف إذا وقع المبلغ أو الجائزة في نصيب الجهة المنظمة للمسابقة .', 25.2, b: true),
    'المسابقات'),
  _lots(
    _m(1000, 90, '(ج) الأنصبة والمزايا التي يربحها أصحاب السندات / المؤمن لهم / المدخرون', 39.7, b: true),
    const [
    (1538, 1902, 'name', 'اسم الجهة المنظمة للسحب أو الاختيار بالقرعة', _x, [(172, 'اسم الجهة المنظمة للسحب'), (216, 'أو الاختيار بالقرعة')]),
    (1331, 1522, 'drawNo', 'رقم السحب', _x, [(195, 'رقم السحب')]),
    (1127, 1318, 'nature', 'طبيعة السحب', _x, [(195, 'طبيعة السحب')]),
    (921, 1113, 'prize', 'قيمة الجوائز بالعملات المختلفة', _x, [(163, 'قيمة الجوائز'), (195, 'بالعملات المختلفة'), (227, 'دولار/ يورو/أخرى')]),
    (713, 904, 'egp', 'المعادل بالجنيه المصري', _a, [(172, 'المعادل بالجنيه'), (218, 'المصري')]),
    (506, 697, 'rate', '', _x, [(178, 'نسبة'), (212, 'الضريبة')]),
    (299, 491, 'due', 'الضريبة المستحقة', _a, _hDue),
    (90, 282, 'paid', 'الضريبة المسددة', _a, _hPaid),
  ], 's', '١٥ ٪', 16, 59.7, 43, 1226, null, 'الأنصبة والمزايا'),
], crops: const {1: _cLots, 2: _cLots, 3: _cLots}, wide: const {1, 2, 3}, extra: const [_regNo, _fileNo, _payDate, FInput(key: 'kinds', label: 'نوع النشاط', kind: FKind.multi, options: ['المراهنات', 'اليانصيب', 'المسابقات', 'الأنصبة والمزايا'], group: _gPeriod), _docDate]);

// ---------------- 14: المياه والغاز والكهرباء ----------------

const _c14 = [(1003.0, 1222.0, 'current', 'عدد عمليات التوريد القائمة', _n), (726.0, 945.0, 'fresh', 'عدد عمليات التوريد المستجدة خلال الفترة', _n), (451.0, 670.0, 'due', 'الضريبة المستحقة', _a), (167.0, 386.0, 'paid', 'الضريبة المسددة', _a)];

final formStamp14 = _def('14-utilities', 'إخطار بالضريبة المستحقة على عمليات توريد المياه / الغاز / الكهرباء', 'نموذج رقم 14 / خ / دمغة', const ['25-1'], [
  [
    ..._page(),
    ..._head(
      _t(410, 136, 'نموذج رقم ١٤ / خ / دمغة', 26.7, b: true),
      cx: 278),
    _m(685, 266, 'إخطار بالضريبة المستحقة على عمليات', 31.7, b: true),
    _m(685, 315, 'توريد المياه/الغاز/الكهرباء', 32, b: true),
    ..._hello(415, 460),
    ..._payer(-11, 499),
    _t(1291, 693, 'تطبيقاً لحكم المادة (٩٦) بند [أ] من قانون ضريبة الدمغة الصادر بالقانون رقم (١١١) لسنة ١٩٨٠ وتعديلاته ولائحته', 30),
    _t(1291, 753, 'التنفيذية ، نتشرف بأن نرفق بياناً عن عمليات التوريد عن شهر', 31),
    ..._box(290, 551, 737, 782, 'month', 'عن شهر', group: _gPeriod, hint: 'مثل: يناير 2026'),
    _t(265, 753, 'وقيمة الضريبة', 31),
    _t(1291, 814, 'المستحقة والمسددة عن الفترة المشار إليها .', 30.3),
    ..._payment(1115, 734, 858, 915, 857, const [119, 250, 332, 394], 841, dateX: 470),
    _t(1116, 996, '(ضع علامة', 31.1, b: true),
    const FMark(938, 981, 32, key: 'tick', option: '1', square: true, width: 0),
    _t(923, 996, 'أمام كل من)', 28.2, b: true),
    for (final (x, xb, s) in const [(743.0, 568.0, 'المياه'), (527.0, 380.0, 'الغاز'), (349.0, 166.0, 'الكهرباء')]) ...[
      _t(x, 996, s, 26, b: true),
      FMark(xb, 978, 72, h: 34, key: 'utilities', option: s, square: true, width: 2.4),
    ],
    ..._th(1003, 1222, 1036, 1159, const [(1080, 'عدد عمليات'), (1116, 'التوريد القائمة')], 23.5),
    ..._th(726, 945, 1036, 1159, const [(1080, 'عدد عمليات التوريد'), (1116, 'المستجدة خلال الفترة')], 22.8),
    ..._th(451, 670, 1036, 1159, const [(1082, 'الضريبة المستحقة'), (1130, 'جنيه')], 25.8),
    ..._th(167, 386, 1036, 1159, const [(1082, 'الضريبة المسددة'), (1130, 'جنيه')], 25.8),
    ..._rows(_c14, const [(1172, 'a', 'الصف الأول'), (1215, 'b', 'الصف الثاني'), (1257, 'c', 'الصف الثالث'), (1300, 'd', 'الصف الرابع'), (1342, 'e', 'الصف الخامس')], 36),
    ..._decl(1422, 1594, 1399, 1483, 1537,
      _t(1247, 1483, 'أقر أنا الموقع أدناه بأن البيانات الواردة بالإخطار مطابقة لحجم التعاملات خلال الشهر ومن واقع الدفاتر والمستندات', 27.9),
      _t(1260, 1537, 'المؤيدة لذلك، وقد تم إعدادها وفقاً لأحكام قانون ضريبة الدمغة وتعديلاته ولائحته التنفيذية.', 27.2),
    pl: 1100, pr: 1265),
    ..._signers(1618, 1658, 1713, dx: 2),
    ..._written(886, const [480, 611, 693, 755], 1788, 1772),
    ..._foot(),
  ],
], extra: const [_regNo, _fileNo, _payDate, FInput(key: 'utilities', label: 'نوع التوريد', kind: FKind.multi, options: ['المياه', 'الغاز', 'الكهرباء'], group: _gPeriod), _docDate]);

// ---------------- 15 و15 مكرر و15 مكرر أ: النسخة الجديدة ----------------

const _c15 = [0.0, 0.0, 1445.0, 1870.0];
const _cols15 = [(895.0, 1125.0, 'qty', 'كمية الاستهلاك خلال الفترة', _n), (604.0, 835.0, 'due', 'الضريبة المستحقة', _a), (316.0, 547.0, 'paid', 'الضريبة المسددة', _a)];

/// صفحة نماذج 15: [no] رقم النموذج، و[titles] عنوانه، و[line] سطر البيان حتى «عن شهر»، و[body] ما تحت السداد.
List<FE> _gas(FText no, double cx, List<FText> titles, List<FE> line, List<FE> body) => [
  const FTint(75, 101, 1293, 1742, width: 2.4),
  const FRect(75, 101, 1293, 279, width: 2.4),
  _m(1186, 128, 'وزارة المالية', 30, b: true),
  const FLineE(1239, 147, 1134, 147, width: 1.5),
  _m(1186, 164, 'مصلحة الضرائب المصرية', 30, b: true),
  no,
  FEmblem(cx - 77, 160, 155),
  ...titles,
  _t(1358, 427, 'السيد الأستاذ / رئيس المأمورية', 32.2, b: true),
  _m(725, 472, 'تحية طيبة وبعد ،،،', 26.9, b: true),
  _t(1355, 522, 'مأمورية الضرائب :', 28.7, b: true),
  ..._box(107, 1137, 497, 544, 'office', 'المأمورية', src: FSrc.office, group: gTaxpayerN, width: 2.6),
  _t(1351, 584, 'اســــــــــــم الممــــــــــــول :', 26.4),
  ..._box(107, 1137, 558, 606, 'taxpayer', 'اسم الممول', src: FSrc.taxpayer, group: gTaxpayerN, width: 2.6),
  _t(1355, 648, 'رقم التسجيل الضريبي:', 23, b: true),
  ..._box(107, 1136, 626, 673, 'regNo', 'رقم التسجيل الضريبي', kind: FKind.regNo, src: FSrc.regNo, group: gTaxpayerN, width: 2.6),
  _t(1353, 703, 'عنوان المركز الرئيسي :', 27.9),
  ..._box(103, 1123, 685, 731, 'address', 'عنوان المركز الرئيسي', src: FSrc.address, group: gTaxpayerN, width: 2.6),
  _t(1358, 771, 'تطبيقاً لحكم المادة (٩٦) من قانون ضريبة الدمغة الصادر بالقانون رقم (١١١) لسنة ١٩٨٠ وتعديلاته ولائحته التنفيذية', 27.3),
  ...line,
  ..._box(510, 713, 806, 852, 'month', 'عن شهر', group: _gPeriod, hint: 'مثل: يناير 2026', width: 1.2),
  _t(488, 828, 'وقيمة الضريبة المستحقة والمسددة', 27.8),
  _t(1358, 882, 'عن الفترة المشار إليها .', 31.8),
  _t(1057, 884, 'مستند سداد رقم :', 15.7, b: true),
  ..._box(612, 928, 869, 906, 'chequeNo', 'مستند سداد رقم', group: _gPay),
  _t(1068, 933, 'نقداً   بمبلغ', 25.9),
  ..._box(612, 928, 916, 953, 'cash', 'نقداً بمبلغ', kind: FKind.amount, group: _gPay, limit: 12),
  _t(393, 889, 'بتاريخ', 24.5),
  ..._date(const [120, 206, 274, 325], 876, 913, 862, 'payDate'),
  ...body,
  FTint(75, 1325, 1293, 177, width: 1.8),
  FPill(1171, 1302, 175, 43, 'إقـــــــــــــــــــرار', size: 28, width: 1.8, round: true),
  _t(1326, 1388, 'أقر أنا الموقع أدناه بأن البيانات الواردة بالإخطار مطابقة لحجم التعاملات خلال الشهر ومن واقع الدفاتر والمستندات', 29.4),
  _t(1340, 1444, 'المؤيدة لذلك، وقد تم إعدادها وفقاً لأحكام قانون ضريبة الدمغة وتعديلاته ولائحته التنفيذية.', 28.6),
  _t(1321, 1543, 'الإدارة المالية للشخص الاعتباري :', 30.2, b: true),
  _t(554, 1543, 'المدير العام / رئيس مجلس الإدارة :', 29.3, b: true),
  for (final (rx, k, n) in const [(1222.0, 'finName', 'اسم مسئول الإدارة المالية'), (451.0, 'gmName', 'اسم المدير العام / رئيس مجلس الإدارة')]) ...[
    _t(rx + 127, 1610, 'الاســــــــــــم :', 30),
    ..._box(rx - 333, rx, 1584, 1630, k, n, group: _gSign),
    _t(rx + 129, 1662, 'التوقيـــــــــع :', 28.8),
    ..._box(rx - 333, rx, 1640, 1686, '', ''),
  ],
  _t(928, 1750, 'تحريراً في', 26),
  ..._date(const [504, 641, 728, 793], 1727, 1772, 1709, 'docDate'),
  ..._foot(l: 75, r: 1368, t: 1797, b: 1843),
];

List<FE> _gasHead(String a) => [
  ..._th(895, 1125, 1017, 1144, [(1050, a), (1110, 'خلال الفترة')], 24),
  ..._th(604, 835, 1017, 1144, const [(1050, 'الضــــــــــريبة المســـــــــتحقة'), (1098, 'جنيــــــــــــــه')], 22),
  ..._th(316, 547, 1017, 1144, const [(1050, 'الضــــــــريبة المســــــــددة'), (1098, 'جنيــــــــــــــــه')], 22),
];

/// صفوف 15 و15 مكرر: الصناعي وغير الصناعي ثم الإجمالي (بلا كمية كما في الأصل).
List<FE> _gasRows() => [
  _t(1355, 1175, 'كمية الاستهلاك في الأغراض الصناعية', 15.3, b: true),
  _t(1355, 1221, 'كمية الاستهلاك في الأغراض الغير صناعية', 14, b: true),
  _t(1308, 1261, 'الإجمالـــــي', 26.4, b: true),
  ..._rows(_cols15, const [(1157, 'a', 'كمية الاستهلاك في الأغراض الصناعية'), (1203, 'b', 'كمية الاستهلاك في الأغراض الغير صناعية')], 38, size: 22),
  ..._rows([_cols15[1], _cols15[2]], const [(1248, 't', 'الإجمالي')], 37, size: 22),
];

const _x15 = [_payDate, _docDate];

final formStamp15 = _def('15-electricity', 'إخطار بالضريبة المستحقة على الجهات الموردة أو المنتجة للكهرباء / البوتاجاز', 'نموذج رقم 15 / خ / دمغة', const ['26-1'], [
  _gas(
    _t(417, 134, 'نموذج رقم ١٥ / خ / دمغة', 24.2, b: true),
    297, [
      _m(740, 256, 'إخطار بالضريبة المستحقة على الجهات الموردة', 33.7, b: true),
      _m(738, 311, 'أو المنتجة للكهرباء / البوتاجاز', 35.3, b: true),
    ], [
      _t(1358, 828, 'نتشرف بأن نرفق بياناً بكميات الإنتاج أو التوريد عن شهر', 31.8),
    ], [
      _t(1357, 984, 'نوع المرفق - الكهرباء/ البوتاجاز :', 16.4, b: true),
      ..._box(107, 1134, 961, 1005, 'utility', 'نوع المرفق', kind: FKind.choice, options: const ['الكهرباء', 'البوتاجاز'], group: _gPeriod, width: 2.6),
      ..._gasHead('كمية الاستهلاك'),
      ..._gasRows(),
    ]),
], crop: _c15, extra: _x15);

final formStamp15b = _def('15b-gas', 'إخطار بالضريبة المستحقة عن كمية استهلاك الغاز', 'نموذج رقم 15 مكرر / خ / دمغة', const ['27-1'], [
  _gas(
    _t(473, 134, 'نموذج رقم ١٥ مكرر / خ / دمغة', 24.7, b: true),
    300, [
      _m(739, 256, 'إخطار بالضريبة المستحقة عن كمية استهلاك الغاز', 35.4, b: true),
    ], [
      _t(1358, 828, 'نتشرف بأن نرفق بياناً بكميات الإنتاج أو التوريد عن شهر', 31.8),
    ], [
      ..._gasHead('كمية الاستهلاك'),
      ..._gasRows(),
    ]),
], crop: _c15, extra: _x15);

final formStamp15c = _def('15c-gas-industrial', 'إخطار بالضريبة المستحقة عن استهلاك الغاز في الأغراض الصناعية (أشخاص اعتبارية)', 'نموذج رقم 15 مكرر أ / خ / دمغة', const ['28-1'], [
  _gas(
    _t(480, 134, 'نموذج رقم ١٥ مكرر أ / خ / دمغة', 24.8, b: true),
    190, [
      _m(740, 256, 'إخطار بالضريبة المستحقة عن استهلاك الغاز في الأغراض الصناعية', 35.1, b: true),
      _m(740, 311, '( أشخاص اعتبارية )', 34.5, b: true),
    ], [
      _t(1358, 828, 'نتشرف بأن نرفق بياناً بكميات الاستهلاك', 31.8),
      _t(825, 828, 'عن شهر', 30),
    ], [
      ..._gasHead('كمية استهلاك الغاز'),
      ..._rows(const [(895, 1125, 'qty', 'كمية استهلاك الغاز خلال الفترة', _n), (604, 835, 'due', 'الضريبة المستحقة', _a), (316, 547, 'paid', 'الضريبة المسددة', _a)], const [(1157, 'a', 'استهلاك الغاز')], 38, size: 22),
    ]),
], crop: _c15, extra: _x15);

// ---------------- 16: التليفون ----------------

const _c16 = [(730.0, 896.0, 'current', 'عدد الاشتراكات القائمة فعلاً', _n), (531.0, 696.0, 'fresh', 'عدد الاشتراكات المستجدة', _n), (327.0, 493.0, 'due', 'الضريبة المستحقة', _a), (122.0, 288.0, 'paid', 'الضريبة المسددة', _a)];
const _rows16 = [(1016.0, 'a', '١- التليفون الأرضي'), (1069.0, 'b', '٢- التليفون المحمول'), (1121.0, 'c', '- بنظام الفاتورة الشهرية'), (1174.0, 'd', '- بنظام الكارت المدفوع مقدماً'), (1227.0, 'e', '- أي أنظمة أخرى'), (1280.0, 'f', ''), (1332.0, 'g', ''), (1385.0, 't', 'الإجمالي')];

final formStamp16 = _def('16-telephone', 'إخطار بالضريبة المستحقة على اشتراكات التليفون الأرضي والمحمول', 'نموذج رقم 16 / خ / دمغة', const ['29-1'], [
  [
    ..._page(),
    ..._head(
      _t(416, 138, 'نموذج رقم ١٦ / خ / دمغة', 23.4, b: true),
      cx: 262, ow: 160),
    _m(690, 250, 'إخطار بالضريبة المستحقة', 40.8, b: true),
    _m(690, 310, 'على اشتراكات التليفون الأرضي والمحمول', 40.4, b: true),
    _t(1284, 401, 'السيد الأستاذ / رئيس المأمورية', 31.1, b: true),
    _m(766, 450, 'تحية طيبة وبعد ،،،', 30, b: true),
    ..._payer(-12, 479),
    _t(1275, 667, 'تطبيقاً لحكم المادة (٩٩) من قانون ضريبة الدمغة الصادر بالقانون رقم (١١١) لسنة ١٩٨٠ وتعديلاته ولائحته التنفيذية،', 28),
    _t(1280, 717, 'نتشرف بأن نرفق بياناً بالاشتراكات المحصلة عن شهر', 30.5),
    ..._box(364, 670, 703, 744, 'month', 'عن شهر', group: _gPeriod, hint: 'مثل: يناير 2026'),
    _t(342, 717, 'وقيمـــــــــــة الضـــــــــــريبة', 27.7),
    _t(1285, 768, 'المستحقة والمسددة عن الفترة المشار إليها .', 30.2),
    _t(1281, 825, 'بالشـــــــــــيك رقــــــــــم :', 26.4),
    ..._box(779, 1084, 802, 843, 'chequeNo', 'رقم الشيك', group: _gPay),
    _t(1287, 879, 'نقـــــــــــــــداً بمبلـــــــــــــــغ :', 26.4),
    ..._box(779, 1084, 854, 895, 'cash', 'نقداً بمبلغ', kind: FKind.amount, group: _gPay, limit: 12),
    _t(576, 843, 'بتاريـــــــــــــــــــــــــــــخ :', 26.4),
    ..._date(const [134, 265, 347, 409], 817, 862, 802, 'payDate'),
    ..._th(921, 1266, 923, 1008, const [(958, 'نوع الاشتراك')], 25.8, width: 1.6),
    ..._th(730, 896, 923, 1008, const [(944, 'عدد الاشتراكات'), (980, 'القائمة فعلاً')], 23.5, width: 1.6),
    ..._th(531, 696, 923, 1008, const [(941, 'عدد الاشتراكات'), (982, 'المستجدة')], 23.5, width: 1.6),
    ..._th(327, 493, 923, 1008, const [(943, 'الضريبة المستحقة'), (989, 'جنيه')], 22, width: 1.6),
    ..._th(122, 288, 923, 1008, const [(944, 'الضريبة المسددة'), (989, 'جنيه')], 22, width: 1.6),
    for (final (y, p, s) in _rows16) ...[
      FRect(921, y, 345, 41, width: 1.4, openTop: true),
      if (s.isNotEmpty) _t(s.startsWith('-') ? 1224 : 1251, y + 21, s, 25.9),
      if (s.isEmpty) ...[
        FField('${p}_item', 'نظام اشتراك آخر', 1246, nTop(y + 18, 24), 304, size: 24, group: 'نظام آخر${p == 'g' ? ' (صف ثان)' : ''}', own: true),
        FDots(1244, 943, y + 24, step: 4.2, r: 0.9),
      ],
    ],
    ..._rows(_c16, const [(1016, 'a', 'التليفون الأرضي'), (1069, 'b', 'التليفون المحمول'), (1121, 'c', 'بنظام الفاتورة الشهرية'), (1174, 'd', 'بنظام الكارت المدفوع مقدماً'), (1227, 'e', 'أي أنظمة أخرى'), (1280, 'f', 'نظام آخر'), (1332, 'g', 'نظام آخر (صف ثان)'), (1385, 't', 'الإجمالي')], 41),
    FTint(107, 1480, 1187, 165, width: 1.8),
    FPill(1096, 1456, 166, 45, 'إقــــــــــــــــــــــــــرار', size: 30, width: 1.8, round: true),
    _t(1258, 1551, 'أقر أنا الموقع أدناه بأن البيانات الواردة بالإخطار مطابقة لحجم التعاملات خلال الشهر ومن واقع الدفاتر والمستندات', 27),
    _t(1256, 1599, 'المؤيدة لذلك ، وقد تم إعدادها وفقاً لأحكام قانون ضريبة الدمغة وتعديلاته ولائحته التنفيذية.', 24.2),
    _t(1274, 1697, 'الإدارة المالية للشخص الاعتباري :', 27.7),
    _t(463, 1697, 'المدير العام / رئيس مجلس الإدارة :', 27.4),
    for (final (rx, d, k, n) in const [(1152.0, 0.0, 'finName', 'اسم مسئول الإدارة المالية'), (334.0, -4.0, 'gmName', 'اسم المدير العام / رئيس مجلس الإدارة')]) ...[
      _t(rx + 128, 1757 + d, 'الاســـــــــــــــم :', 27.6),
      ..._box(rx - 227, rx, 1732 + d, 1778 + d, k, n, group: _gSign),
      _t(rx + 133, 1808 + d, 'التوقيــــــــــــع :', 27.6),
      ..._box(rx - 227, rx, 1787 + d, 1832 + d, '', ''),
    ],
    _t(902, 1821, 'تحريراً في', 30),
    ..._date(const [495, 627, 708, 770], 1795, 1839, 1778, 'docDate'),
    ..._foot(),
  ],
]);

/// نماذج الدمغة بترتيب أرقامها.
final stampForms = [
  ('1', formStamp1),
  ('2', formStamp2),
  ('3', formStamp3),
  ('4', formStamp4),
  ('5', formStamp5),
  ('6', formStamp6),
  ('7', formStamp7),
  ('8', formStamp8),
  ('9', formStamp9),
  ('10', formStamp10),
  ('11', formStamp11),
  ('12', formStamp12),
  ('13', formStamp13),
  ('14', formStamp14),
  ('15', formStamp15),
  ('15 مكرر', formStamp15b),
  ('15 مكرر أ', formStamp15c),
  ('16', formStamp16),
];
