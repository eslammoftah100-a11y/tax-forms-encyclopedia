/// نماذج الحصر والتسجيل التي تصدرها المصلحة (الوقائع المصرية، العدد 123 تابع ج، 3 يونيو 2021، ص 37، 45، 46):
/// 1 حصر، 8/1 تسجيل، 10 تسجيل. النص منقول حرفياً كما طُبع، مع تصحيح الأخطاء الإملائية فقط.
library;

import '../form_dsl.dart';
import 'notice_kit.dart';

// ---------------- نموذج 1 حصر (ص 37، صفحة بالعرض) ----------------

const _bodyKinds = ['عام', 'خاص', 'أعمال', 'حكومة', 'نقابة', 'نادي', 'فرع أجنبي', 'هيئة', 'أخرى'];
const _bodyX = [1266.0, 1237.7, 1200.2, 1160.9, 1118.1, 1085.0, 1052.1, 993.5, 960.7]; // يمين كل كلمة
const _gBody = gTaxpayerN; // الجهة المبلِّغة: أول قسم في شاشة الملء كباقي النماذج
const _srcTop = 517.0, _srcRow = 23.8;

final formSourceData = FormDef(
  id: 'eta-1-source-data',
  title: 'نموذج للبيانات والمعلومات الواردة من المصادر الخارجية',
  formNo: 'نموذج رقم (1) حصر',
  category: 'الحصر والتسجيل',
  dense: true,
  landscape: true,
  sources: ['37'],
  crop: const [370, 250, 1430, 1000],
  extraInputs: const [FInput(key: 'bodyKind', label: 'نوع الجهة', kind: FKind.choice, options: _bodyKinds, group: _gBody)],
  pages: [
    [
      nt(1041, 289, 'نموذج للبيانات والمعلومات الواردة من المصادر الخارجية', 14, b: true),
      nt(1083, 318, 'طبقاً لأحكام المادتين رقم ( ٨ ) ورقم ( ٩ ) من قانون الإجراءات الضريبية الموحد', 12.7, b: true),
      nt(547, 306, 'نموذج رقم ( ١ ) حصر', 14.2),
      nt(1381, 366, 'اسم الجهة/المالك/المنتفع بالعقار', 11.4, b: true),
      ...nFit(1222, 1080, 366, 'bodyName', 'اسم الجهة / المالك / المنتفع بالعقار', 13, row: 30, group: _gBody),
      nt(1058, 366, 'رقم التسجيل', 13.6, b: true),
      FSlots(838, 354, 120, 24, key: 'body_regNo', sep: '/', placeholder: '....... / ....... / .......', size: 13, sepSize: 12, box: false, label: 'رقم التسجيل', group: _gBody),
      nt(805, 368, 'رقم التليفون', 14.4, b: true),
      ni(728, 368, 626, 'body_phone', 'رقم التليفون', 12.4, group: _gBody),
      nt(602, 370, 'رقم الفاكس', 14.3, b: true),
      ni(528, 370, 440, 'bodyFax', 'رقم الفاكس', 12.4, group: _gBody),
      nt(1324, 399, 'العنوان', 14.7, b: true),
      ni(1276, 399, 971, 'bodyAddress', 'العنوان', 13, group: _gBody),
      nt(919, 402, 'البريد الإلكتروني', 15.1, b: true),
      ni(822, 402, 531, 'bodyEmail', 'البريد الإلكتروني', 13, group: _gBody),
      nt(1351, 433, 'نوع الجهة', 13.5, b: true),
      for (final (i, k) in _bodyKinds.indexed) nt(_bodyX[i], 436, i < 8 ? '$k /' : k, 11.8, b: true),
      for (final (i, k) in _bodyKinds.indexed) FMark(_bodyX[i] - 14, 421, 9, key: 'bodyKind', option: k, square: true, width: 0),
      nt(890, 440, 'رقم الصادر', 13.1, b: true),
      ni(828, 440, 738, 'outNo', 'رقم الصادر', 12.4, group: _gBody),
      nt(707, 442, 'تاريخ الصادر', 14.2, b: true),
      nd(618, 442, 498, 'outDate', 'تاريخ الصادر', 12.4, empty: '........ / ........ / ........', group: _gBody),
      // الجدول: إطار سميك مزدوج، ورأس بخط سميك تحته
      const FRect(438, 467, 925, 408, width: 4),
      const FLineE(443, 471, 1358, 471, width: 0.8, pdfOnly: true),
      const FLineE(443, 871, 1358, 871, width: 0.8, pdfOnly: true),
      const FLineE(442, 471, 442, 871, width: 0.8, pdfOnly: true),
      const FLineE(1359, 471, 1359, 871, width: 0.8, pdfOnly: true),
      const FLineE(438, _srcTop, 1363, _srcTop, width: 3),
      const FLineE(438, 496, 706, 496, width: 1),
      for (final x in const [1286.0, 1161.0, 1011.0, 864.0, 803.0, 706.0]) FLineE(x, 467, x, 875, width: 1),
      for (final x in const [643.5, 581.5, 519.0]) FLineE(x, 496, x, 875, width: 1),
      for (var i = 1; i < 15; i++) FLineE(438, _srcTop + _srcRow * i, 1363, _srcTop + _srcRow * i, width: 0.9),
      nc(1324, 491, 'م', 13),
      nc(1223, 491, 'رقم التسجيل', 13),
      nc(1086, 491, 'الاسم / الاسم التجاري', 13),
      nc(937, 491, 'العنوان', 13),
      nc(834, 491, 'التليفون', 12.4),
      nc(755, 491, 'النشاط', 13),
      nc(573, 483, 'بيانات الترخيص / التعامل', 12.6),
      nc(675, 506, 'رقمه', 12.4),
      nc(613, 506, 'تاريخه', 12.4),
      nc(550, 506, 'نوعه', 12.4),
      nc(479, 506, 'الغرض منه', 12.4),
      for (var i = 0; i < 15; i++) ..._srcRowOf(i),
      nt(1340, 896, 'إرشادات', 13.7, b: true),
      nt(1325, 924, '١.', 13),
      nt(1302, 924, 'في تطبيق أحكام المادتين رقم ( ٨ ) ورقم ( ٩ ) من قانون الإجراءات الضريبية الموحد تلتزم الجهات / المالك /المنتفع بالعقار بتقديم الإخطار مستوفياً بكافة البيانات الواردة بعاليه .', 8.4),
      nt(1325, 948, '٢.', 13),
      nt(1302, 948, 'يتم الإخطار في موعد أقصاه نهاية الشهر التالي للشهر الذي صدر فيه الترخيص أو الشهادة.', 8.6),
      nt(1325, 971, '٣.', 13),
      nt(1302, 971, 'في حالة عدم الالتزام تطبق أحكام المادة رقم ( ٦٩ ) من قانون الإجراءات الضريبية الموحد رقم ٢٠٦ لسنة ٢٠٢٠', 9.5),
      nc(525, 908, 'اعتماد الجهة', 14),
      const FDots(592, 458, 942, step: 3.4, r: 0.7),
    ],
  ],
);

