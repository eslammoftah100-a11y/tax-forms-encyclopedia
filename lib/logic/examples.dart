/// مثال مملوء لكل نموذج جديد (طلبه 2026-12-24 16:46): ينزل في «المحفوظات» مرة واحدة بعد التحديث.
/// لإضافة مثال لنموذج جديد: سطر في [kExamples] بمعرّفه وتاريخ دفعته وقيمه، ولا شيء غيره.
/// كل البيانات مخترعة: لا اسم ولا رقم ولا عنوان حقيقي، لأن التطبيق يُنزَّل من رابط عام.
library;

import '../catalog.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../forms/forms.dart';
import 'session.dart';

/// الدفعات المقدمة، الإصدار 1.5.
final _b1 = DateTime(2026, 12, 24, 12);

const _who = {'regNo': '000123456', 'fileNo': '5/123/456/78/9', 'taxpayer': 'شركة المثال للتجارة والتوزيع'};
const _by = {
  ..._who,
  'activity': 'تجارة أدوات مكتبية',
  'address': '10 شارع المثال، مدينة النموذج',
  'phone': '01000000000',
  'fax': '0200000000',
  'email': 'info@example.com',
  'office': 'النموذج أول',
  'signerName': 'ممثل شركة المثال',
};
const _to = {
  ..._who,
  'address': '10 شارع المثال، مدينة النموذج',
  'office_region': 'النموذج',
  'office_name': 'النموذج أول',
  'office_address': '5 شارع النموذج، مدينة النموذج',
  'office_phone': '0200000000',
  'office_fax': '0200000',
  'office_email': 'office@example.com',
};

final kExamples = <String, (DateTime, FValues)>{
  'eta-advance-1-request': (
    _b1,
    {
      ..._by,
      'refNo': '145',
      'docDate': '15/11/2026',
      'periodFrom': '1/1/2027',
      'periodTo': '31/12/2027',
      // (أ) أو (ب): المثال على (أ)، فتبقى (ب) فارغة كما في الطلب الحقيقي
      'taxLast': '100000',
      'sixty': '60000',
      'pay1Date': '30/6/2027',
      'pay1': '20000',
      'pay2Date': '30/9/2027',
      'pay2': '20000',
      'pay3Date': '31/12/2027',
      'pay3': '20000',
    },
  ),
  'eta-advance-2-approval': (
    _b1,
    {
      ..._to,
      'activity': 'تجارة أدوات مكتبية',
      'refNo': '210',
      'docDate': '1/12/2026',
      'requestNo': '145',
      'requestDate': '15/11/2026',
      'periodFrom': '1/1/2027',
      'periodTo': '31/12/2027',
      'signDate': '1/12/2026',
    },
  ),
  'eta-advance-3-change': (
    _b1,
    {
      ..._by,
      'refNo': '312',
      'docDate': '10/10/2027',
      'taxPeriod': '2027',
      'requestNo': '145',
      'requestDate': '15/11/2026',
      'approvalNo': '210',
      'approvalDate': '1/12/2026',
      'change': 'تخفيض قيمة القسط الثالث',
      'reason1': 'تخفيض قيمة القسط الثالث من 20000 جنيه إلى 10000 جنيه.',
      'reason2': 'انخفاض المبيعات خلال النصف الثاني من عام 2027 عن المتوقع.',
      'reason3': 'توقف أحد فروع الشركة عن العمل مؤقتاً لأعمال الصيانة.',
      'reason4': 'زيادة تكلفة الشراء والنقل مقارنة بالفترة السابقة.',
      'reason5': 'مرفق بيان بالإيرادات والمصروفات حتى نهاية سبتمبر 2027.',
      'signDate': '10/10/2027',
    },
  ),
  'eta-advance-4-withdrawal': (
    _b1,
    {
      ..._by,
      'fileNoExt': '123',
      'refNo': '87',
      'docDate': '15/1/2028',
      'taxPeriod': '2028',
      'approvalNo': '210',
      'approvalDate': '1/12/2026',
      'appliedFrom': '1/1/2027',
      'appliedTo': '31/12/2027',
      'signDate': '15/1/2028',
    },
  ),
  'eta-advance-5-refusal': (
    _b1,
    {
      ..._to,
      'refNo': '95',
      'docDate': '1/2/2028',
      'taxPeriod': '2028',
      'requestNo': '87',
      'requestDate': '15/1/2028',
      'reason1': 'عدم إرفاق بيان بالدفعات السابقة.',
      'reason2': 'عدم إرفاق مستندات سداد الدفعة الثالثة.',
      'reason3': 'اختلاف رقم الموافقة المدون بالطلب عن المقيد بالمأمورية.',
      'reason4': 'عدم تقديم البطاقة الضريبية مع الطلب.',
      'signDate': '1/2/2028',
    },
  ),
  'eta-advance-6-exemption': (
    _b1,
    {
      ..._to,
      'activity': 'تجارة أدوات مكتبية',
      'refNo': '130',
      'docDate': '1/3/2029',
      'approvalNo': '210',
      'approvalDate': '1/12/2026',
      'clause': '١',
      'signDate': '1/3/2029',
    },
  ),
  'eta-advance-7-cancel': (
    _b1,
    {
      ..._to,
      'refNo': '160',
      'docDate': '1/5/2028',
      'approvalNo': '210',
      'approvalDate': '1/12/2026',
      'periodFrom': '1/1/2028',
      'signDate': '1/5/2028',
    },
  ),
};

/// ما نزل من الأمثلة على هذا الجهاز؛ فالمحذوف منها لا يعود عند الفتح ولا مع التحديث.
const kExamplesDone = 'examples';

/// ينزل ما لم ينزل من قبل، ولا يمس نموذجاً موجوداً ولا ما في السلة.
Future<void> addExamples(AppStore s) async {
  final done = {for (final x in (s.settings[kExamplesDone] as List? ?? const [])) '$x'};
  final due = [for (final c in catalog) if (c.def case final d? when kExamples.containsKey(d.id) && !done.contains(d.id)) d];
  if (due.isEmpty) return;
  final have = {for (final f in s.forms) f.id, for (final t in s.trash) t.id};
  final l = [
    for (final (n, d) in due.indexed)
      if (kExamples[d.id] case (final day, final v)? when !have.contains('$kExamplePre${d.id}'))
        // دقيقة بين كل مثالين، فتظهر بترتيب الفهرس
        if (day.subtract(Duration(minutes: n)) case final at) SavedForm(id: '$kExamplePre${d.id}', formId: d.id, title: savedTitle(d, v), values: {...v}, createdAt: at, updatedAt: at),
  ];
  if (l.isNotEmpty) await s.saveForms(l);
  await s.setSetting(kExamplesDone, [...done, for (final d in due) d.id]);
}
