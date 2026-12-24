/// نماذج الطعن التي تصدرها اللجان والمأموريات (الوقائع المصرية، العدد 123 تابع ج، 3 يونيو 2021، ص 94–103):
/// 2، 3/2، 4/3، 5، 8/1، 6/1، 6/2، 6/3 طعن. النص منقول حرفياً كما طُبع في الأصل.
/// الأرقام الفرعية تُكتب بنفس ترتيبها المطبوع.
library;

import '../form_dsl.dart';
import 'common.dart';

const kNoticeTax = 'taxKind';
const kNoticeTaxOpts = ['ضريبة الدخل', 'ضريبة القيمة المضافة', 'ضريبة الدمغة', 'رسم التنمية'];

/// أقسام شاشة الملء.
const gTaxpayer = 'بيانات الممول';
const gAppeal = 'الطعن';
const gNotice = 'بيانات الإخطار';
const gSession = 'الجلسة';
const gReason = 'النتيجة';
const gIssuer = 'بيانات الجهة';
const gCommittee = 'لجنة الطعن';

const _crop = [262.0, 372.0, 1012.0, 1432.0];
const _s = 14.6; // متن النموذج
const _d1 = '/      /    ٢٠م.';

const _taxInput = FInput(key: kNoticeTax, label: 'نوع الضريبة', kind: FKind.multi, options: kNoticeTaxOpts, group: gAppeal);

/// خانة تاريخ بعد عنوان على سطر مركزه [c]: تبدأ من [x] حتى [xl].
FField _dt(double x, double c, double xl, String key, String label, {double size = _s, String empty = _d1, String group = gAppeal}) =>
    FField(key, label, x, c - 0.78 * size, x - xl, size: size, kind: FKind.date, group: group, empty: empty);

/// خانة نص داخل جملة بنقط حتى تُملأ.
FField _in(double x, double c, double xl, String key, String label, String empty, {double size = _s, String group = gSession, FKind kind = FKind.text}) =>
    FField(key, label, x, c - 0.78 * size, x - xl, size: size, kind: kind, group: group, empty: empty);

/// عنوان النموذج في سطرين (الاسم، ثم «وفقاً لأحكام…»).
List<FE> _title(double cx, double c1, String t, double s1, double c2, double s2) => [
  tc(cx, c1, t, size: s1, bold: true, align: FAlign.center),
  tc(cx, c2, 'وفقاً لأحكام قانون الإجراءات الضريبية الموحد', size: s2, bold: true, align: FAlign.center),
];

/// مربع أنواع الضريبة الأربعة بدوائر.
List<FE> _taxBox(double l, double r, double t, double b, {double size = 11.2, double d = 11, double? step, double? first}) {
  final y0 = first ?? t + 13, st = step ?? 24.3;
  return [
    FRect(l, t, r - l, b - t, width: 1.3),
    for (var i = 0; i < 4; i++) ...opt(r - 11.5, y0 + st * i, kNoticeTaxOpts[i], kNoticeTax, d: d, size: size, gap: 4),
  ];
}

/// سطور الجهة تحت الترويسة: (العنوان المطبوع، المفتاح، اسم الخانة).
List<FE> _issuer(double x, double xEnd, List<double> ys, List<(String, String, String)> rows, {double size = 11.2}) => [
  for (final (i, r) in rows.indexed) lc(x, ys[i], r.$1, r.$2, xEnd, size: size, bold: true, inputLabel: r.$3, group: gIssuer),
];

const _inner = [('اللجنة الداخلية :', 'inner_name', 'اللجنة الداخلية'), ('مقـــــــــرها :', 'inner_seat', 'مقر اللجنة الداخلية'), ('التليفـــــون :', 'inner_phone', 'تليفون اللجنة الداخلية')];
const _appealC = [('لجنة طعن :', 'appeal_name', 'لجنة الطعن'), ('مقـــــــــرها :', 'appeal_seat', 'مقر لجنة الطعن'), ('التليفـــــون :', 'appeal_phone', 'تليفون لجنة الطعن')];
const _officeR = [
  ('منطقــــــــــة :', 'office_region', 'المنطقة الضريبية'),
  ('مأموريـــــــة :', 'office_name', 'المأمورية المختصة'),
  ('عنوان المأمورية :', 'office_address', 'عنوان المأمورية'),
  ('تليفون المأمورية :', 'office_phone', 'تليفون المأمورية'),
];

/// بيانات الممول: ثلاثة صفوف (الاسم/الكيان، رقم التسجيل/النشاط، العنوان/البريد).
List<FE> _taxpayer({
  required double x,
  required double x2,
  required double end,
  required double end2,
  required double boxR,
  required double c1,
  required double c2,
  required double c3,
  String name = 'اسم الممول / المكلف :',
  double? nameX,
}) => [
  lc(nameX ?? x, c1, name, 'taxpayer', end, size: 13.6, src: FSrc.taxpayer, inputLabel: 'اسم الممول / المكلف', group: gTaxpayer),
  lc(x2, c1, 'الكيان القانوني :', 'entity', end2, size: 13.6, src: FSrc.entity, group: gTaxpayer),
  tc(x, c2, 'رقم التسجيل الضريبي :', size: 13.6),
  FSlots(boxR - 173, c2 - 16, 173, 31, key: 'regNo', src: FSrc.regNo, placeholder: '............. / .............. / .............', size: 14, sepSize: 11, group: gTaxpayer),
  lc(x2, c2, 'النشاط :', 'activity', end2, size: 13.6, src: FSrc.activity, group: gTaxpayer),
  lc(x, c3, 'العنوان :', 'address', end, size: 13.6, src: FSrc.address, group: gTaxpayer),
  lc(x2, c3, 'البريد الإلكتروني :', 'email', end2, size: 13.6, src: FSrc.email, group: gTaxpayer),
];

/// توقيع: الصفة ثم سطر نقط يوقَّع عليه.
List<FE> _sign(double cx, double c, String t, double yDots, {double w = 117, double size = 14.4}) => [
  tc(cx, c, t, size: size, bold: true, align: FAlign.center),
  FDots(cx + w / 2, cx - w / 2, yDots, step: 3, r: 0.6),
];

