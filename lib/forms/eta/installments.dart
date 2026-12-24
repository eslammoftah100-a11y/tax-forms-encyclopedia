/// نماذج التقسيط الخمسة: قرار التقسيط، واستمارات 1 و3 و5 و7 تقسيط.
/// الأصل: مسح أرسله أستاذ إسلام 2026-12-24 (5 صفحات). النص منقول حرفياً كما طُبع، مع تصحيح الأخطاء الإملائية فقط،
/// والترويسة وشعار المصلحة كباقي الموسوعة. أعلى قرار التقسيط مقصوص في المسح.
/// يُولَّد من قالب بمقاسات الأصل، والمواضع ببكسل المسح بعد ضبطه على 1271 × 1797 (صفحة A4 كاملة).
library;

import '../form_dsl.dart';
import 'notice_kit.dart';

const _cat = 'التحصيل والحجز';
const _crop = [0.0, 0.0, 1271.0, 1797.0];
const _gFile = 'رقم الملف', _gDecision = 'بيانات القرار', _gAgree = 'شروط الاتفاق', _gSign = 'التوقيعات', _gLate = 'الأقساط المتأخرة';
const _fileNo = 'رقم الملف';

/// خانة على خط متصل كما في الأصل: الكلام على سطر عنوانه والخط تحته.
List<FE> _on(double x, double xl, double c, String key, String label, double size, {FKind kind = FKind.text, String group = '', FSrc src = FSrc.none, bool center = false, int? limit, bool input = true, String hint = ''}) => [
  if (input) ni(x - 3, c, xl + 3, key, label, size, kind: kind, group: group, src: src, center: center, limit: limit, hint: hint, dots: false),
  FLineE(x, c + 0.326 * size + 5, xl, c + 0.326 * size + 5, width: 1.8),
];

/// فراغ بلا نقط ولا خط كما في الأصل.
FField _gap(double x, double xl, double c, String key, String label, double size, {FKind kind = FKind.text, String group = '', FSrc src = FSrc.none, bool center = false, int? limit, String hint = '', String empty = ''}) =>
    ni(x, c, xl, key, label, size, kind: kind, group: group, src: src, center: center, limit: limit, hint: hint, empty: empty);

/// تاريخ مطبوع «/   /»: [a] مسافات قبل الشرطة الأولى و[b] بين الشرطتين.
FField _date(double x, double xl, double c, String key, String label, double size, int a, int b, {String group = ''}) => _gap(x, xl, c, key, label, size, kind: FKind.date, group: group, empty: '${' ' * a}/${' ' * b}/');

/// الترويسة وبيانات الجهة، والشعار فوق رقم الاستمارة.
List<FE> _head(List<double> xs, List<double> cs, double xEnd, double s, double numX, double numL, double numC, String no, double top, double d) => [
  nt(xs[0], cs[0], 'وزارة المالية', s, b: true),
  nt(xs[1], cs[1], 'مصلحة الضرائب المصرية', s, b: true),
  nl(xs[2], cs[2], 'منطقة ضرائب', 'office_region', xEnd, s, b: true, name: 'المنطقة الضريبية', group: gIssuerN, dots: false),
  nl(xs[3], cs[3], 'مأمورية ضرائب', 'office_name', xEnd, s, b: true, name: 'المأمورية المختصة', group: gIssuerN, dots: false),
  FEmblem((numX + numL) / 2 - d / 2, top, d),
  nc((numX + numL) / 2, numC, '( استمارة رقم $no تقسيط )', 24),
];

/// اسم الموقّع بعد صفته، يصغر حتى سطرين إن طال.
FE _name(double x, double xl, double c, String key, String label, double size) => nFit(x, xl, c, key, label, size, row: 50, group: _gSign, dots: false).first;

/// جدول بإطار سميك وخط رفيع داخله كما في الأصل.
List<FE> _table(double l, double r, double t, double b, double head, List<double> xs) => [
  ...nGrid(l, r, t, b, [head], xs, frame: 8, line: 2.6),
  FRect(l + 7, t + 7, r - l - 14, b - t - 14, width: 1.6, pdfOnly: true),
];

const _memoCols = [('years', 'سنوات الربط'), ('date', 'تاريخ الربط'), ('tax', 'الضريبة'), ('paid', 'المسدد'), ('rest', 'الرصيد المطلوب تقسيطه')];

