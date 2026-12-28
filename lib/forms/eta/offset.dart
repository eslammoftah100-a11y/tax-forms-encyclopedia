/// نموذج رقم (1) مقاصة: طلب إجراء مقاصة (أصله أرسله أستاذ إسلام 2026-12-28).
/// اعتمده 2026-12-28. لم يُضف إلى الفهرس بعد: يُضاف مع باقي نماذج الدفعة بأمره، في «حسابات الممولين» بموضوع «المقاصة».
/// المواضع ببكسل الأصل بعد تعديل ميله، بعرض 1274.
library;

import '../form_dsl.dart';
import 'notice_kit.dart';

const kOffsetRequestId = 'eta-offset-1-request';

const _gReq = 'بيانات الطلب', _gTp = 'بيانات الممول', _gBal = 'الرصيد الدائن', _gDebt = 'المديونية المطلوب تسويتها';
const _s = 18.5, _r = 1113.0, _dr = 917.0, _dl = 92.0;

/// خانة على سطر نقط يستقر تحت سطر مركزه [c].
List<FE> _line(double x, double xl, double c, String key, String label, {String group = _gTp, FKind kind = FKind.text, FSrc src = FSrc.none}) => [
  onDots(x, xl, c + 9, key, label, _s, group: group, kind: kind, src: src),
  FDots(x, xl, c + 9, step: 4.2, r: 0.8),
];

/// سطر ضريبة: العنوان، ثم «بمبلغ»، ثم «عن فترات/سنوات».
List<FE> _taxRow(double c, String label, String key, String name, String when, String whenName) => [
  nt(_r, c, label, _s, b: true),
  nt(854, c, 'بمبلــــــغ :', _s, b: true),
  ..._line(736, 563, c, '${key}Amount', 'مبلغ $name', group: _gDebt, kind: FKind.amount),
  nt(535, c, when, _s, b: true),
  ..._line(368, _dl, c, '$key${whenName == 'فترات' ? 'Periods' : 'Years'}', '$whenName $name', group: _gDebt),
];