/// حاشية بنقطة في أولها، وسطورها كما في الأصل. السطور الكاملة تُضبط على العرض.
List<FE> _note(double xDot, double x, List<(double, String)> lines, {double size = 12.6}) => [
  tc(xDot, lines.first.$1, '•', size: size + 3),
  for (final (c, t) in lines) tc(x, c, t, size: size),
];

// ---------------- نموذج 2 طعن (ص 94) ----------------

final formAppealSession = FormDef(
  id: 'eta-2-appeal-session',
  title: 'إخطار بالحضور لجلسة نظر الطعن',
  formNo: 'نموذج رقم (2) طعن',
  category: 'الطعن',
  sources: ['94'],
  crop: _crop,
  extraInputs: const [_taxInput],
  pages: [
    [
      ...letterhead(975, 415, gap: 24, size: 13, xs: [975, 966, 985]),
      const FEmblem(332.5, 382, 85),
      tc(379, 486, 'نموذج رقم ( ٢ ) طعن', size: 13.4, align: FAlign.center),
      const FRect(308, 501, 147, 53, width: 1.3),
      lc(446, 516, 'رقم مرجعي :', 'refNo', 320, size: 13, group: gNotice, inputLabel: 'الرقم المرجعي'),
      tc(446, 542, 'التاريخ :', size: 13),
      _dt(400, 542, 312, 'docDate', 'تاريخ الإخطار', size: 13, empty: '/     /    ٢٠م.', group: gNotice),
      const FRect(308, 560, 147, 50, width: 1.3),
      lc(446, 575, 'رقم الطعن:', 'appealNo', 320, size: 13, group: gAppeal),
      tc(446, 596, 'تاريخ الطعن :', size: 13),
      _dt(378, 596, 311, 'appealDate', 'تاريخ الطعن', size: 13, empty: '/   /  ٢٠م'),
      ..._taxBox(308, 455, 615, 713, first: 628),
      ..._issuer(984, 784, [518, 544, 569], _inner),
      ..._title(669, 620, 'إخطار بالحضور لجلسة نظر الطعن', 18, 662, 17.2),
      ..._taxpayer(x: 948, x2: 619, end: 643, end2: 331, boxR: 813, c1: 737, c2: 780, c3: 818),
      tc(642, 868, 'تحية طيبة وبعد ،،،', size: 16, bold: true, align: FAlign.center),
      lc(949, 913, 'بخصوص الطعن المشار إليه بعاليه والمقدم من سيادتكم لمأمورية :', 'office', 330, size: _s, src: FSrc.office, inputLabel: 'المأمورية', group: gTaxpayer),
      tc(949, 954, 'على نموذج ربط الضريبة رقم (', size: _s),
      _in(790, 954, 735, 'formType', 'رقم نموذج ربط الضريبة', '..............', group: gAppeal),
      tc(733, 954, ') عن الفترة : من', size: _s),
      _dt(634, 954, 556, 'periodFrom', 'الفترة من', empty: '/     /     ٢٠م'),
      tc(552, 954, 'إلى', size: _s),
      _dt(526, 954, 440, 'periodTo', 'الفترة إلى', empty: '/     /    ٢٠م.'),
      tc(949, 995, 'نتشرف بإخطار سيادتكم أنه قد تحددت جلسة يوم :', size: _s),
      _in(674, 995, 606, 'sessionDay', 'يوم الجلسة', '.................'),
      tc(602, 995, 'الموافق :', size: _s),
      _dt(546, 995, 458, 'sessionDate', 'تاريخ الجلسة', empty: '/      /     ٢٠م', group: gSession),
      lc(454, 995, 'الساعة :', 'sessionHour', 334, size: _s, inputLabel: 'ساعة الجلسة', group: gSession),
      tc(949, 1036, 'بمقر اللجنة الداخلية المشار إليه بعاليه وذلك لنظر الطعن.', size: _s),
      tc(949, 1077, 'برجاء التفضل بالحضور مع مراعاة إحضار المستندات التي تؤيد طعنكم.', size: _s, bold: true),
      tc(641, 1126, 'وتفضلوا بقبول وافر الاحترام،،', size: 16, bold: true, align: FAlign.center),
      ..._sign(839, 1184, 'مقرر اللجنة', 1237),
      ..._sign(460, 1194, 'رئيس اللجنة', 1246),
      tc(641, 1312, '-' * 96, size: 13, align: FAlign.center),
      ..._note(947, 930, const [
        (1329, 'على اللجنة الداخلية إخطار الممول / المكلف بتاريخ الجلسة المحددة لنظر طعنه على أن يكون ميعاد الجلسة خلال ثلاثين يوماً من'),
        (1348, 'تاريخ إيداع صحيفة الطعن.'),
      ]),
      ..._note(947, 930, const [
        (1370, 'يتم الإخطار بتاريخ الجلسة بكتاب موصى عليه مصحوباً بعلم الوصول أو بأية وسيلة إلكترونية لها حجية في الإثبات قانوناً أو'),
        (1390, 'تسليمه نموذج الإخطار بمقر العمل أو المأمورية بموجب محضر يوقع عليه الممول أو المكلف أو من يمثله قانوناً.'),
      ]),
    ],
  ],
);

// ---------------- نموذج 3/2 طعن (ص 97) ----------------