/// سطور جدول المذكرة حتى ثلاثة داخل الصف الواحد المطبوع، موزعة على ارتفاعه: سطر في الوسط، أو اثنان، أو ثلاثة.
Map<String, String> _memoRows(FValues v) {
  final rows = [for (var i = 1; i <= 3; i++) if (_memoCols.any((c) => fv(v, 'a${i}_${c.$1}').isNotEmpty)) i];
  final at = const [<int>[], [1], [0, 2], [0, 1, 2]][rows.length];
  return {
    for (var s = 0; s < 3; s++)
      for (final (k, _) in _memoCols) 'm${s}_$k': at.contains(s) ? fv(v, 'a${rows[at.indexOf(s)]}_$k') : '',
  };
}

// ---------------- قرار تقسيط ----------------

final formInstallmentDecision = FormDef(
  id: 'eta-installment-decision',
  title: 'قرار تقسيط الضريبة المستحقة',
  formNo: 'قرار تقسيط',
  category: _cat,
  dense: true,
  dotScale: 1.6,
  sources: ['ins-0'],
  crop: _crop,
  pages: [
    [
      nt(1201, 85, 'وزارة المالية', 24, b: true),
      nt(1201, 128, 'مصلحة الضرائب المصرية', 24, b: true),
      const FEmblem(189, 17, 128),
      nt(1201, 196, 'مأمورية ضرائب :', 23.6, b: true),
      ..._on(1046, 715, 196, 'office', 'المأمورية', 23.6, src: FSrc.office, group: gTaxpayerN),
      nt(431, 174, 'كود مأمورية :', 23.6, b: true),
      ..._on(299, 62, 174, 'officeCode', 'كود المأمورية', 23.6, group: _gFile),
      nt(431, 222, 'رقم الشريك :', 23.6, b: true),
      ..._on(299, 62, 222, 'partnerNo', 'رقم الشريك', 23.6, group: _gFile),
      nc(630, 295, 'رقــــــم الملـــــف', 27),
      ...nGrid(62, 1204, 336, 470, const [398], const [254, 591, 803, 1004], frame: 3.4, line: 2.2),
      for (final (r, l, k, t, p) in const [(1204.0, 1004.0, 'district', 'قسم أو مركز', 'قسم أو مركز'), (1004.0, 803.0, 'village', 'شياخة أو قرية', 'شياخة أو قرية'), (803.0, 591.0, 'activityCode', 'كود النشاط', 'كود النشاط'), (591.0, 254.0, 'serial', 'مسلسل', 'مســلســل'), (254.0, 62.0, 'fileTax', 'نوع الضريبة', 'نوع الضريبة')]) ...[
        nc((r + l) / 2, 371, p, 21.6),
        FField(k, t, r - 6, nTop(434, 22), r - l - 12, size: 22, group: _gFile, own: true, fit: true, lineGap: 60, centerValue: true),
      ],
      nt(829, 518, 'قرار تقسيط رقم', 31.1, b: true),
      ..._on(621, 531, 518, 'decisionNo', 'رقم قرار التقسيط', 28, group: _gDecision, center: true, limit: 9),
      nt(506, 518, 'لسنة', 30.5, b: true),
      _gap(432, 320, 518, 'decisionYear', 'سنة القرار', 28, kind: FKind.year, group: _gDecision),
      nt(1203, 603, 'السيد /', 23.6, b: true),
      ..._on(1101, 434, 603, 'taxpayer', 'السيد (الممول)', 23.6, src: FSrc.taxpayer, group: gTaxpayerN),
      nt(1203, 664, 'بناءً على الطلب المقدم منكم بتاريخ', 23.6, b: true),
      _date(866, 694, 664, 'requestDate', 'تاريخ طلب التقسيط', 23.6, 7, 7, group: _gDecision),
      nt(689, 664, 'لتقسيط الضريبة المستحقة عليكم عن السنوات من', 23.6, b: true),
      ..._on(191, 62, 664, 'yearFrom', 'السنوات من', 23.6, kind: FKind.year, center: true),
      nt(1203, 718, 'إلى', 23.6, b: true),
      ..._on(1158, 939, 718, 'yearTo', 'السنوات إلى', 23.6, kind: FKind.year, center: true),
      nt(1203, 771, 'وطبقاً للاتفاق المبرم معكم بتاريخ', 23.6, b: true),
      _date(888, 712, 771, 'agreementDate', 'تاريخ الاتفاق', 23.6, 6, 8, group: _gDecision),
      nt(704, 771, 'فإن عليكم الالتزام بشروط الاتفاق وهي :', 23.6, b: true),
      nt(1203, 829, '*', 20, b: true),
      nt(1183, 825, 'تقسيط المستحق وجملته', 23.6, b: true),
      ..._on(932, 789, 825, 'total', 'جملة المستحق', 23.6, kind: FKind.amount, group: _gAgree, limit: 12, center: true),
      nt(775, 825, 'على عدد', 23.6, b: true),
      ..._on(681, 592, 825, 'count', 'عدد الأقساط الشهرية', 23.6, kind: FKind.number, group: _gAgree, center: true),
      nt(576, 825, 'قسط شهري وذلك على النحو التالي :', 23.6, b: true),
      FField('schedule', 'بيان الأقساط', 1193, 883 - 9 - 0.7233 * 53.4, 1128, size: 23.6, kind: FKind.long, lines: 3, lineGap: 53.4, group: _gAgree, bold: true, ruled: true),
      for (final y in const [883.0, 936.4, 989.8]) FLineE(1195, y, 62, y, width: 1.8),
      nt(1203, 1042, '*', 20, b: true),
      nt(1183, 1038, 'يتعين سداد القسط الأول في موعد غايته', 23.6, b: true),
      _date(802, 650, 1038, 'firstDue', 'موعد غاية القسط الأول', 23.6, 5, 8, group: _gAgree),
      nt(645, 1038, '. والأقساط التالية في موعد غايته', 23.6, b: true),
      ..._on(314, 201, 1038, 'nextDue', 'موعد غاية الأقساط التالية (يوم من كل شهر)', 23.6, group: _gAgree, center: true, limit: 14, hint: 'مثل: يوم 5'),
      nt(190, 1038, 'من كل شهر .', 23.6, b: true),
      nt(1203, 1096, '*', 20, b: true),
      nt(1183, 1092, 'يتم سداد الأقساط بخزينة المأمورية .', 23.6, b: true),
      nt(1203, 1149, '*', 20, b: true),
      nt(1183, 1145, 'عند التأخير في سداد أي قسط تحل باقي الأقساط فوراً ويلغى اتفاق التقسيط بموجب قرار الإلغاء وتتخذ إجراءات التنفيذ الجبري', 23.6, b: true),
      nt(1183, 1199, 'ضدكم لتحصيل كامل المستحقات .', 23.6, b: true),
      nt(1203, 1257, '*', 20, b: true),
      nt(1183, 1253, 'المبالغ المقسطة يسري عليها مقابل التأخير المقرر قانوناً .', 23.6, b: true),
      nt(1203, 1311, '*', 20, b: true),
      nt(1183, 1307, 'أي مبالغ مستحقة أو تستحق من غير المبالغ المقسطة يلزم سدادها فور استحقاقها .', 23.6, b: true),
      nt(1201, 1361, 'ونأمل التزامكم بالاتفاق حتى لا تضطر المأمورية إلى إلغائه والتنفيذ عليكم جبرياً .', 23.6, b: true),
      nc(612, 1414, 'وتفضلوا بقبول موفور التحية والتقدير ،', 23.6),
      nt(1199, 1468, 'تحريراً في :', 23.6, b: true),
      _date(1095, 930, 1468, 'docDate', 'تاريخ التحرير', 23.6, 6, 8, group: _gDecision),
      for (final (cx, t, x, a, l, k) in const [(1013.0, 'المأمور', 1188.0, 1116.0, 895.0, 'officer'), (580.0, 'المراجع', 747.0, 679.0, 457.0, 'reviewer'), (222.0, 'مدير التحصيل', 371.0, 303.0, 85.0, 'manager')]) ...[
        nc(cx, 1522, t, 25.6),
        nt(x, 1595, 'اسم /', 23.6, b: true),
        ..._on(a - 3, l, 1595, k, t, 23.6, group: _gSign),
        nt(x, 1648, 'توقيع /', 23.6, b: true),
        ..._on(a - 7, l, 1648, '', '', 23.6, input: false),
      ],
      const FLineE(1198, 1696, 996, 1696, width: 1.8),
      nt(1196, 1723, 'طبعت بمطابع البريد المصري', 18.6),
    ],
  ],
);