final formOffsetRequest = FormDef(
  id: kOffsetRequestId,
  title: 'طلب إجراء مقاصة',
  formNo: 'نموذج رقم (١) مقاصة',
  category: 'حسابات الممولين',
  dense: true,
  dotScale: 1.6,
  crop: const [2, -4, 1196, 1684],
  pages: [
    [
      const FRect(30, 58, 1138, 1564, width: 5),
      const FEmblem(933, 110, 150),
      // مربع رقم النموذج
      const FRect(84, 122, 282, 103, width: 1.6),
      const FLineE(84, 160, 366, 160, width: 1.2),
      const FLineE(84, 193, 366, 193, width: 1.2),
      nc(225, 141, 'نموذج رقم (١) مقاصة', 18),
      nl(357, 177, 'رقم الطلب :', 'requestNo', 94, 15.5, b: true, name: 'رقم الطلب', group: _gReq),
      nt(357, 209, 'تاريخ الطلب :', 15.5, b: true),
      nd(262, 209, 94, 'docDate', 'تاريخ الطلب', 15.5, empty: '....... / ....... / .......', group: _gReq),
      // العنوان
      const FRect(470, 316, 288, 92, width: 1.8),
      nc(614, 362, 'طلب إجراء مقاصة', 30),

      nt(_r, 447, 'المأمـــــــــورية :', _s, b: true),
      ..._line(_dr, _dl, 447, 'office', 'المأمورية', group: _gReq, src: FSrc.office),
      nt(_r, 495, 'رقم التسجيـــل :', _s, b: true),
      const FSlots(704, 483, 213, 24, key: 'regNo', sep: '/', placeholder: '....... / ....... / .......', size: _s, sepSize: 18, box: false, label: 'رقم التسجيل', src: FSrc.regNo, group: _gTp),
      nt(586, 495, 'رقم الملـــــــف :', _s, b: true),
      ..._line(423, _dl, 495, 'fileNo', 'رقم الملف', src: FSrc.fileNo),
      nt(_r, 544, 'اسم الممول/ المكلف :', _s, b: true),
      ..._line(_dr, _dl, 544, 'taxpayer', 'اسم الممول / المكلف', src: FSrc.taxpayer),
      nt(_r, 592, 'العنـــــــــــوان :', _s, b: true),
      ..._line(_dr, _dl, 592, 'address', 'العنوان', src: FSrc.address),
      nt(_r, 642, 'رقم التليفــــون :', _s, b: true),
      ..._line(_dr, 611, 642, 'phone', 'رقم التليفون', src: FSrc.phone, kind: FKind.number),
      nt(586, 642, 'البريد الإلكتــروني :', _s, b: true),
      ..._line(423, _dl, 642, 'email', 'البريد الإلكتروني', src: FSrc.email),
      nt(_r, 690, 'صفة مقدم الطلب :', _s, b: true),
      ..._line(_dr, 611, 690, 'signerRole', 'صفة مقدم الطلب', group: _gReq, src: FSrc.signerRole),
      nt(586, 690, 'رقم التوكيـــــــل :', _s, b: true),
      ..._line(423, _dl, 690, 'poaNo', 'رقم التوكيل', group: _gReq),

      nt(_r, 738, 'قيمة الرصيد الدائن المطلوب إجراء المقاصة له :', _s, b: true),
      ..._line(755, 175, 738, 'creditAmount', 'قيمة الرصيد الدائن', group: _gBal, kind: FKind.amount),
      nt(_r, 786, 'السنة المالية / الفترة الضريبية الظاهر بها الرصيــد الدائن :', _s, b: true),
      ..._line(678, 88, 786, 'creditPeriod', 'السنة المالية / الفترة الضريبية', group: _gBal),
      nt(_r, 834, 'نوع الضريبة المطلوب تسويتها من الرصـــــــــيد الدائن :', _s, b: true),
      ..._line(678, 88, 834, 'settleTax', 'نوع الضريبة المطلوب تسويتها', group: _gBal),
      nt(_r, 882, 'قيمة المديونية المطلوبة تسويتها من الرصـــــــيد الدائن :', _s, b: true),
      ..._line(678, 88, 882, 'debtAmount', 'قيمة المديونية المطلوب تسويتها', group: _gDebt, kind: FKind.amount),
      nt(_r, 929, 'وهي عبارة عن :-', _s, b: true, u: true),

      ..._taxRow(977, 'ضريبة (القيمة المضافة/ جدول) :', 'vat', 'القيمة المضافة / الجدول', 'عن فـــــــترات :', 'فترات'),
      ..._taxRow(1025, 'ضـريبة الدخــــــــــل :', 'income', 'ضريبة الدخل', 'عن ســـــــنوات :', 'سنوات'),
      nt(_r, 1074, 'وتتضمــــــــــــــــن :', _s, b: true),
      nt(901, 1074, '(ض. أرباح تجارية وصناعية – ض. التصرفات العقارية – ض. الثروة العقارية – ض. المهن الحرة) .', 17, b: true),
      ..._taxRow(1122, 'ضـريبة كسب العمــــل :', 'salary', 'ضريبة كسب العمل', 'عن ســـــــنوات :', 'سنوات'),
      ..._taxRow(1170, 'ضـريبة الدمغـــــــــة :', 'stamp', 'ضريبة الدمغة', 'عن ســـــــنوات :', 'سنوات'),

      // الإقرار
      const FRect(265, 1236, 713, 134, width: 2),
      nc(621, 1269, 'إقرار الممول / المسجل بصحة البيانات', 23),
      nc(621, 1322, 'أقر أنا الممول / المسجل مقدم الطلب بعاليه بصحة البيانات الواردة بهذا الطلب', 21),

      nc(300, 1447, 'عن المنشأة (الاسم ثلاثي)', 21),
      nt(436, 1491, 'التوقيع', 21, b: true),
      const FDots(358, 158, 1499, step: 4.2, r: 0.8),
      const FField('signerName', 'اسم مقدم الطلب (ثلاثي)', 420, 1516, 320, size: _s, group: _gReq, src: FSrc.signerName, centerValue: true),
    ],
  ],
);

/// مثال ببيانات وهمية (ينزل في «المحفوظات» عند إضافة النموذج).
const kOffsetExample = <String, String>{
  'requestNo': '125 / 2027',
  'docDate': '10/1/2027',
  'office': 'النموذج أول',
  'regNo': '000-123-456',
  'fileNo': '5/1234/56',
  'taxpayer': 'شركة المثال للتجارة والتوزيع',
  'address': '5 شارع النموذج، مدينة النموذج',
  'phone': '01000000000',
  'email': 'info@example.com',
  'signerRole': 'وكيل عن الممول',
  'poaNo': '123 ب لسنة 2026',
  'creditAmount': '250000',
  'creditPeriod': 'السنة المالية 2025',
  'settleTax': 'القيمة المضافة والدخل وكسب العمل والدمغة',
  'debtAmount': '180000',
  'vatAmount': '60000',
  'vatPeriods': 'من 1/2026 إلى 6/2026',
  'incomeAmount': '80000',
  'incomeYears': '2023 ، 2024',
  'salaryAmount': '30000',
  'salaryYears': '2024',
  'stampAmount': '10000',
  'stampYears': '2023 ، 2024',
  'signerName': 'محمد أحمد علي',
};