final formAppealSession2 = FormDef(
  id: 'eta-2-3-appeal-second-session',
  title: 'إخطار ثان بالحضور لجلسة نظر الطعن',
  formNo: 'نموذج رقم (3/2) طعن',
  category: 'الطعن',
  sources: ['97'],
  crop: _crop,
  extraInputs: const [_taxInput],
  pages: [
    [
      ...letterhead(975, 429, gap: 24, size: 13, xs: [975, 966, 985]),
      const FEmblem(357.5, 386, 85),
      tc(402, 493, 'نموذج رقم ( ٣/٢ ) طعن', size: 13.4, align: FAlign.center),
      const FRect(328, 507, 147, 53, width: 1.3),
      lc(466, 523, 'رقم مرجعي :', 'refNo', 340, size: 13, group: gNotice, inputLabel: 'الرقم المرجعي'),
      tc(466, 548, 'التاريخ :', size: 13),
      _dt(420, 548, 332, 'docDate', 'تاريخ الإخطار', size: 13, empty: '/     /    ٢٠م.', group: gNotice),
      const FRect(328, 565, 147, 50, width: 1.3),
      lc(466, 580, 'رقم الطعن:', 'appealNo', 340, size: 13, group: gAppeal),
      tc(466, 600, 'تاريخ الطعن :', size: 13),
      _dt(398, 600, 331, 'appealDate', 'تاريخ الطعن', size: 13, empty: '/   /  ٢٠م'),
      ..._taxBox(328, 475, 620, 717, first: 632),
      ..._issuer(984, 786, [533, 556, 578], _inner),
      ..._title(667, 645, 'إخطار ثان بالحضور لجلسة نظر الطعن', 18, 685, 15.7),
      ..._taxpayer(x: 948, x2: 619, end: 643, end2: 340, boxR: 813, c1: 734, c2: 777, c3: 815),
      tc(642, 866, 'تحية طيبة وبعد ،،،', size: 16, bold: true, align: FAlign.center),
      lc(948, 906, 'بخصوص الطعن المشار إليه بعاليه المقدم من سيادتكم لمأمورية :', 'office', 332, size: _s, src: FSrc.office, inputLabel: 'المأمورية', group: gTaxpayer),
      tc(948, 945, 'على نموذج ربط الضريبة رقم (', size: _s),
      _in(789, 945, 734, 'formType', 'رقم نموذج ربط الضريبة', '..............', group: gAppeal),
      tc(731, 945, ') وذلك عن الفترة : من', size: _s),
      _dt(599, 945, 524, 'periodFrom', 'الفترة من', empty: '/     /     ٢٠م'),
      tc(520, 945, 'إلى', size: _s),
      _dt(494, 945, 410, 'periodTo', 'الفترة إلى', empty: '/     /    ٢٠م.'),
      tc(948, 986, 'نظراً لعدم حضوركم الجلسة الأولى السابق إخطاركم بها والتي كان محدد لها يوم', size: _s),
      _in(538, 986, 460, 'firstDay', 'يوم الجلسة الأولى', '................'),
      tc(456, 986, 'الموافق', size: _s),
      _dt(404, 986, 326, 'firstDate', 'تاريخ الجلسة الأولى', empty: '/    /   ٢٠.', group: gSession),
      tc(948, 1027, 'فقد تم تحديد موعد ثان لحضور جلسة نظر الطعن يوم', size: _s),
      _in(668, 1027, 596, 'sessionDay', 'يوم الجلسة الثانية', '................'),
      tc(593, 1027, 'الموافق', size: _s),
      _dt(543, 1027, 465, 'sessionDate', 'تاريخ الجلسة الثانية', empty: '/   /  ٢٠م', group: gSession),
      lc(462, 1027, 'الساعة', 'sessionHour', 338, size: _s, inputLabel: 'ساعة الجلسة الثانية', group: gSession),
      tc(948, 1068, 'وذلك بمقر اللجنة المشار إليه بعاليه وذلك لنظر الطعن.', size: _s),
      tc(948, 1109, 'علماً بأنه في حال عدم الحضور سيتم إحالة الخلاف إلى لجنة الطعن المختصة وإخطاركم بذلك في حينه.', size: 15.2),
      tc(640, 1178, 'آملين التكرم بحضوركم أو من يمثلكم قانوناً.', size: 16, bold: true, align: FAlign.center),
      tc(640, 1214, 'وتفضلوا بقبول وافر الاحترام،،', size: 16, bold: true, align: FAlign.center),
      ..._sign(847, 1260, 'مقرر اللجنة', 1312),
      ..._sign(469, 1267, 'رئيس اللجنة', 1318),
    ],
  ],
);

// ---------------- نموذج 4/3 طعن (ص 95) ----------------

const _refReasons = ['عدم التوصل إلى تسوية أوجه الخلاف.', 'انتهاء الميعاد المقرر قانوناً دون البت في الطعن.', 'عدم حضوركم أو حضور من يمثلكم قانوناً جلسة الميعاد الثاني.'];

final formAppealReferral = FormDef(
  id: 'eta-3-4-appeal-referral',
  title: 'إخطار بإحالة الخلاف إلى لجنة الطعن المختصة',
  formNo: 'نموذج رقم (4/3) طعن',
  category: 'الطعن',
  sources: ['95'],
  crop: _crop,
  extraInputs: const [
    _taxInput,
    FInput(key: 'referralReason', label: 'سبب الإحالة', kind: FKind.choice, options: _refReasons, group: gReason),
  ],
  pages: [
    [
      ...letterhead(971, 409, gap: 24, size: 13, xs: [971, 962, 980]),
      const FEmblem(333.5, 382, 85),
      tc(377, 488, 'نموذج رقم ( ٤/٣ ) طعن', size: 13.4, align: FAlign.center),
      const FRect(303, 505, 147, 54, width: 1.3),
      lc(441, 521, 'رقم مرجعي :', 'refNo', 313, size: 13, group: gNotice, inputLabel: 'الرقم المرجعي'),
      tc(441, 546, 'التاريخ :', size: 13),
      _dt(395, 546, 307, 'docDate', 'تاريخ الإخطار', size: 13, empty: '/     /    ٢٠م.', group: gNotice),
      const FRect(303, 564, 147, 50, width: 1.3),
      lc(441, 580, 'رقم الطعن:', 'appealNo', 313, size: 13, group: gAppeal),
      tc(441, 599, 'تاريخ الطعن :', size: 13),
      _dt(373, 599, 306, 'appealDate', 'تاريخ الطعن', size: 13, empty: '/   /  ٢٠م'),
      ..._taxBox(303, 450, 619, 716, first: 632),
      ..._issuer(980, 782, [512, 535, 557], _inner),
      ..._title(648, 636, 'إخطار بإحالة الخلاف إلى لجنة الطعن المختصة', 17.7, 675, 15.7),
      ..._taxpayer(x: 945, x2: 616, end: 640, end2: 327, boxR: 810, c1: 734, c2: 777, c3: 816),
      tc(638, 866, 'تحية طيبة وبعد ،،،', size: 16, bold: true, align: FAlign.center),
      lc(946, 905, 'بالإشارة إلى الطعن المشار إليه بعاليه المقدم من سيادتكم لمأمورية ضرائب :', 'office', 326, size: _s, src: FSrc.office, inputLabel: 'المأمورية', group: gTaxpayer),
      tc(945, 947, 'على نموذج ربط الضريبة رقم (', size: _s),
      _in(785, 947, 717, 'formType', 'رقم نموذج ربط الضريبة', '................', group: gAppeal),
      tc(714, 947, ') عن الفترة : من', size: _s),
      _dt(613, 947, 530, 'periodFrom', 'الفترة من', empty: '/      /      ٢٠م'),
      tc(526, 947, 'إلى', size: _s),
      _dt(498, 947, 402, 'periodTo', 'الفترة إلى', empty: '/      /      ٢٠م'),
      tc(946, 987, 'نتشرف بالإحاطة بأن اللجنة قررت بجلستها المنعقدة بتاريخ', size: _s),
      _dt(608, 987, 526, 'sessionDate', 'تاريخ جلسة اللجنة', empty: '/      /      م', group: gSession),
      tc(520, 987, 'إحالة الطعن للجنة الطعن المختصة', size: _s),
      tc(946, 1028, 'بسبب :', size: _s),
      for (final (i, y) in [1069.0, 1100.0, 1131.0].indexed) ...[
        FMark(929, y - 5.5, 11.5, key: 'referralReason', option: _refReasons[i], width: 1),
        tc(918, y, _refReasons[i], size: _s),
      ],
      tc(638, 1188, 'وتفضلوا بقبول وافر الاحترام،،', size: 16, bold: true, align: FAlign.center),
      ..._sign(840, 1240, 'مقرر اللجنة', 1291),
      ..._sign(451, 1240, 'رئيس اللجنة', 1291),
      const FLineE(379, 1307, 899, 1307, width: 1.2),
      ..._note(929, 911, const [
        (1330, 'يتم الإخطار بكتاب موصى عليه مصحوباً بعلم الوصول أو بأية وسيلة إلكترونية لها حجية في الإثبات قانوناً أو تسليمه نموذج'),
        (1349, 'الإخطار بمقر العمل أو المأمورية بموجب محضر يوقع عليه الممول أو المكلف أو من يمثله.'),
      ], size: 13.5),
    ],
  ],
);