// ---------------- استمارة 1 تقسيط: مذكرة تقسيط أو تعديل تقسيط ----------------

final formInstallmentMemo = FormDef(
  id: 'eta-installment-1-memo',
  title: 'مذكرة تقسيط أو تعديل تقسيط',
  formNo: 'استمارة رقم (1) تقسيط',
  category: _cat,
  dense: true,
  dotScale: 1.6,
  sources: ['ins-1'],
  crop: _crop,
  derive: _memoRows,
  extraInputs: [
    for (var i = 1; i <= 3; i++)
      for (final (k, t) in _memoCols)
        FInput(key: 'a${i}_$k', label: t, kind: k == 'years' ? FKind.text : (k == 'date' ? FKind.date : FKind.amount), limit: k == 'years' ? 14 : (k == 'date' ? null : 12), group: 'الضرائب المطلوب تقسيطها: السطر ${kRowNames[i - 1]}'),
  ],
  pages: [
    [
      ..._head(const [1090, 1090, 1090, 1090], const [291, 345, 400, 454], 560, 27.8, 340, 143, 179, '١', 25, 128),
      nl(459, 221, 'ملف رقم :', 'fileNo', 90, 27.8, b: true, name: _fileNo, group: gTaxpayerN, dots: false),
      nc(616, 515, '( مذكرة تقسيط أو تعديل تقسيط )', 31.1),
      nt(1089, 567, 'اسم الممول :', 27.8, b: true),
      nFit(930, 618, 567, 'taxpayer', 'اسم الممول', 27.8, row: 54, src: FSrc.taxpayer, group: gTaxpayerN, dots: false).first,
      nt(603, 567, 'النشاط :', 27.8, b: true),
      nFit(499, 126, 567, 'activity', 'النشاط', 27.8, row: 54, src: FSrc.activity, group: gTaxpayerN, dots: false).first,
      nt(1089, 621, 'العنوان :', 27.8, b: true),
      nFit(980, 618, 621, 'address', 'العنوان', 27.8, row: 54, src: FSrc.address, group: gTaxpayerN, dots: false).first,
      nt(605, 621, 'تاريخ الطلب :', 27.8, b: true),
      _gap(448, 126, 621, 'requestDate', 'تاريخ الطلب', 27.8, kind: FKind.date, group: 'بيانات الطلب'),
      nt(1085, 674, '١. بيان عن الضرائب المطلوب تقسيطها أو تعديل قسطها :', 27.8, b: true),
      ..._table(130, 1104, 715, 903, 788, const [427, 532, 713, 910]),
      for (final (r, l, k, t) in const [(1104.0, 910.0, 'years', 'سنوات الربط'), (910.0, 713.0, 'date', 'تاريخ الربط'), (713.0, 532.0, 'tax', 'الضريبة'), (532.0, 427.0, 'paid', 'المسدد'), (427.0, 130.0, 'rest', 'الرصيد المطلوب تقسيطه')]) ...[
        nc((r + l) / 2 + (l == 130 ? 2 : (r == 1104 ? -2 : 0)), 750, t, 26.4),
        for (var s = 0; s < 3; s++) FField('m${s}_$k', t, r - 9, nTop(811 + 31.5 * s, 19.5), r - l - 18, size: 19.5, input: false, own: true, centerValue: true),
      ],
      nt(1088, 933, '٢. بيانات عن الحالة المالية للممول :', 27.8, b: true),
      ..._table(130, 1104, 974, 1262, 1144, const [341, 552, 730, 910]),
      ...nHead(1005, 1060, const ['صافي الأرباح', 'لآخر ثلاث', 'سنوات'], 26.4, gap: 54),
      ...nHead(820, 1060, const ['قيمة', 'المحجوزات', 'المنقولة'], 26.4, gap: 54),
      ...nHead(641, 1060, const ['قيمة', 'المحجوزات', 'العقارية'], 26.4, gap: 54),
      ...nHead(447, 1060, const ['حجم تعاملات', 'الممول آخر ثلاث', 'سنوات'], 26.4, gap: 54),
      ...nHead(238, 1060, const ['أي بيانات أخرى', 'مستمدة من إقرار', 'الثروة'], 26.4, gap: 54),
      for (final (r, l, k, t, h) in const [(1104.0, 910.0, 'profits', 'صافي الأرباح لآخر ثلاث سنوات', 'كل سنة في سطر'), (552.0, 341.0, 'turnover', 'حجم تعاملات الممول آخر ثلاث سنوات', 'كل سنة في سطر'), (341.0, 130.0, 'wealth', 'أي بيانات أخرى مستمدة من إقرار الثروة', '')])
        FField(k, t, r - 12, 1181 - 1.5 - 0.7233 * 33, r - l - 24, size: 19.5, kind: FKind.long, lines: 3, lineGap: 33, group: 'الحالة المالية', own: true, hint: h),
      for (final (r, l, k, t) in const [(910.0, 730.0, 'movables', 'قيمة المحجوزات المنقولة'), (730.0, 552.0, 'property', 'قيمة المحجوزات العقارية')])
        FField(k, t, r - 9, nTop(1200, 22), r - l - 18, size: 22, kind: FKind.amount, group: 'الحالة المالية', own: true, centerValue: true, limit: 12),
      nt(1088, 1290, '٣. مبررات الموافقة على التقسيط أو التعديل أو عدم الموافقة', 27.8, b: true),
      FField('reasons', 'المبررات', 1086, 1349 - 11 - 0.7233 * 54, 930, size: 27.4, kind: FKind.long, lines: 2, lineGap: 54, group: 'المبررات', bold: true, ruled: true),
      for (final y in const [1349.0, 1403.0]) FLineE(1086, y, 155, y, width: 3, style: FLine.dashed),
      nt(1091, 1456, 'تحريراً في :', 27.8, b: true),
      _date(955, 780, 1456, 'docDate', 'تاريخ التحرير', 27.8, 5, 8, group: gNoticeN),
      nt(989, 1518, 'المأمور :', 27.8, b: true),
      _name(884, 680, 1518, 'officer', 'المأمور', 27.8),
      nt(666, 1518, 'المراجع :', 27.8, b: true),
      _name(558, 394, 1518, 'reviewer', 'المراجع', 27.8),
      nt(377, 1518, 'مدير التحصيل :', 27.8, b: true),
      _name(201, 40, 1518, 'manager', 'مدير التحصيل', 27.8),
      for (final cx in const [948.0, 623.0, 321.0]) nc(cx, 1573, 'توقيع', 27.8),
    ],
  ],
);

