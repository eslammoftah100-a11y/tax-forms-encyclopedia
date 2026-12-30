/// فهرس الموسوعة: 106 نماذج في إحدى عشرة مجموعة، والمتاح منها في هذه النسخة.
library;

import 'forms/eta/advance_payments.dart';
import 'forms/eta/appeal.dart';
import 'forms/eta/appeal_notices.dart';
import 'forms/eta/assessment_notices.dart';
import 'forms/eta/audit_decisions.dart';
import 'forms/eta/audit_notices.dart';
import 'forms/eta/audit_reports.dart';
import 'forms/eta/collection_notices.dart';
import 'forms/eta/registration_notices.dart';
import 'forms/eta/cessation.dart';
import 'forms/eta/clearance.dart';
import 'forms/eta/data_change.dart';
import 'forms/eta/dispute.dart';
import 'forms/eta/dispute_committee.dart';
import 'forms/eta/ereceipt.dart';
import 'forms/eta/refund.dart';
import 'forms/eta/exemptions.dart';
import 'forms/eta/field_visit.dart';
import 'forms/eta/installments.dart';
import 'forms/eta/legal_entities.dart';
import 'forms/eta/natural_persons.dart';
import 'forms/eta/offset.dart';
import 'forms/eta/renew.dart';
import 'forms/eta/replacement.dart';
import 'forms/eta/settlement.dart';
import 'forms/eta/simplified.dart';
import 'forms/eta/stamp_tax.dart';
import 'forms/eta/withholding.dart';
import 'forms/eta/writeoff.dart';
import 'forms/form_dsl.dart';

enum FormGroup {
  registration('الحصر والتسجيل', 'حصر الممولين وبطاقات التسجيل وتعديل بياناتها'),
  audit('الفحص والربط', 'إخطارات الفحص والزيارات ونماذج ربط الضريبة'),
  appeal('الطعن', 'جلسات اللجان والإحالة والقرارات وتسوية أوجه الخلاف'),
  disputes('إنهاء المنازعات الضريبية', 'طلب الإنهاء وإخطارات لجنة إنهاء المنازعات وتوصيتها'),
  collection('التحصيل والحجز', 'المطالبات والحجز الإداري والتقسيط'),
  accounts('حسابات الممولين', 'الموقف الضريبي وبراءة الذمة'),
  advance('الدفعات المقدمة', 'طلب النظام والموافقة عليه وتعديله والعدول عنه وإلغاؤه'),
  withholding('الخصم والتحصيل', 'توريد ما تم حجزه تحت حساب الضريبة وتسويته'),
  exempt('الإعفاءات', 'طلبات الإعفاء من ضريبة القيمة المضافة ومذكراتها وشهاداتها'),
  refund('رد الضريبة', 'الإقرار والشهادة وبيانات المستندات المؤيدة لطلب الرد'),
  simplified('القانون 6 لسنة 2025', 'المحاسبة بالنظام المبسط والعودة للنظام الأصلي وإقرار عدم وجود تعاملات');

  const FormGroup(this.title, this.about);
  final String title, about;
}

/// نموذج في الفهرس. [def] فارغ = لم يُضف بعد.
class CatalogItem {
  const CatalogItem(this.group, this.no, this.title, this.gazettePages, {this.def, this.pages = 1, this.topic = ''});
  final FormGroup group;
  final String no; // «2 طعن»
  final String title;
  final String gazettePages; // صفحات الوقائع المصرية
  final int pages;
  /// موضوع النموذج داخل مجموعته: نماذج الموضوع الواحد وراء بعضها تحت عنوانه (قراره 2026-12-24 17:16).
  final String topic;
  final FormDef? def;
  bool get ready => def != null;
}

/// «2 طعن» ← «نموذج 2 طعن». ما لا رقم له يُكتب كما هو.
/// نماذج التقسيط مطبوع عليها «استمارة رقم».
String noLabel(CatalogItem c) => RegExp(r'^\d').hasMatch(c.no) ? '${c.no.endsWith(' تقسيط') ? 'استمارة' : 'نموذج'} ${c.no}' : c.no;