// ---------------- نموذج 5 طعن (ص 98) ----------------

const _to = ['الممول / المكلف', 'مأمورية الضرائب'];
const _toInput = FInput(key: 'addressee', label: 'الإخطار موجه إلى', kind: FKind.choice, options: _to, group: gNotice);

final formAppealCommitteeSession = FormDef(
  id: 'eta-5-appeal-committee-session',
  title: 'إخطار بميعاد جلسة نظر الطعن',
  formNo: 'نموذج رقم (5) طعن',
  category: 'الطعن',
  sources: ['98'],
  crop: const [262, 350, 1012, 1410],
  extraInputs: const [_taxInput, _toInput],
  pages: [
    [
      tc(944, 426, 'جمهورية مصر العربية', size: 13.2, bold: true),
      tc(935, 450, 'وزارة المالية', size: 13.2, bold: true),
      tc(944, 474, 'لجان الطعن الضريبي', size: 13.2, bold: true, underline: true),
      ..._issuer(953, 774, [501, 523, 545], _appealC),
      const FEmblem(348, 360, 62),
      tc(379, 433, 'نموذج رقم ( ٥ ) طعن', size: 13.4, align: FAlign.center),
      const FRect(299, 448, 147, 53, width: 1.3),
      lc(437, 463, 'رقم مرجعي :', 'refNo', 310, size: 13, group: gNotice, inputLabel: 'الرقم المرجعي'),
      tc(437, 488, 'التاريخ :', size: 13),
      _dt(391, 488, 303, 'docDate', 'تاريخ الإخطار', size: 13, empty: '/     /    ٢٠م.', group: gNotice),
      const FRect(299, 508, 147, 35, width: 1.3),
      lc(437, 524, 'رقم الطعن:', 'appealNo', 310, size: 13, group: gAppeal),
      ..._taxBox(299, 446, 549, 647, first: 562),
      ..._title(637, 602, 'إخطار بميعاد جلسة نظر الطعن', 18.3, 640, 15.7),
      const FMark(952, 681.5, 11.5, key: 'addressee', option: 'الممول / المكلف', width: 1),
      const FMark(953, 804, 11.5, key: 'addressee', option: 'مأمورية الضرائب', width: 1),
      ..._taxpayer(x: 940, x2: 612, end: 636, end2: 331, boxR: 805, c1: 687, c2: 729, c3: 769),
      lc(941, 810, 'مأمورية ضرائب :', 'office', 638, size: 13.6, src: FSrc.office, inputLabel: 'المأمورية', group: gTaxpayer),
      tc(660, 858, 'تحية طيبة وبعد ،،،', size: 16, bold: true, align: FAlign.center),
      tc(930, 898, 'بالإشارة إلى قرار اللجنة الداخلية الصادر بتاريخ :', size: 15.2),
      _dt(656, 898, 566, 'innerDecisionDate', 'تاريخ قرار اللجنة الداخلية', size: 15.2, empty: '/      /      ٢٠م.'),
      tc(560, 898, 'بخصوص الطعن على نموذج ربط', size: 15.2),
      tc(930, 938, 'الضريبة رقم (', size: 15.2),
      _in(846, 938, 790, 'formType', 'رقم نموذج ربط الضريبة', '............', size: 15.2, group: gAppeal),
      tc(788, 938, ') عن الفترة : من', size: 15.2),
      _dt(684, 938, 610, 'periodFrom', 'الفترة من', size: 15.2, empty: '/      /   ٢٠ م'),
      tc(607, 938, 'إلى', size: 15.2),
      _dt(580, 938, 506, 'periodTo', 'الفترة إلى', size: 15.2, empty: '/      /   ٢٠ م.'),
      tc(502, 938, 'وإحالة أوجه الخلاف إلى', size: 15.2),
      tc(930, 979, 'لجنة الطعن للفصل فيها.', size: 15.2),
      tc(930, 1020, 'نتشرف بإخطاركم بأنه تم تحديد جلسة لنظر الطعن يوم :', size: _s),
      _in(634, 1020, 572, 'sessionDay', 'يوم الجلسة', '..............'),
      tc(569, 1020, 'الموافق :', size: _s),
      _dt(518, 1020, 444, 'sessionDate', 'تاريخ الجلسة', empty: '/   /  ٢٠م', group: gSession),
      lc(441, 1020, 'الساعة :', 'sessionHour', 322, size: _s, inputLabel: 'ساعة الجلسة', group: gSession),
      tc(930, 1060, 'وذلك بمقر اللجنة المشار إليه بعاليه لنظر أوجه الخلاف المحالة إليها.', size: 15.2),
      tc(930, 1101, 'برجاء التفضل بالحضور أو بتكليف من ترونه للحضور أمام اللجنة مع مراعاة إحضار المستندات اللازمة وإلا', size: 15.2),
      tc(930, 1142, 'فصلت اللجنة في ضوء المستندات المقدمة.', size: 15.2),
      tc(636, 1191, 'وتفضلوا بقبول وافر الاحترام،،', size: 16, bold: true, align: FAlign.center),
      ..._sign(833, 1249, 'أمين سر اللجنة', 1301),
      ..._sign(470, 1253, 'رئيس اللجنة', 1304),
      ..._note(934, 917, const [
        (1342, 'يتم الإخطار بميعاد جلسة نظر الطعن قبل انعقادها بعشرة أيام على الأقل وذلك بكتاب موصى عليه مصحوباً بعلم الوصول أو بأية'),
        (1361, 'وسيلة إلكترونية لها حجية في الإثبات قانوناً أو تسليمه نموذج الإخطار بمقر العمل أو المأمورية بموجب محضر يوقع عليه'),
        (1380, 'الممول أو المكلف أو من يمثله قانوناً.'),
      ], size: 12.9),
    ],
  ],
);