// ---------------- استمارة 3 تقسيط: محضر اتفاق بالسداد على أقساط ----------------

final formInstallmentAgreement = FormDef(
  id: 'eta-installment-3-agreement',
  title: 'محضر اتفاق بالسداد على أقساط',
  formNo: 'استمارة رقم (3) تقسيط',
  category: _cat,
  dense: true,
  dotScale: 1.6,
  sources: ['ins-3'],
  crop: _crop,
  pages: [
    [
      ..._head(const [1142, 1166, 1155, 1155], const [169, 214, 258, 302], 600, 27.8, 473, 208, 173, '٣', 19, 128),
      nc(686, 350, 'محضر اتفاق بالسداد على أقساط', 29.8),
      ...nGrid(196, 1179, 374, 532, const [417, 457.5, 497.5], const [], frame: 2.6, line: 2.2),
      nl(1165, 395, 'اسم الممول :', 'taxpayer', 206, 25.6, b: true, src: FSrc.taxpayer, group: gTaxpayerN, dots: false),
      nl(1165, 437, 'رقم الملف', 'fileNo', 206, 25.6, b: true, name: _fileNo, group: gTaxpayerN, dots: false),
      nl(1165, 477, 'النشاط', 'activity', 206, 25.6, b: true, src: FSrc.activity, group: gTaxpayerN, dots: false),
      nl(1165, 514, 'العنوان :', 'address', 206, 25.6, b: true, src: FSrc.address, group: gTaxpayerN, dots: false),
      nt(1159, 554, '١. بيانات عن طلب التقسيط', 27.2, b: true),
      ..._table(194, 1179, 599, 811, 740, const [392, 588, 785, 982]),
      ...nHead(1078, 649, const ['تاريخ ورود', 'الطلب'], 26.4, gap: 44),
      ...nHead(883, 671, const ['الضرائب', 'المطلوب', 'تقسيطها'], 26.4, gap: 44),
      ...nHead(686, 649, const ['عدد السنوات', 'الضريبية'], 26.4, gap: 44),
      ...nHead(490, 649, const ['تاريخ الربط أو', 'آخر مطالبة'], 26.4, gap: 44),
      nc(296, 627, 'القسط المقترح', 26.4),
      for (final (r, l, k, t, d) in const [(1179.0, 982.0, 'requestDate', 'تاريخ ورود الطلب', FKind.date), (982.0, 785.0, 'taxes', 'الضرائب المطلوب تقسيطها', FKind.text), (785.0, 588.0, 'yearsCount', 'عدد السنوات الضريبية', FKind.number), (588.0, 392.0, 'claimDate', 'تاريخ الربط أو آخر مطالبة', FKind.date), (392.0, 194.0, 'proposed', 'القسط المقترح', FKind.amount)])
        FField(k, t, r - 10, nTop(773, 24), r - l - 20, size: 24, kind: d, group: 'طلب التقسيط', own: true, centerValue: true, fit: d == FKind.text, lineGap: d == FKind.text ? 56 : 0, limit: d == FKind.amount ? 12 : null, hint: d == FKind.text ? 'المبلغ، ومعه نوع الضريبة إن أردت' : ''),
      nt(1162, 831, '٢. شروط الاتفاق :', 27.2, b: true),
      for (final c in const [894.0, 960.0, 998.0, 1037.0, 1076.0, 1114.0, 1152.0]) nt(1164, c, '»', 25, b: true),
      nt(1123, 894, 'تقسيط المبالغ المستحقة على عدد', 27.2, b: true),
      _gap(757, 652, 894, 'count', 'عدد الأقساط', 27.2, kind: FKind.number, group: _gAgree, center: true),
      nt(645, 894, 'قسط بواقع', 27.2, b: true),
      _gap(516, 200, 894, 'amount', 'قيمة القسط', 27.2, kind: FKind.amount, group: _gAgree, limit: 12),
      nt(1121, 960, 'القسط الأول يسدد بتاريخ', 27.2, b: true),
      _date(842, 640, 960, 'firstDue', 'تاريخ القسط الأول', 27.2, 8, 9, group: _gAgree),
      nt(1123, 998, 'باقي الأقساط تسدد في موعد غايته', 27.2, b: true),
      _gap(760, 210, 998, 'nextDue', 'موعد غاية باقي الأقساط', 27.2, group: _gAgree, hint: 'مثل: يوم 5 من كل شهر'),
      nt(1123, 1037, 'يتم سداد الأقساط في خزينة المأمورية .', 27.2, b: true),
      nt(1123, 1076, 'يسري على المبالغ المقسطة مقابل التأخير المقرر قانوناً', 27.2, b: true),
      nt(1123, 1114, 'في حالة التأخير في سداد أي قسط يلغى قرار التقسيط بموجب صدور قرار الإلغاء .', 27.2, b: true),
      nt(1123, 1152, 'أي مبالغ أخرى مستحقة أو تستحق لا يشملها هذا الاتفاق يتعين سدادها فوراً', 27.2, b: true),
      nt(1162, 1196, '٣. الإقرار بقبول الاتفاق :', 27.2, b: true),
      nt(1163, 1259, 'أتعهد أنا /', 27.2, b: true),
      nFit(1046, 752, 1259, 'signerName', 'أتعهد أنا (الاسم)', 27.2, row: 50, src: FSrc.signerName, group: 'الإقرار بقبول الاتفاق', dots: false).first,
      nt(740, 1259, 'بصفتي', 27.2, b: true),
      nFit(658, 210, 1259, 'signerRole', 'بصفتي', 27.2, row: 50, src: FSrc.signerRole, group: 'الإقرار بقبول الاتفاق', dots: false).first,
      nt(1164, 1304, 'وبعــــد مراجعـــة المديونيـــة المســـتحقة علينـــا والتحقـــق مـــن صـــحتها بالســـداد طبقـــاً لشـــروط', 27.2, b: true),
      nt(1163, 1348, 'الاتفاق الموضحة عاليه مع تعهدي بسداد مقابل التأخير أولاً بأول .', 27.2, b: true),
      nt(1164, 1392, 'وفي حالة عدم الوفاء بهذا الالتزام للمأمورية الحق في إلغاء الاتفاق والتنفيذ جبرياً', 27.2, b: true),
      nc(686, 1437, 'وهذا تعهد مني بذلك', 27.2),
      for (final (x, n, t, l, k) in const [(1062.0, 1164.0, 'المأمور', 850.0, 'officer'), (737.0, 836.0, 'المراجع', 522.0, 'reviewer'), (444.0, 508.0, 'مدير التحصيل', 200.0, 'manager')]) ...[
        nt(x, 1476, '$t :', 27.2, b: true),
        nt(n, 1515, 'الاسم :', 27.2, b: true),
        nFit(n - 82, l, 1515, k, t, 27.2, row: 38, group: _gSign, dots: false).first,
        nt(n, 1555, 'التوقيع', 27.2, b: true),
      ],
    ],
  ],
);

