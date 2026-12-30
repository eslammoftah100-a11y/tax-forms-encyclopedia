/// مثال مملوء لكل نموذج جديد (طلبه 2026-12-24 16:46): ينزل في «المحفوظات» مرة واحدة بعد التحديث.
/// لإضافة مثال لنموذج جديد: سطر في [kExamples] بمعرّفه وتاريخ دفعته وقيمه، ولا شيء غيره.
/// كل البيانات مخترعة: لا اسم ولا رقم ولا عنوان حقيقي، لأن التطبيق يُنزَّل من رابط عام.
library;

import '../catalog.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../forms/eta/offset.dart';
import '../forms/eta/simplified.dart';
import '../forms/forms.dart';
import 'examples_audit.dart';
import 'examples_exemptions.dart';
import 'examples_refund.dart';
import 'examples_stamp.dart';
import 'session.dart';
import 'withholding_examples.dart';

/// الدفعات المقدمة، الإصدار 1.5.
final _b1 = DateTime(2026, 12, 24, 12);

/// نماذج التقسيط، الإصدار 1.6.
final _b2 = DateTime(2026, 12, 24, 18);

/// ضريبة الدمغة، الإصدار 1.7 (كل أمثلة 1.7 بوقت واحد، فتظهر بترتيب الفهرس).
final _b3 = DateTime(2026, 12, 24, 21);

/// نماذج لجنة إنهاء المنازعات 1 و4 و5.
final _b4 = DateTime(2026, 12, 24, 23);

/// رد الضريبة والإيصال الإلكتروني، الإصدار 1.9.
final _b5 = DateTime(2026, 12, 25, 12);

/// المقاصة ونماذج القانون 6، الإصدار 1.11.
final _b6 = DateTime(2026, 12, 30, 12);

const _law6 = {'taxpayer': 'شركة المثال للتجارة والتوزيع', 'regNo': '000123456', 'activity': 'تجارة أدوات مكتبية', 'phone': '01000000000', 'office': 'النموذج أول'};
const _law6Form = {..._law6, 'nationalId': '29001010000000', 'building': '5', 'street': 'شارع النموذج', 'district': 'الحي الأول', 'markaz': 'مدينة النموذج', 'governorate': 'القاهرة', 'landline': '0200000000', 'signerName': 'ممثل شركة المثال', 'signDate': '10/1/2027', 'agree': 'أوافق'};

const _committee = {'disp_circle': 'الدائرة النموذجية', 'disp_address': '5 شارع النموذج، مدينة النموذج'};
const _dispute = {'caseNo': '1234', 'caseYear': '2024'};
const _party = {..._who, 'activity': 'تجارة أدوات مكتبية', 'office': 'النموذج أول'};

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

const _debtor = {
  'fileNo': '5/123/456/78/9',
  'taxpayer': 'شركة المثال للتجارة والتوزيع',
  'activity': 'تجارة أدوات مكتبية',
  'address': '10 شارع المثال، مدينة النموذج',
  'office_region': 'النموذج',
  'office_name': 'النموذج أول',
};
const _team = {'officer': 'مأمور المثال', 'reviewer': 'مراجع المثال', 'manager': 'مدير المثال'};