// ---------------- نموذج 1/8 طعن (ص 99) ----------------

final formAppealDecision = FormDef(
  id: 'eta-8-1-appeal-decision-notice',
  title: 'إعلان بقرار لجنة الطعن',
  formNo: 'نموذج رقم (1/8) طعن',
  category: 'الطعن',
  sources: ['99'],
  crop: const [262, 347, 1012, 1407],
  extraInputs: const [
    _taxInput,
    FInput(key: 'addressee', label: 'الإعلان موجه إلى', kind: FKind.choice, options: _to, group: gNotice),
  ],
  pages: [
    [
      tc(957, 408, 'جمهورية مصر العربية', size: 13.2, bold: true),
      tc(936, 432, 'وزارة المالية', size: 13.2, bold: true),
      tc(953, 457, 'لجان الطعن الضريبي', size: 13.2, bold: true, underline: true),
      ..._issuer(961, 781, [500, 522, 544], _appealC),
      const FEmblem(369, 357, 57),
      tc(397, 426, 'نموذج رقم ( ١/٨ ) طعن', size: 13.4, align: FAlign.center),
      const FRect(322, 446, 147, 53, width: 1.3),
      lc(460, 461, 'رقم مرجعي :', 'refNo', 334, size: 13, group: gNotice, inputLabel: 'الرقم المرجعي'),
      tc(460, 487, 'التاريخ :', size: 13),
      _dt(414, 487, 326, 'docDate', 'تاريخ الإعلان', size: 13, empty: '/     /    ٢٠م.', group: gNotice),
      const FRect(322, 506, 147, 33, width: 1.3),
      lc(460, 522, 'رقم الطعن:', 'appealNo', 334, size: 13, group: gAppeal),
      ..._taxBox(322, 469, 545, 642, first: 556),
      ..._title(648, 587, 'إعلان بقـــرار لجنة الطعن', 20.4, 626, 17.6),
      const FMark(956, 674, 11.5, key: 'addressee', option: 'الممول / المكلف', width: 1),
      const FMark(955, 797, 11.5, key: 'addressee', option: 'مأمورية الضرائب', width: 1),
      ..._taxpayer(x: 944, x2: 617, end: 640, end2: 333, boxR: 810, c1: 679, c2: 721, c3: 760),
      lc(944, 803, 'مأمورية ضرائب :', 'office', 640, size: 13.6, src: FSrc.office, inputLabel: 'المأمورية', group: gTaxpayer),
      tc(637, 850, 'تحية طيبة وبعد ،،،', size: 16, bold: true, align: FAlign.center),
      tc(930, 889, 'نتشرف بإعلانكم بقرار لجنة الطعن الصادر بجلسة :', size: 15.2),
      _dt(630, 889, 528, 'sessionDate', 'تاريخ جلسة صدور القرار', size: 15.2, empty: '/      /      ٢٠م،', group: gSession),
      tc(522, 889, 'في الطعن المشار إليه بعاليه وذلك', size: 15.2),
      tc(930, 926, 'عن الفترة : من', size: 15.2),
      _dt(836, 926, 758, 'periodFrom', 'الفترة من', size: 15.2, empty: '/    /     ٢٠م'),
      tc(753, 926, 'إلى', size: 15.2),
      _dt(724, 926, 648, 'periodTo', 'الفترة إلى', size: 15.2, empty: '/    /   ٢٠م.'),
      tc(642, 926, 'وفقاً لما انتهى إليه قرار اللجنة المرفق.', size: 15.2),
      tc(650, 981, 'مرسل برجاء العلم والإحاطة،،', size: 16, bold: true, align: FAlign.center),
      tc(650, 1017, 'وتفضلوا بقبول وافر الاحترام،،', size: 16, bold: true, align: FAlign.center),
      ..._sign(822, 1103, 'أمين سر اللجنة', 1155),
      ..._sign(468, 1104, 'رئيس اللجنة', 1156),
      const FLineE(371, 1231, 892, 1231, width: 1.2),
      ..._note(930, 921, const [
        (1252, 'يتم إعلان كل من المأمورية المختصة والممول / المكلف بالقرار بكتاب موصى عليه مصحوباً بعلم الوصول أو بأية وسيلة'),
        (1272, 'إلكترونية لها حجية في الإثبات قانوناً أو تسليمه القرار بمقر العمل أو المأمورية بموجب محضر يوقع عليه الممول / المكلف أو'),
        (1292, 'من يمثله.'),
      ], size: 12.9),
      ..._note(930, 921, const [(1313, 'الضريبة واجبة الأداء من واقع قرار اللجنة.')], size: 12.9),
      ..._note(930, 921, const [(1335, 'يحق لكل من الممول / المكلف أو المصلحة الطعن على القرار أمام المحكمة المختصة خلال ستين يوماً من تاريخ الإعلان بالقرار.')], size: 12.9),
      ..._note(930, 921, const [(1356, 'لا يمنع الطعن في القرار أمام المحكمة من تحصيل الضريبة أو اتخاذ إجراءات الحجز الإداري لاستيدائها.')], size: 12.9),
    ],
  ],
);