// ---------------- استمارة 5 تقسيط: إنذار بإلغاء اتفاق تقسيط ----------------

final formInstallmentWarning = FormDef(
  id: 'eta-installment-5-warning',
  title: 'إنذار بإلغاء اتفاق تقسيط',
  formNo: 'استمارة رقم (5) تقسيط',
  category: _cat,
  dense: true,
  dotScale: 1.6,
  sources: ['ins-5'],
  crop: _crop,
  pages: [
    [
      ..._head(const [1166, 1166, 1166, 1166], const [167, 221, 277, 331], 600, 28, 420, 213, 172, '٥', 18, 128),
      nl(401, 222, 'ملف رقم :', 'fileNo', 60, 28, b: true, name: _fileNo, group: gTaxpayerN, dots: false),
      nc(688, 449, 'إنذار بإلغاء اتفاق تقسيط', 31.1),
      nt(1165, 554, 'السيد :', 28, b: true),
      nFit(1072, 690, 554, 'taxpayer', 'السيد (الممول)', 28, row: 54, src: FSrc.taxpayer, group: gTaxpayerN, dots: false).first,
      nt(673, 554, 'النشاط :', 28, b: true),
      nFit(568, 205, 554, 'activity', 'النشاط', 28, row: 54, src: FSrc.activity, group: gTaxpayerN, dots: false).first,
      nl(1165, 609, 'العنوان :', 'address', 205, 28, b: true, src: FSrc.address, group: gTaxpayerN, dots: false),
      nt(1167, 665, 'تحية طيبة وبعد ، ،', 28, b: true),
      nt(1167, 729, 'نظراً لعدم التزامكم بالاتفاق السابق توقيعه منكم بتاريخ', 28, b: true),
      _date(566, 370, 729, 'agreementDate', 'تاريخ الاتفاق', 28, 6, 9, group: _gLate),
      nt(1166, 784, 'وتأخركم في سداد مبلغ وقدره', 28, b: true),
      _gap(842, 400, 784, 'lateAmount', 'المبلغ المتأخر', 28, kind: FKind.amount, group: _gLate, limit: 12),
      nt(1166, 837, 'قيمة الأقساط المتأخرة وعددها', 28, b: true),
      _gap(836, 756, 837, 'lateCount', 'عدد الأقساط المتأخرة', 28, kind: FKind.number, group: _gLate, center: true),
      nt(747, 837, 'قسط', 28, b: true),
      nt(1167, 892, 'قــررت المأموريـة منحكــم مهلـة قدرهـا خمسـة عشـر يومـاً مـن تاريخـه للحضـور وسـداد كافـة', 28, b: true),
      nt(1166, 947, 'الأقســـاط المتأخـــرة وبانتهـــاء هـــذه المهلـــة دون حضــوركم ســـيتم إصــدار قـــرار إلغــاء اتفـــاق', 28, b: true),
      nt(1166, 1003, 'التقسيط تمهيداً لاتخاذ الإجراءات الجبرية ضدكم على الفور .', 28, b: true),
      nc(688, 1058, 'وتفضلوا بقبول وافر التحية', 28),
      nt(1167, 1113, 'تحريراً في :', 28, b: true),
      _date(1030, 850, 1113, 'docDate', 'تاريخ التحرير', 28, 5, 8, group: gNoticeN),
      nt(1063, 1167, 'المأمور :', 28, b: true),
      _name(956, 752, 1167, 'officer', 'المأمور', 28),
      nt(738, 1167, 'المراجع :', 28, b: true),
      _name(628, 460, 1167, 'reviewer', 'المراجع', 28),
      nt(445, 1167, 'مدير التحصيل :', 28, b: true),
      _name(266, 60, 1167, 'manager', 'مدير التحصيل', 28),
      for (final cx in const [1013.0, 686.0, 390.0]) nc(cx, 1222, 'التوقيع', 28),
    ],
  ],
);