const _r = FormGroup.registration, _u = FormGroup.audit, _a = FormGroup.appeal, _x = FormGroup.disputes, _c = FormGroup.collection, _m = FormGroup.accounts, _d = FormGroup.advance, _w = FormGroup.withholding, _e = FormGroup.exempt, _f = FormGroup.refund, _s = FormGroup.simplified;

/// الأرقام الفرعية مكتوبة بترتيبها المطبوع في الأصل.
final List<CatalogItem> catalog = [
  // أولاً: الحصر والتسجيل
  CatalogItem(_r, '1 حصر', 'نموذج للبيانات والمعلومات الواردة من المصادر الخارجية', '37', def: formSourceData, topic: 'الحصر'),
  CatalogItem(_r, '1 تسجيل', 'طلب تسجيل الأشخاص الطبيعيين', '41–42', pages: 2, def: formNaturalPersons, topic: 'التسجيل'),
  CatalogItem(_r, '2 تسجيل', 'طلب تسجيل الأشخاص الاعتبارية', '43–44', pages: 2, def: formLegalEntities, topic: 'التسجيل'),
  CatalogItem(_r, '8/1 تسجيل', 'إخطار برفض طلب التسجيل لحين استيفاء البيانات', '45', def: formRegistrationRefusal, topic: 'التسجيل'),
  CatalogItem(_r, '10 تسجيل', 'إخطار بالمصادقة أو التسجيل الجبري', '46', def: formForcedRegistration, topic: 'التسجيل'),
  CatalogItem(_r, '4 تسجيل', 'طلب استخراج بدل فاقد / تالف من البطاقة الضريبية', '49', def: formReplacement, topic: 'البطاقة الضريبية'),
  CatalogItem(_r, '5 تسجيل', 'طلب تجديد البطاقة الضريبية / شهادة التسجيل', '48', def: formRenew, topic: 'البطاقة الضريبية'),
  CatalogItem(_r, '6 تسجيل', 'طلب تعديل بيانات تسجيل', '47', def: formDataChange, topic: 'تعديل البيانات والتوقف'),
  CatalogItem(_r, '25 توقف', 'إخطار بالتوقف عن النشاط', '', def: formCessation, topic: 'تعديل البيانات والتوقف'),
  CatalogItem(_r, 'تفويض تسجيل إلكتروني', 'تفويض بالتسجيل في منظومة (الفاتورة / الإيصال) الإلكترونية', '', def: formReceiptAuth, topic: 'الإيصال الإلكتروني'),
  CatalogItem(_r, 'طلب انضمام تطوعي', 'طلب تطوعي للانضمام لمنظومة الإيصال الإلكتروني', '', def: formReceiptJoin, topic: 'الإيصال الإلكتروني'),
  // ثانياً: الفحص والربط
  CatalogItem(_u, '4 فحص', 'إخطار بموعد الفحص المكتبي / الميداني', '62', def: formAuditDate, topic: 'مواعيد الفحص والزيارات'),
  CatalogItem(_u, '1/4 فحص', 'طلب إلغاء / مد تاريخ الزيارة الميدانية', '64', def: formFieldVisit, topic: 'مواعيد الفحص والزيارات'),
  CatalogItem(_u, '2/4 فحص', 'إخطار نتيجة طلب مد تاريخ الزيارة', '65', def: formVisitResult, topic: 'مواعيد الفحص والزيارات'),
  CatalogItem(_u, '3/4 فحص', 'إخطار تجهيز المستندات', '63', def: formPrepareDocs, topic: 'مواعيد الفحص والزيارات'),
  CatalogItem(_u, '7 فحص', 'تقرير فحص حسابات', '', pages: 16, def: formAuditReport, topic: 'تقارير الفحص'),
  CatalogItem(_u, '1/7 فحص', 'تقرير فحص تقديري', '', pages: 10, def: formEstimateReport, topic: 'تقارير الفحص'),
  CatalogItem(_u, '3/7 فحص', 'تقرير التفتيش لضريبة الدمغة', '', pages: 3, def: formStampInspection, topic: 'تقارير الفحص'),
  CatalogItem(_u, '3/10 فحص', 'قرار إلغاء ربط وعاء', '', def: formAuditCancel, topic: 'قرارات بعد الفحص'),
  CatalogItem(_u, '4/10 فحص', 'إخطار شعبة الحجز لتنفيذ القرار', '', def: formAuditExecution, topic: 'قرارات بعد الفحص'),
  CatalogItem(_u, '5/7 فحص', 'إخطار بسداد ضريبة سيارة', '38', def: formCarTax, topic: 'السداد والمطالبة'),
  CatalogItem(_u, '11 فحص', 'مطالبة (فحص حسابات الخصم والتحصيل)', '40', def: formWithholdingClaim, topic: 'السداد والمطالبة'),
  CatalogItem(_u, '14 فحص', 'إخطار بتقدير ضريبة القيمة المضافة لعدم تقديم الإقرار', '78', def: formVatEstimate, topic: 'ضريبة القيمة المضافة'),
  CatalogItem(_u, '15 فحص', 'إخطار بتعديل إقرار القيمة المضافة', '79', def: formVatAdjust, topic: 'ضريبة القيمة المضافة'),
  CatalogItem(_u, '1/14 فحص', 'إخطار بعناصر الربط الإضافية (عدم تقديم الإقرار)', '84', def: formVatExtra14, topic: 'ضريبة القيمة المضافة'),
  CatalogItem(_u, '1/15 فحص', 'إخطار بعناصر الربط الإضافية (تقديم الإقرار)', '85', def: formVatExtra15, topic: 'ضريبة القيمة المضافة'),
  CatalogItem(_u, '19 ضريبة', 'إخطار بعناصر ربط الضريبة وقيمتها', '66–75', pages: 10, def: formTax19, topic: 'ربط الضريبة'),
  CatalogItem(_u, '19 ضريبة مكرر', 'إخطار بعناصر الربط الإضافي', '80–81', pages: 2, def: formTax19Extra, topic: 'ربط الضريبة'),
  for (final (no, d) in stampForms) CatalogItem(_u, '$no دمغة', d.title, '', pages: d.pages.length, def: d, topic: 'ضريبة الدمغة'),
  CatalogItem(_u, '19 ض دمغة', 'إخطار بعناصر ربط الضريبة وقيمة التعامل وأسس التقدير', '76–77', pages: 2, def: formStamp19, topic: 'ضريبة الدمغة'),
  CatalogItem(_u, '19 ض دمغة مكرر', 'إخطار بعناصر الربط الإضافي (دمغة)', '82–83', pages: 2, def: formStamp19Extra, topic: 'ضريبة الدمغة'),
  CatalogItem(_u, '38 مرتبات', 'إخطار بفروق ضريبة المرتبات وما في حكمها الناتجة عن الفحص', '96', def: formPayroll38, topic: 'ضريبة المرتبات'),
  // ثالثاً: الطعن
  CatalogItem(_a, '1 طعن', 'صحيفة طعن', '', def: formAppeal, topic: 'صحيفة الطعن'),
  CatalogItem(_a, '2 طعن', 'إخطار بالحضور لجلسة نظر الطعن', '94', def: formAppealSession, topic: 'اللجنة الداخلية'),
  CatalogItem(_a, '3/2 طعن', 'إخطار ثان بالحضور لجلسة نظر الطعن', '97', def: formAppealSession2, topic: 'اللجنة الداخلية'),
  CatalogItem(_a, '4/3 طعن', 'إخطار بإحالة الخلاف إلى لجنة الطعن المختصة', '95', def: formAppealReferral, topic: 'اللجنة الداخلية'),
  CatalogItem(_a, '5 طعن', 'إخطار بميعاد جلسة نظر الطعن', '98', def: formAppealCommitteeSession, topic: 'لجنة الطعن'),
  CatalogItem(_a, '1/8 طعن', 'إعلان بقرار لجنة الطعن', '99', def: formAppealDecision, topic: 'لجنة الطعن'),
  CatalogItem(_a, '6 طعن', 'طلب تسوية أوجه الخلاف', '100', def: formSettlement, topic: 'تسوية أوجه الخلاف'),
  CatalogItem(_a, '1/6 طعن', 'إخطار بوقف نظر الطعن لتقديم طلب تسوية أوجه الخلاف', '101', def: formAppealSuspend, topic: 'تسوية أوجه الخلاف'),
  CatalogItem(_a, '2/6 طعن', 'محضر إثبات تسوية أوجه خلاف', '103', def: formAppealSettlementMinutes, topic: 'تسوية أوجه الخلاف'),
  CatalogItem(_a, '3/6 طعن', 'إخطار بما تم بشأن طلب تسوية أوجه الخلاف', '102', def: formAppealSettlementResult, topic: 'تسوية أوجه الخلاف'),
  // رابعاً: إنهاء المنازعات الضريبية: قسم مستقل (قراره 2026-12-25)
  CatalogItem(_x, 'إنهاء منازعة', 'طلب إنهاء منازعة ضريبية (القانون 152 لسنة 2026)', '', def: disputeForm()),
  CatalogItem(_x, '1 إنهاء منازعة', 'إخطار للمحكمة / لجنة الطعن بطلب إنهاء المنازعة', '', def: formDispute1),
  CatalogItem(_x, '4 إنهاء منازعة', 'توصية بالاتفاق على إنهاء منازعة ضريبية', '', def: formDispute4),
  CatalogItem(_x, '5 إنهاء منازعة', 'إخطار بإنهاء منازعة (بالاتفاق / عدم الاتفاق)', '', def: formDispute5),
  // خامساً: التحصيل والحجز
  CatalogItem(_c, '3 سداد', 'مطالبة بالسداد', '39', def: formPaymentClaim, topic: 'المطالبة بالسداد'),
  CatalogItem(_c, '1 تحصيل جبري', 'أمر حجز إداري تنفيذي', '86', def: formSeizureOrder, topic: 'الحجز الإداري'),
  CatalogItem(_c, '2/1 تحصيل جبري', 'إعلان بالتنبيه بالأداء والإنذار بالحجز', '92', def: formSeizureWarning, topic: 'الحجز الإداري'),
  CatalogItem(_c, '4 تحصيل جبري', 'محضر حجز إداري على منقولات لدى المدين', '87–88', pages: 2, def: formMovablesSeizure, topic: 'الحجز الإداري'),
  CatalogItem(_c, '3/3 تحصيل جبري', 'محضر حجز إداري على عقار مملوك للمدين', '89–90', pages: 2, def: formPropertySeizure, topic: 'الحجز الإداري'),
  CatalogItem(_c, '5 تحصيل جبري', 'محضر حجز ما للمدين لدى الغير', '91', def: formThirdPartySeizure, topic: 'الحجز الإداري'),
  CatalogItem(_c, 'قرار تقسيط', 'قرار تقسيط الضريبة المستحقة', '', def: formInstallmentDecision, topic: 'التقسيط'),
  CatalogItem(_c, '1 تقسيط', 'مذكرة تقسيط أو تعديل تقسيط', '', def: formInstallmentMemo, topic: 'التقسيط'),
  CatalogItem(_c, '3 تقسيط', 'محضر اتفاق بالسداد على أقساط', '', def: formInstallmentAgreement, topic: 'التقسيط'),
  CatalogItem(_c, '5 تقسيط', 'إنذار بإلغاء اتفاق تقسيط', '', def: formInstallmentWarning, topic: 'التقسيط'),
  CatalogItem(_c, '7 تقسيط', 'قرار إلغاء اتفاق تقسيط', '', def: formInstallmentCancel, topic: 'التقسيط'),
  CatalogItem(_c, 'مذكرة إسقاط', 'مذكرة إسقاط طبقاً للمادة 51 (المأمورية)', '', pages: 2, def: formWriteOffMemo, topic: 'الإسقاط الضريبي'),
  CatalogItem(_c, 'محضر لجنة الإسقاط', 'محضر اجتماع وتوصية اللجنة الفرعية للإسقاط بالمنطقة', '', def: formWriteOffMinutes, topic: 'الإسقاط الضريبي'),
  CatalogItem(_c, 'مذكرة دراسة إسقاط', 'مذكرة بدراسة أوراق ملف الإسقاط (الإدارة العامة)', '', def: formWriteOffStudy, topic: 'الإسقاط الضريبي'),
  CatalogItem(_c, '1 مقاصة', 'طلب إجراء مقاصة', '', def: formOffsetRequest, topic: 'المقاصة'),
  // سادساً: حسابات الممولين
  CatalogItem(_m, '1 حسابات ممولين', 'طلب إصدار شهادة الموقف الضريبي / براءة الذمة', '131', def: formClearance),
  CatalogItem(_m, '3 حسابات ممولين', 'شهادة براءة الذمة', '93', def: formClearanceCertificate),
  // سابعاً: الدفعات المقدمة (قانون 91 لسنة 2005، المواد 61 إلى 65)
  CatalogItem(_d, '1 دفعات مقدمة', 'طلب تطبيق نظام الدفعات المقدمة', '', def: formAdvanceRequest),
  CatalogItem(_d, '2 دفعات مقدمة', 'إخطار بالموافقة على تطبيق نظام الدفعات المقدمة', '', def: formAdvanceApproval),
  CatalogItem(_d, '3 دفعات مقدمة', 'إخطار بتعديل نظام الدفعات المقدمة', '', def: formAdvanceChange),
  CatalogItem(_d, '4 دفعات مقدمة', 'طلب العدول عن نظام الدفعات المقدمة', '', def: formAdvanceWithdrawal),
  CatalogItem(_d, '5 دفعات مقدمة', 'إخطار برفض طلب الممول بالعدول عن نظام الدفعات المقدمة', '', def: formAdvanceRefusal),
  CatalogItem(_d, '6 دفعات مقدمة', 'إخطار بإعفاء الممول من تطبيق نظام الدفعات المقدمة', '', def: formAdvanceExemption),
  CatalogItem(_d, '7 دفعات مقدمة', 'إخطار بإلغاء تطبيق نظام الدفعات المقدمة', '', def: formAdvanceCancel),
  // ثامناً: الخصم والتحصيل تحت حساب الضريبة. وجوه 43 و45 و46 و47 جاهزة في withholdingFronts، وتُضاف بعد وصول ظهورها:
  // 43 و45 في «الأرباح الرأسمالية» قبل 48، و46 و47 في موضوع «الإخطار بالتعاملات».
  CatalogItem(_w, '42 توزيعات أرباح', 'توريد ما تم حجزه من ضريبة على توزيعات الأرباح (المادة 46 مكرراً 2)', '', pages: 2, def: formDividends42, topic: 'توزيعات الأرباح'),
  CatalogItem(_w, '44 توزيعات أرباح', 'توريد ما تم حجزه من ضريبة على توزيعات الأرباح (المادة 56 مكرر)', '', pages: 2, def: formDividends44, topic: 'توزيعات الأرباح'),
  CatalogItem(_w, '48 تسوية', 'تسوية ما تم رده من الضريبة على الأرباح الرأسمالية (المادة 56 مكرراً)', '', def: formGains48, topic: 'الأرباح الرأسمالية'),
  // تاسعاً: الإعفاءات من ضريبة القيمة المضافة. نموذج 1 (أمن قومي / حربي / مدني) غير متاح أصله، ومكانه أول المجموعة
  CatalogItem(_e, '2 إعفاءات', 'طلب إعفاء: اتفاقيات دولية / منظمات دولية / منظمات إقليمية', '', pages: 2, def: formExemption2),
  CatalogItem(_e, '3 إعفاءات', 'طلب إعفاء: شركة بترول / شركة تعدين', '', def: formExemption3),
  CatalogItem(_e, '4 إعفاءات', 'طلب إعفاء: سفارة / قنصلية / عضو دبلوماسي', '', def: formExemption4),
  CatalogItem(_e, '5 إعفاءات', 'طلب إفراج مؤقت', '', def: formExemption5),
  CatalogItem(_e, '6 إعفاءات', 'طلب تعديل / تجديد / مد إعفاء', '', def: formExemption6),
  CatalogItem(_e, '7 إعفاءات', 'مذكرة استيفاء بيانات', '', def: formExemption7),
  CatalogItem(_e, '8 إعفاءات', 'مذكرة للبت في طلب إعفاء', '', pages: 2, def: formExemption8),
  CatalogItem(_e, '9 إعفاءات', 'شهادة إعفاء / خطاب تجديد / إخطار الجمرك', '', def: formExemption9),
  // عاشراً: رد الضريبة (قراره 2026-12-25)
  CatalogItem(_f, 'إقرار المسئولية', 'إقرار بالمسئولية القانونية', '', def: formRefundDeclaration),
  CatalogItem(_f, 'شهادة المحاسب القانوني', 'شهادة المحاسب القانوني', '', def: formRefundCertificate),
  CatalogItem(_f, 'بيان فواتير الشراء', 'بيان بفواتير الشراء المحلية', '', def: formRefundPurchases),
  CatalogItem(_f, 'بيان أذون الإفراج', 'بيان أذون الإفراج الجمركي للمدخلات المستخدمة في المنتجات المصدرة', '', def: formRefundCustoms),
  CatalogItem(_f, 'حافظة ضريبة الدخل', 'حافظة شهادات رد ضريبة الدخل', '', def: formRefundIncome),
  // حادي عشر: القانون 6 لسنة 2025 (منقولة من تطبيق السايح بطلبه 2026-12-30)
  CatalogItem(_s, '10/1 طلبات', 'طلب المحاسبة بالنظام المبسط', '', def: formSimplifiedRequest),
  CatalogItem(_s, '11/1 طلبات', 'طلب العودة للنظام الأصلي', '', def: formSimplifiedWithdrawal),
  CatalogItem(_s, 'إقرار عدم تعاملات', 'إقرار بعدم وجود تعاملات تستوجب فاتورة إلكترونية', '', def: formNoInvoice),
];

const _groupCount = {6: 'ست', 7: 'سبع', 8: 'ثماني', 9: 'تسع', 10: 'عشر', 11: 'إحدى عشرة'};

/// «102 نموذجاً في عشر مجموعات»، أو كم منها جاهز لو بقي ما لم يُضف.
final bool allReady = catalog.every((c) => c.ready);
String get catalogLine {
  final n = _groupCount[FormGroup.values.length], g = FormGroup.values.length > 10 ? 'مجموعة' : 'مجموعات';
  // 103 إلى 110 «نماذج»، وما فوقها «نموذجاً»
  String of(int x) => x % 100 >= 3 && x % 100 <= 10 ? '$x نماذج' : '$x نموذجاً';
  return allReady ? '${of(catalog.length)} في $n $g' : '${catalog.where((c) => c.ready).length} نموذجاً جاهزاً من ${catalog.length}، في $n $g';
}

/// تعريفات النماذج المتاحة.
final List<FormDef> availableForms = [for (final c in catalog) if (c.def != null) c.def!];