// ---------------- نموذج 1/6 طعن (ص 101) ----------------

List<FE> _settlementBox(double l, double r, double t, double x) => [
  FRect(l, t, r - l, 68, width: 1.3),
  lc(x, t + 14, 'رقم الطعن :', 'appealNo', l + 12, size: 13, group: gAppeal),
  lc(x, t + 34, 'رقم طلب التسوية:', 'settlementNo', l + 5, size: 11.6, group: gAppeal),
  tc(x, t + 54, 'تاريخ طلب التسوية :', size: 10.2, bold: true),
  _dt(x - 81, t + 54, l + 5, 'settlementDate', 'تاريخ طلب التسوية', size: 10.2, empty: '/  /'),
];

final formAppealSuspend = FormDef(
  id: 'eta-6-1-appeal-suspension',
  title: 'إخطار بوقف نظر الطعن لتقديم طلب تسوية أوجه الخلاف',
  formNo: 'نموذج رقم (1/6) طعن',
  category: 'الطعن',
  sources: ['101'],
  crop: _crop,
  extraInputs: const [_taxInput],
  pages: [
    [
      ...letterhead(949, 396, gap: 26, size: 13, xs: [949, 940, 957]),
      const FEmblem(352.5, 382, 85),
      tc(405, 479, 'نموذج رقم ( ١/٦ ) طعن', size: 13.4, align: FAlign.center),
      const FRect(326, 493, 147, 57, width: 1.3),
      lc(464, 509, 'رقم مرجعي:', 'refNo', 337, size: 13, group: gNotice, inputLabel: 'الرقم المرجعي'),
      tc(464, 534, 'التاريخ :', size: 13),
      _dt(418, 534, 330, 'docDate', 'تاريخ الإخطار', size: 13, empty: '/     /    ٢٠م.', group: gNotice),
      ..._settlementBox(326, 473, 555, 464),
      ..._taxBox(326, 473, 628, 727, first: 643, step: 24.4),
      ..._issuer(957, 752, [501, 523, 545, 567], _officeR),
      tc(656, 605, 'إخطار بوقف نظر الطعن', size: 19.4, bold: true, align: FAlign.center),
      tc(656, 645, 'لتقديم طلب تسوية أوجه الخلاف', size: 19.4, bold: true, align: FAlign.center),
      tc(656, 681, 'وفقاً لأحكام قانون الإجراءات الضريبية الموحد', size: 15.7, bold: true, align: FAlign.center),
      lc(945, 738, 'السيد المستشار /  رئيس لجنة الطعن', 'appeal_name', 488, size: 14.8, bold: true, inputLabel: 'لجنة الطعن', group: gCommittee),
      lc(945, 782, 'الكائن مقرهــا :', 'appeal_seat', 488, size: 14.8, bold: true, inputLabel: 'مقر لجنة الطعن', group: gCommittee),
      tc(642, 829, 'تحية طيبة وبعد ،،،', size: 16, bold: true, align: FAlign.center),
      ..._taxpayer(x: 946, x2: 616, end: 641, end2: 339, boxR: 812, c1: 868, c2: 909, c3: 949, name: 'تقدم الممول / المكلف :', nameX: 938),
      tc(948, 990, 'بطلب لتسوية أوجه الخلاف محل الطعن المشار إليه بعاليه  المنظور أمام لجنة الطعن رئاسة سيادتكم.', size: _s),
      tc(948, 1031, 'وذلك عن الفترة : من', size: _s),
      _dt(826, 1031, 748, 'periodFrom', 'الفترة من', empty: '/     /     ٢٠م'),
      tc(743, 1031, 'إلى', size: _s),
      _dt(717, 1031, 632, 'periodTo', 'الفترة إلى', empty: '/     /    ٢٠م.'),
      tc(948, 1072, 'لذا يرجى التوجيه نحو وقف نظر الطعن لحين إخطار سيادتكم بنتيجة بحث طلب التسوية المشار إليه.', size: _s),
      tc(642, 1127, 'برجاء التفضل باتخاذ اللازم قانوناً،،', size: 16, bold: true, align: FAlign.center),
      tc(642, 1159, 'وتفضلوا بقبول وافر الاحترام،،،', size: 16, bold: true, align: FAlign.center),
      ..._sign(466, 1184, 'رئيس المأمورية', 1235),
      const FLineE(380, 1276, 900, 1276, width: 1.2),
      ..._note(946, 929, const [
        (1297, 'على لجنة الطعن بموجب هذا الإخطار وقف نظر الطعن أمامها إلى حين إخطارها من جانب المأمورية بما تم في الطلب في'),
        (1316, 'موعد أقصاه خمسة أيام عمل من تاريخ انتهاء فترة البت المحددة قانوناً بثلاثين يوماً من تاريخ تقديم الطلب – هذا ما لم يكن'),
        (1336, 'الطعن محجوزاً للقرار قبل تاريخ تقديم الطلب.'),
      ], size: 12.9),
    ],
  ],
);

// ---------------- نموذج 3/6 طعن (ص 102) ----------------

const _results = ['تم الاتفاق على تسوية النزاع', 'لم يتم الاتفاق على تسوية النزاع'];