// ---------------- استمارة 7 تقسيط: قرار إلغاء اتفاق تقسيط ----------------

final formInstallmentCancel = FormDef(
  id: 'eta-installment-7-cancel',
  title: 'قرار إلغاء اتفاق تقسيط',
  formNo: 'استمارة رقم (7) تقسيط',
  category: _cat,
  dense: true,
  dotScale: 1.6,
  sources: ['ins-7'],
  crop: _crop,
  years: const [FYears('years', 'yearFrom', 'yearTo')],
  extraInputs: const [
    FInput(key: 'yearFrom', label: 'السنوات من', kind: FKind.year),
    FInput(key: 'yearTo', label: 'السنوات إلى', kind: FKind.year),
  ],
  pages: [
    [
      ..._head(const [1166, 1166, 1166, 1166], const [163, 217, 273, 327], 600, 28, 453, 220, 167, '٧', 17, 128),
      nl(411, 218, 'ملف رقم :', 'fileNo', 60, 28, b: true, name: _fileNo, group: gTaxpayerN, dots: false),
      nc(688, 445, 'قرار إلغاء اتفاق تقسيط', 30.9),
      nt(1165, 496, 'السيد :', 28, b: true),
      nFit(1072, 690, 496, 'taxpayer', 'السيد (الممول)', 28, row: 54, src: FSrc.taxpayer, group: gTaxpayerN, dots: false).first,
      nt(673, 496, 'النشاط :', 28, b: true),
      nFit(568, 205, 496, 'activity', 'النشاط', 28, row: 54, src: FSrc.activity, group: gTaxpayerN, dots: false).first,
      nl(1165, 552, 'العنوان :', 'address', 205, 28, b: true, src: FSrc.address, group: gTaxpayerN, dots: false),
      nt(1167, 607, 'تحية طيبة', 28, b: true),
      nt(1014, 607, 'وبعد', 28, b: true),
      nt(1167, 670, 'حيث قد سبق أن أصدرنا لكم قرار التقسيط رقم', 28, b: true),
      _gap(646, 536, 670, 'decisionNo', 'رقم قرار التقسيط', 28, group: 'قرار التقسيط الملغى', center: true, limit: 12),
      nt(530, 670, 'بناءً على الاتفاق الموقع منكم', 28, b: true),
      nt(1167, 726, 'بتاريخ', 28, b: true),
      _gap(1092, 972, 726, 'agreementDate', 'تاريخ الاتفاق', 28, kind: FKind.date, group: 'قرار التقسيط الملغى', center: true),
      nt(966, 726, 'عن المديونية المستحقة عليكم عن السنوات', 28, b: true),
      ni(490, 726, 344, 'years', 'السنوات', 28, input: false, center: true, dots: false),
      nt(338, 726, 'نظير ضرائب', 28, b: true),
      nt(1166, 781, 'قدرها', 28, b: true),
      _gap(1086, 700, 781, 'taxAmount', 'قيمة الضرائب', 28, kind: FKind.amount, group: 'قرار التقسيط الملغى', limit: 12),
      nt(1167, 835, 'نحيطكـم علماً بأننـا قد قررنـا إلغاء هـذا القرار وذلك لتخلفكم عن تنفيذ بنود الاتفاق الموقع', 28, b: true),
      nt(1167, 891, 'منكم عن هذه المديونية بعد أن تم إنذاركم بتاريخ', 28, b: true),
      _gap(624, 300, 891, 'warningDate', 'تاريخ الإنذار', 28, kind: FKind.date, group: 'قرار التقسيط الملغى'),
      nt(1166, 946, 'ويعتبـر قـرار التقسـيط كـأن لـم يكـن وعليكـم سـداد كامـل المسـتحقات فـوراً حتى لا نضـطر إلى', 28, b: true),
      nt(1166, 1001, 'اتخاذ الإجراءات القانونية التي تكفل المحافظة على حقوق الخزانة العامة', 28, b: true),
      nt(1166, 1056, 'وهذا قرار منا بذلك', 28, b: true),
      nc(651, 1112, 'وتفضلوا بقبول وافر التحية', 28),
      nt(1167, 1222, 'تحريراً في :', 28, b: true),
      _date(1030, 850, 1222, 'docDate', 'تاريخ التحرير', 28, 5, 8, group: gNoticeN),
      nt(508, 1276, 'رئيس المأمورية', 28, b: true),
    ],
  ],
);

final installmentForms = [formInstallmentDecision, formInstallmentMemo, formInstallmentAgreement, formInstallmentWarning, formInstallmentCancel];