List<FE> _srcRowOf(int i) {
  final c = _srcTop + _srcRow * (i + 0.5), p = 's${i + 1}', g = 'الصف ${kRowNames[i]}';
  FField f(double r, double l, String k, String label, double size, {bool fit = true, FKind kind = FKind.text}) =>
      FField('${p}_$k', label, r - 3, nTop(c, size), r - l - 6, size: size, group: g, own: true, fit: fit, lineGap: _srcRow, kind: kind, centerValue: !fit);
  return [
    nc(1324, c, nDigits(i + 1), 12.4),
    FSlots(1163, c - 11, 121, 22, key: '${p}_regNo', sep: '/', placeholder: '....... / ....... / .......', size: 11.6, sepSize: 11, box: false, label: 'رقم التسجيل', group: g),
    f(1161, 1011, 'name', 'الاسم / الاسم التجاري', 11),
    f(1011, 864, 'address', 'العنوان', 11),
    f(864, 803, 'phone', 'التليفون', 8.6, fit: false),
    f(803, 706, 'activity', 'النشاط', 11),
    f(706, 643.5, 'licNo', 'رقم الترخيص / التعامل', 9.6, fit: false),
    f(643.5, 581.5, 'licDate', 'تاريخ الترخيص / التعامل', 9.6, fit: false, kind: FKind.date),
    f(581.5, 519, 'licKind', 'نوع الترخيص / التعامل', 10),
    f(519, 443, 'purpose', 'الغرض منه', 10),
  ];
}

// ---------------- نموذج 8/1 تسجيل (ص 45) ----------------