final kExamples = <String, (DateTime, FValues)>{
  ...exemptionExamples,
  kOffsetRequestId: (_b6, kOffsetExample),
  kLaw6RequestId: (_b6, {..._law6Form, 'turnover': '1250000', 'basis': kLaw6Basis.first, 'legalRep': 'ممثل شركة المثال'}),
  kLaw6WithdrawalId: (_b6, {..._law6Form, 'reason': 'رغبة الممول'}),
  kLaw6NoInvoiceId: (_b6, {'taxpayer': 'شركة المثال للتجارة والتوزيع', 'regNo': '000123456', 'activity': 'تجارة أدوات مكتبية', 'phone': '01000000000', 'fromDate': '1/1/2026', 'address': '5 شارع النموذج، مدينة النموذج', 'email': 'info@example.com'}),
  for (final e in refundExamples.entries) e.key: (_b5, e.value),
  ...kAuditExamples,
  for (final e in stampExamples.entries) e.key: (_b3, e.value),
  'eta-dispute-1-court-notice': (
    _b4,
    {..._committee, ..._party, ..._dispute, 'disp_phone': '0200000000', 'disp_fax': '0200000001', 'baseType': 'الأشخاص الاعتبارية', 'addressKind': 'المحكمة', 'court1': 'القضاء الإداري', 'toAddress': 'مدينة النموذج', 'yearFrom': '2018', 'yearTo': '2021', 'docDate': '1/12/2026'},
  ),
  'eta-dispute-4-recommendation': (
    _b4,
    {
      ..._committee,
      ..._party,
      ..._dispute,
      'entity': 'شركة مساهمة',
      'sessionDate': '10/12/2026',
      'sessionDay': 'الخميس',
      'chairman': 'رئيس المثال',
      'councilMember': 'عضو المثال',
      'technicalMember': 'العضو الفني للمثال',
      'yearFrom': '2018',
      'yearTo': '2021',
      'requestNo': '53',
      'requestDate': '1/10/2026',
      'forumName': 'محكمة القضاء الإداري',
      'subject': 'الأشخاص الاعتبارية',
      'agreement': 'أولاً : قبول طلب إنهاء النزاع من الناحية الشكلية.\nثانياً : وفي الموضوع تخفيض الوعاء محل النزاع ليصبح 1500000 جنيه.\nثالثاً : إخطار الجهات المعنية بهذا الاتفاق لحساب الضريبة المستحقة.',
    },
  ),
  'eta-dispute-5-notice': (
    _b4,
    {
      ..._committee,
      ..._party,
      ..._dispute,
      'disp_fax': '0200000001',
      'address': '10 شارع المثال، مدينة النموذج',
      'baseType': 'الأشخاص الاعتبارية',
      'entity': 'شركة مساهمة',
      'result': 'بالاتفاق',
      'requestDate': '1/10/2026',
      'requestNo': '53',
      'requestFrom': 'الممول',
      'forumName': 'محكمة القضاء الإداري',
      'recipients': ['المحكمة المختصة أو لجنة الطعن', 'المأمورية المختصة أو المركز', 'الممول'],
      'judge': 'رئيس محكمة القضاء الإداري',
      'sirTitle': 'رئيس المأمورية',
      'docDate': '12/12/2026',
    },
  ),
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
  // حالة واحدة من المذكرة حتى الإلغاء: رصيد 96000 على 12 قسطاً، كل قسط 8000
  'eta-installment-decision': (
    _b2,
    {
      'office': 'النموذج أول',
      'officeCode': '123',
      'partnerNo': '1',
      'district': 'قسم النموذج',
      'village': 'شياخة المثال',
      'activityCode': '456',
      'serial': '1234',
      'fileTax': 'أرباح تجارية',
      'decisionNo': '25',
      'decisionYear': '2027',
      'taxpayer': 'شركة المثال للتجارة والتوزيع',
      'requestDate': '10/1/2027',
      'yearFrom': '2022',
      'yearTo': '2024',
      'agreementDate': '20/1/2027',
      'total': '96000',
      'count': '12',
      'schedule': '12 قسطاً شهرياً متساوياً، قيمة كل قسط 8000 جنيه.\nالقسط الأول في 1/2/2027، والقسط الأخير في 1/1/2028.',
      'firstDue': '1/2/2027',
      'nextDue': 'يوم 1',
      'docDate': '21/1/2027',
      ..._team,
    },
  ),
  'eta-installment-1-memo': (
    _b2,
    {
      ..._debtor,
      'requestDate': '10/1/2027',
      'a1_years': '2022 / 2023',
      'a1_date': '15/11/2026',
      'a1_tax': '70000',
      'a1_paid': '10000',
      'a1_rest': '60000',
      'a2_years': '2024',
      'a2_date': '1/12/2026',
      'a2_tax': '50000',
      'a2_paid': '14000',
      'a2_rest': '36000',
      'profits': '2023: 90000\n2024: 100000\n2025: 110000',
      'movables': '45000',
      'property': '150000',
      'turnover': '2023: 900000\n2024: 950000\n2025: 990000',
      'wealth': 'لا توجد بيانات أخرى',
      'reasons': 'سداد 24000 جنيه من المستحق، والانتظام في تقديم الإقرارات.\nقيمة المحجوزات تغطي الرصيد المطلوب تقسيطه.',
      'docDate': '15/1/2027',
      ..._team,
    },
  ),
  'eta-installment-3-agreement': (
    _b2,
    {
      ..._debtor,
      'requestDate': '10/1/2027',
      'taxes': '96000',
      'yearsCount': '3',
      'claimDate': '1/12/2026',
      'proposed': '8000',
      'count': '12',
      'amount': '8000',
      'firstDue': '1/2/2027',
      'nextDue': 'اليوم الأول من كل شهر',
      'signerName': 'ممثل شركة المثال',
      'signerRole': 'الممثل القانوني للشركة',
      ..._team,
    },
  ),
  'eta-installment-5-warning': (
    _b2,
    {
      ..._debtor,
      'agreementDate': '20/1/2027',
      'lateAmount': '24000',
      'lateCount': '3',
      'docDate': '10/7/2027',
      ..._team,
    },
  ),
  'eta-installment-7-cancel': (
    _b2,
    {
      ..._debtor,
      'decisionNo': '25 / 2027',
      'agreementDate': '20/1/2027',
      'yearFrom': '2022',
      'yearTo': '2024',
      'taxAmount': '96000',
      'warningDate': '10/7/2027',
      'docDate': '1/8/2027',
    },
  ),
  ...withholdingExamples,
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