final formAppealSettlementResult = FormDef(
  id: 'eta-6-3-appeal-settlement-result',
  title: 'إخطار بما تم بشأن طلب تسوية أوجه الخلاف',
  formNo: 'نموذج رقم (3/6) طعن',
  category: 'الطعن',
  sources: ['102'],
  crop: _crop,
  extraInputs: const [
    _taxInput,
    FInput(key: 'settlementResult', label: 'نتيجة طلب التسوية', kind: FKind.choice, options: _results, group: gReason),
  ],
  pages: [
    [
      ...letterhead(953, 396, gap: 26, size: 13, xs: [953, 944, 962]),
      const FEmblem(361.5, 382, 85),
      tc(404, 486, 'نموذج رقم ( ٣/٦ ) طعن', size: 13.4, align: FAlign.center),
      const FRect(328, 499, 147, 58, width: 1.3),
      lc(466, 515, 'رقم مرجعي:', 'refNo', 340, size: 13, group: gNotice, inputLabel: 'الرقم المرجعي'),
      tc(466, 541, 'التاريخ :', size: 13),
      _dt(420, 541, 332, 'docDate', 'تاريخ الإخطار', size: 13, empty: '/     /    ٢٠م.', group: gNotice),
      ..._settlementBox(328, 475, 562, 466),
      ..._taxBox(328, 475, 635, 733, first: 649),
      ..._issuer(961, 756, [502, 525, 546, 568], _officeR),
      tc(694, 629, 'إخطار بما تم بشأن طلب تسوية أوجه الخلاف', size: 19.6, bold: true, align: FAlign.center),
      tc(694, 664, 'وفقاً لأحكام قانون الإجراءات الضريبية الموحد', size: 15.7, bold: true, align: FAlign.center),
      lc(947, 715, 'السيد المستشار /  رئيس لجنة الطعن', 'appeal_name', 521, size: 14.8, bold: true, inputLabel: 'لجنة الطعن', group: gCommittee),
      lc(947, 759, 'الكائن مقرهــا :', 'appeal_seat', 521, size: 14.8, bold: true, inputLabel: 'مقر لجنة الطعن', group: gCommittee),
      tc(643, 805, 'تحية طيبة وبعد ،،،', size: 16, bold: true, align: FAlign.center),
      tc(948, 845, 'بالإشارة إلى طلب تسوية أوجه الخلاف محل الطعن والمشار إليهما بعاليه والمنظور أمام لجنة الطعن رئاسة', size: 15.4),
      tc(948, 875, 'سيادتكم والمقدم :', size: 15.4),
      ..._taxpayer(x: 947, x2: 624, end: 646, end2: 353, boxR: 812, c1: 906, c2: 949, c3: 987, name: 'من الممول / المكلف :'),
      tc(948, 1028, 'وذلك عن الفترة : من', size: _s),
      _dt(826, 1028, 748, 'periodFrom', 'الفترة من', empty: '/     /     ٢٠م'),
      tc(743, 1028, 'إلى', size: _s),
      _dt(717, 1028, 632, 'periodTo', 'الفترة إلى', empty: '/     /    ٢٠م.'),
      tc(948, 1069, 'نتشرف بالإحاطة أنه :', size: _s),
      FMark(790, 1062, 13, key: 'settlementResult', option: _results[0], square: true, width: 1.1),
      tc(783, 1069, 'تم الاتفاق مع الممول / المكلف على تسوية النزاع ومرفق لسيادتكم صورة معتمدة', size: _s),
      tc(780, 1099, 'من محضر إثبات التسوية المحرر في هذا الشأن.', size: _s),
      FMark(787, 1122, 13, key: 'settlementResult', option: _results[1], square: true, width: 1.1),
      tc(780, 1129, 'لم يتم الاتفاق مع الممول / المكلف على تسوية النزاع.', size: _s),
      tc(641, 1168, 'برجاء اتخاذ اللازم قانوناً في هذا الشأن،،', size: 16, bold: true, align: FAlign.center),
      tc(641, 1199, 'وتفضلوا بقبول وافر الاحترام،،،', size: 16, bold: true, align: FAlign.center),
      ..._sign(455, 1243, 'رئيس المأمورية', 1294),
      const FLineE(378, 1329, 899, 1329, width: 1.2),
      ..._note(945, 935, const [
        (1351, 'على لجنة الطعن حال إخطارها باتفاق المأمورية والممول / المكلف على تسوية أوجه الخلاف إثبات هذه التسوية في محضر'),
        (1370, 'يوقع من الطرفين ويعد هذا المحضر سنداً تنفيذياً.'),
      ], size: 12.9),
    ],
  ],
);

// ---------------- نموذج 2/6 طعن (ص 103) ----------------