const _regTaxes = ['ضريبة الدخل', 'ضريبة القيمة المضافة'];
const _refusal = ['عدم استكمال المستندات', 'سلبية نتيجة الزيارة الميدانية'];
const _gReq = 'طلب التسجيل';

final formRegistrationRefusal = FormDef(
  id: 'eta-8-1-registration-refusal',
  title: 'إخطار برفض طلب التسجيل لحين استيفاء البيانات',
  formNo: 'نموذج رقم (8/1) تسجيل',
  category: 'الحصر والتسجيل',
  dense: true,
  sources: ['45'],
  crop: const [262, 366, 1012, 1426],
  extraInputs: const [
    FInput(key: 'taxKind', label: 'نوع الضريبة', kind: FKind.multi, options: _regTaxes, group: _gReq),
    FInput(key: 'refusal', label: 'سبب الرفض', kind: FKind.multi, options: _refusal, group: 'سبب الرفض'),
  ],
  pages: [
    [
      ...nLetter([943, 935, 951], [430, 460, 490]),
      ...nIssuer(951, 713, [516, 538, 560, 583], size: 10.8),
      const FEmblem(361.5, 380, 85),
      nc(409, 487, 'نموذج رقم ( ٨/١ ) تسجيل', 12.3, b: false),
      ...nRefBox(337, 483, 530, 588, c1: 544, c2: 574, dateLabel: 'تاريخ الإخطار :', dateAt: 70, size: 12.6, empty: '/    /    ٢٠م'),
      ...nTaxBox(337, 483, 595, 654, _regTaxes, ys: [608, 637], pad: 13, bold: true),
      nc(655, 632, 'إخطــــــــار', 25),
      nc(654, 680, 'برفض طلب التسجيـــل لحين استيفاء البيانات', 24.3),
      nl(952, 734, 'الاســــم :', 'taxpayer', 507, 15.4, b: true, src: FSrc.taxpayer, group: gTaxpayerN, name: 'الاسم'),
      nl(952, 774, 'العنوان :', 'address', 507, 15.4, b: true, src: FSrc.address, group: gTaxpayerN),
      nc(657, 814, 'تحية طيبة وبعد ،،،', 15.6),
      nt(954, 856, 'نفيد سيادتكم بأنه تم رفض طلبكم رقم', 14.6, b: true),
      ni(729.9, 856, 653.1, 'requestNo', 'رقم الطلب', 14.6, group: _gReq),
      nt(649.2, 856, 'المقدم بتاريخ', 14.6, b: true),
      nd(567.1, 856, 475.8, 'requestDate', 'تاريخ الطلب', 14.6, empty: '   /      /      ٢٠م', group: _gReq),
      nt(471.8, 856, '، والخاص بتسجيلكم', 14.6, b: true),
      nt(954, 886, 'بمصلحة الضرائب المصرية.', 14.5, b: true),
      nt(954, 931, 'وذلك بسبب :-', 15.4),
      FMark(915.5, 958.5, 23, key: 'refusal', option: _refusal[0], width: 1.6),
      nt(894, 965, 'عدم استكمال المستندات الواجب استيفاؤها ولا يمكن التسجيل بدونها وهي كالآتي:', 12, b: true),
      ...nNumbered(873, 849, 487, [1001, 1026, 1050, 1074, 1100], 'doc', 'المستند', 14, group: 'المستندات الناقصة'),
      FMark(916.5, 1126.5, 23, key: 'refusal', option: _refusal[1], width: 1.6),
      nt(896, 1140, 'سلبية نتيجة الزيارة الميدانية لمقر المنشأة لأغراض التحقق من التسجيل وذلك بسبب:', 12.3, b: true),
      ...nNumbered(873, 849, 487, [1177, 1201, 1225, 1249, 1275], 'visit', 'السبب', 14, group: 'نتيجة الزيارة الميدانية'),
      nt(911, 1308, 'ملحوظة : يجب استيفاء البيانات خلال خمسة عشر يوماً من تاريخ الإخطار.', 12.8, b: true),
      nt(939, 1340, 'التاريخ :', 14.8, b: true),
      nd(887, 1340, 806, 'docDate', 'تاريخ الإخطار', 14.8, empty: '/        /    ٢٠م.', input: false),
      nc(419, 1334, 'مدير عام', 14.6),
      ...nSign(420, 1368, 'رئيس المأمورية', 1402, size: 15.4),
    ],
  ],
);

// ---------------- نموذج 10 تسجيل (ص 46) ----------------

const _forcedTaxes = ['بالضريبة على الدخل', 'بالضريبة على القيمة المضافة'];

final formForcedRegistration = FormDef(
  id: 'eta-10-forced-registration',
  title: 'إخطار بالمصادقة أو التسجيل الجبري',
  formNo: 'نموذج رقم (10) تسجيل',
  category: 'الحصر والتسجيل',
  dense: true,
  sources: ['46'],
  crop: const [262, 366, 1012, 1426],
  extraInputs: const [FInput(key: 'taxKind', label: 'نوع الضريبة', kind: FKind.multi, options: _forcedTaxes, group: 'التسجيل الجبري')],
  pages: [
    [
      ...nLetter([951, 943, 958], [398, 428, 458]),
      ...nIssuer(958, 720, [483, 506, 528, 551], size: 10.8),
      const FEmblem(361.5, 386, 85),
      nc(406, 500, 'نموذج رقم ( ١٠ ) تسجيل', 12.8, b: false),
      ...nRefBox(336, 483, 537, 597, c1: 553, c2: 583, dateLabel: 'تاريخ الإخطار :', dateAt: 70, size: 12.6, empty: '/    /    ٢٠م'),
      nc(661, 592, 'إخطــــار', 24),
      nc(660, 637, 'بالمصادقة أو التسجيــل الجبــري', 18.7),
      nl(958, 691, 'اسم الممول:', 'taxpayer', 609, 15, b: true, src: FSrc.taxpayer, group: gTaxpayerN),
      nl(604, 688, 'النشاط :', 'activity', 364, 15, b: true, group: gTaxpayerN),
      nl(958, 728, 'العنـــــوان:', 'address', 607, 15, b: true, src: FSrc.address, group: gTaxpayerN),
      nt(598, 725, 'تاريخ الإخطار :', 15, b: true),
      nd(498, 725, 372, 'docDate', 'تاريخ الإخطار', 15, empty: '/          /          ٢٠م.', input: false),
      nt(958, 767, 'رقم التسجيل الضريبي ( إن وجد ) :', 15.7, b: true),
      nReg(559, 735, 750, 784),
      nt(958, 803, 'نحيط سيادتكم علماً بأن مصلحة الضرائب المصرية بصدد تسجيلكم جبرياً:', 14.1, b: true),
      const FRect(372, 814, 538, 45, width: 2),
      FMark(885, 827, 18, key: 'taxKind', option: _forcedTaxes[0], width: 1.4),
      nt(876, 836, _forcedTaxes[0], 11, b: true),
      FMark(542, 824, 18, key: 'taxKind', option: _forcedTaxes[1], width: 1.4),
      nt(533, 834, _forcedTaxes[1], 11, b: true),
      nt(958, 872, 'وذلك من تاريخ', 14, b: true),
      nd(871.4, 872, 778, 'fromDate', 'من تاريخ', 14, empty: '    /       /       ٢٠م', group: 'التسجيل الجبري'),
      nt(774.2, 872, '، بناءً على البيانات والمعلومات والتعاملات المتاحة وبيانها كالتالي :', 14, b: true),
      ...nNumbered(935, 912, 378, [905, 945, 985, 1026, 1067], 'data', 'البيان', 14.4, group: 'البيانات والتعاملات المتاحة'),
      nt(958, 1118, 'برجاء الحضور إلى مقر المأمورية بالعنوان :', 14.4, b: true),
      ni(726.1, 1118, 462.4, 'office_address', 'عنوان المأمورية', 14.4, input: false),
      nt(458.5, 1118, 'لمصادقة ذلك.', 14.4, b: true),
      nt(957, 1164, 'أو الدخول على موقع المصلحة على شبكة الإنترنت', 13.3, b: true),
      const FText(610, 1147, 'www.eta.gov.eg', size: 22, bold: true, underline: true, align: FAlign.center),
      nt(519, 1162, 'لاستكمال عملية التسجيل.', 12.9, b: true),
      nt(951, 1213, 'وفي حالة عدم تقدمكم بطلب التسجيل سيتم تسجيلكم جبرياً واتخاذ الإجراءات القانونية اللازمة.', 16.1, b: true),
      nc(420, 1257, 'مدير عام', 14.6),
      ...nSign(420, 1291, 'رئيس المأمورية', 1326, size: 15.4),
    ],
  ],
);

final registrationNotices = [formSourceData, formRegistrationRefusal, formForcedRegistration];