final formAppealSettlementMinutes = FormDef(
  id: 'eta-6-2-appeal-settlement-minutes',
  title: 'محضر إثبات تسوية أوجه خلاف',
  formNo: 'نموذج رقم (2/6) طعن',
  category: 'الطعن',
  sources: ['103'],
  crop: const [262, 378, 1012, 1438],
  years: const [FYears('disputeYears', 'yearFrom', 'yearTo')],
  extraInputs: const [
    _taxInput,
    FInput(key: 'yearFrom', label: 'فترات النزاع من سنة', kind: FKind.year, group: gAppeal),
    FInput(key: 'yearTo', label: 'إلى سنة', kind: FKind.year, group: gAppeal),
  ],
  pages: [
    [
      tc(965, 405, 'جمهورية مصر العربية', size: 13, bold: true),
      tc(940, 429, 'وزارة المالية', size: 13, bold: true),
      tc(959, 454, 'لجان الطعن الضريبي', size: 13, bold: true, underline: true),
      ..._issuer(990, 826, [472, 496, 520], _appealC),
      const FEmblem(480.5, 388, 73),
      tc(365, 393, 'نموذج رقم ( ٢/٦ ) طعن', size: 13.4, align: FAlign.center),
      const FRect(287, 407, 154, 67, width: 1.3),
      lc(432, 422, 'رقم مرجعي:', 'refNo', 298, size: 13, group: gNotice, inputLabel: 'الرقم المرجعي'),
      lc(432, 442, 'رقم طلب التسوية:', 'settlementNo', 292, size: 12, group: gAppeal),
      tc(433, 462, 'تاريخ طلب التسوية :', size: 10.6, bold: true),
      _dt(349, 462, 292, 'settlementDate', 'تاريخ طلب التسوية', size: 10.6, empty: '/  /'),
      const FRect(287, 477, 154, 28, width: 1.3),
      lc(432, 493, 'رقم الطعن:', 'appealNo', 298, size: 13, group: gAppeal),
      ..._taxBox(287, 441, 508, 585, size: 11, d: 11, first: 520, step: 17.6),
      ..._title(637, 505, 'محضر إثبات تسوية أوجه خلاف', 21.2, 544, 16.3),
      // القسم الأول: المأمورية المختصة
      const FRect(287, 591, 706, 553, width: 1.3),
      const FRect(763, 569, 220, 37, width: 1.3, radius: 8),
      tc(873, 587, 'يملأ بمعرفة المأمورية المختصة', size: 14.6, bold: true, align: FAlign.center),
      tc(967, 621, 'إنه في يوم :', size: 14, bold: true),
      _in(894, 621, 802, 'reportDay', 'يوم تحرير المحضر', '....................', size: 14, group: gNotice),
      tc(797, 621, 'الموافق :', size: 14, bold: true),
      _dt(738, 621, 656, 'docDate', 'تاريخ المحضر', size: 14, empty: '/     /    ٢٠م.', group: gNotice),
      tc(652, 621, 'وبناءً على طلب التسوية المؤرخ :', size: 14, bold: true),
      _dt(446, 621, 345, 'settlementDate', 'تاريخ طلب التسوية', size: 14, empty: '/      /     ٢٠م.'),
      tc(967, 651, 'بشأن الطعن المشار إليه بعاليه والمقدم من :', size: 14, bold: true),
      lc(967, 681, 'الممول/المكلف :', 'taxpayer', 641, size: 13.8, src: FSrc.taxpayer, inputLabel: 'اسم الممول / المكلف', group: gTaxpayer),
      tc(622, 681, 'رقم التسجيل الضريبي:', size: 13.8),
      const FSlots(337, 669, 149, 28, key: 'regNo', src: FSrc.regNo, placeholder: '.......... / .......... / .........', size: 13.4, sepSize: 11, group: gTaxpayer),
      lc(967, 711, 'الكيان القانوني :', 'entity', 639, size: 13.8, src: FSrc.entity, group: gTaxpayer),
      lc(622, 711, 'النشاط :', 'activity', 326, size: 13.8, src: FSrc.activity, group: gTaxpayer),
      lc(967, 741, 'العنوان :', 'address', 641, size: 13.8, src: FSrc.address, group: gTaxpayer),
      lc(625, 741, 'رقم التليفون :', 'phone', 328, size: 13.8, src: FSrc.phone, group: gTaxpayer),
      lc(967, 771, 'البريد الإلكتروني :', 'email', 643, size: 13.8, src: FSrc.email, group: gTaxpayer),
      lc(626, 771, 'عن فترات النزاع :', 'disputeYears', 328, size: 13.8, input: false),
      tc(967, 800, 'وفي حضور ممثلي المأمورية :', size: 14.4, bold: true, underline: true),
      lc(954, 830, '١. السيد الأستاذ :', 'rep1', 650, size: 14, bold: true, inputLabel: 'ممثل المأمورية الأول', group: 'ممثلو المأمورية'),
      lc(644, 830, '٢- السيد الأستاذ :', 'rep2', 327, size: 14, bold: true, inputLabel: 'ممثل المأمورية الثاني', group: 'ممثلو المأمورية'),
      lc(954, 859, '٣. السيد الأستاذ :', 'rep3', 650, size: 14, bold: true, inputLabel: 'ممثل المأمورية الثالث', group: 'ممثلو المأمورية'),
      tc(967, 889, 'تم الاتفاق على الآتي :', size: 14.4, bold: true, underline: true),
      const FField('agreement', 'ما تم الاتفاق عليه', 964, 901, 636, size: 13.4, kind: FKind.long, lines: 5, lineGap: 24.3, group: 'الاتفاق'),
      for (var i = 0; i < 5; i++) FDots(964, 328, 916 + 24.3 * i, step: 4, r: 0.8),
      tc(938, 1043, 'توقيع الممول / المكلف أو الممثل القانوني', size: 14, bold: true),
      lc(944, 1069, 'الاســــــم :', 'signerName', 697, size: 13.8, src: FSrc.signerName, inputLabel: 'اسم الموقّع (الممول أو ممثله)', group: 'مقدّم الطلب'),
      lc(944, 1093, 'رقم التوكيل :', 'poaNo', 697, size: 13.8, inputLabel: 'رقم التوكيل', group: 'مقدّم الطلب'),
      lc(944, 1117, 'التـوقيـــع :', '', 697, size: 13.8, input: false),
      const FRect(508, 1037, 90, 90, width: 1.1, radius: 45),
      tc(553, 1073, 'خاتم شعار', size: 13, align: FAlign.center),
      tc(553, 1092, 'الجمهورية', size: 13, align: FAlign.center),
      ..._sign(431, 1050, 'رئيس المأمورية', 1099, w: 126),
      // القسم الثاني: لجنة الطعن المختصة
      const FRect(286, 1170, 704, 262, width: 1.3),
      const FRect(761, 1151, 218, 34, width: 1.3, radius: 8),
      tc(870, 1168, 'يملأ بمعرفة لجنة الطعن المختصة', size: 14.2, bold: true, align: FAlign.center),
      tc(957, 1200, 'إنه في يوم :', size: 14, bold: true),
      _in(884, 1200, 788, 'committeeDay', 'يوم اجتماع اللجنة', '.....................', size: 14, group: gSession),
      tc(782, 1200, 'الموافق', size: 14, bold: true),
      _dt(730, 1200, 630, 'committeeMeeting', 'تاريخ اجتماع اللجنة', size: 14, empty: '/       /      ٢٠م.', group: gSession),
      tc(625, 1200, 'اجتمعت لجنة الطعن بحضور :', size: 14, bold: true),
      const FField('attendees', 'الحاضرون', 963, 1215, 637, size: 13.4, kind: FKind.long, lines: 3, lineGap: 24, group: gSession),
      for (var i = 0; i < 3; i++) FDots(963, 326, 1231 + 24.0 * i, step: 4, r: 0.8),
      tc(966, 1297, 'وتم الاطلاع على تسوية النزاع الموضح بياناتها بعاليه، والمتفق عليها من طرفي الخصومة، وحيث إن تلك التسوية', size: 15.8),
      tc(966, 1322, 'استوفت أركانها الشكلية وخلت من ثمة مخالفات قانونية ، لذا قررت اللجنة إثبات ما ورد بالتسوية المرفقة بهذا', size: 15.8),
      tc(966, 1347, 'المحضر والموقع من طرفيه كما هو موضح بعاليه.', size: 15.8),
      ..._sign(827, 1377, 'أمين سر اللجنة', 1417, w: 88, size: 13.4),
      ..._sign(435, 1376, 'رئيس لجنة الطعن', 1416, w: 85, size: 13.4),
    ],
  ],
);

/// نماذج الطعن الثمانية بترتيب الجرد.
final List<FormDef> appealNotices = [
  formAppealSession,
  formAppealSession2,
  formAppealReferral,
  formAppealCommitteeSession,
  formAppealDecision,
  formAppealSuspend,
  formAppealSettlementMinutes,
  formAppealSettlementResult,
];
