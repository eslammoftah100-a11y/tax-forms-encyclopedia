/// أدوات نسخ التجربة: تعبئة النماذج ببيانات وهمية بالحد الأقصى للحروف، لمراجعة الشكل بلا كتابة.
/// لا تعمل إلا في بناء يُمرَّر له `--dart-define=TRIAL=true`؛ وفي النسخة النهائية لا وجود لها.
library;

import '../catalog.dart';
import '../data/models.dart';
import '../forms/forms.dart';
import 'session.dart';

const kTrial = bool.fromEnvironment('TRIAL');

/// إعداد يمنع إضافة نماذج التجربة مرة ثانية (من حذفها لا تعود).
const kTrialSeeded = 'trialSeeded';

/// كلمات واضحة أنها وهمية؛ لا أسماء حقيقية.
const _filler = {
  'taxpayer': 'شركة النموذج التوضيحي للتجارة والتوريدات العامة',
  'address': 'شارع التجربة رقم 10، حي النموذج، المدينة التوضيحية، محافظة المثال، الدور الأول، شقة 5',
  'activity': 'تجارة وتوريد أدوات مكتبية تجريبية بالجملة والتجزئة',
  'office': 'مركز النموذج التوضيحي لكبار ومتوسطي الممولين',
};

/// قيم وهمية لكل خانات [def]. [variant] يبدّل الاختيارات، فتظهر الخانات المشروطة كلها على مرتين.
/// [free]: طول كل فقرة حرة بلا حد من المكان (متن صحيفة الطعن وحدها)؛ الباقي بحد مكانه دائماً.
FValues trialValues(FormDef def, {int variant = 0, int? free}) {
  final limits = formInputLimits(def);
  final base = <String, dynamic>{
    for (final i in def.inputs)
      if (i.key == 'fileNo') i.key: '5/123/456/78/9' else if (_filler[i.key] case final t?) i.key: limits[i.key] == null ? t : clipText('$t ${demoText(limits[i.key]!, seed: 1)}', limits[i.key]!),
  };
  for (final k in const ['email', 'office_email']) {
    if (limits[k] case final n?) base[k] = '${'example.company.for.trial.copy.of.forms'.substring(0, (n - 12).clamp(1, 38))}@example.com';
  }
  final v = demoValues(def, limits, base, variant);
  if (free != null) {
    for (final (n, i) in def.inputs.indexed) {
      if (limits[i.key] == kFreeText && v.containsKey(i.key)) v[i.key] = demoText(free, seed: n);
    }
  }
  return v;
}

/// حد الفقرة الحرة في التطبيق، وأطول متن تبقى معه صحيفة الطعن في صفحة واحدة.
const kFreeText = 4000, kFreeOnePage = 340;

const _pre = 'trial-';
bool isTrialForm(SavedForm f) => f.id.startsWith(_pre);

/// نموذج مملوء من كل نوع متاح. الإعادة تستبدل السابق ولا تكرره.
List<SavedForm> trialForms(FormDef Function(FormDef) defOf, DateTime now) => [
  for (final c in catalog)
    if (c.def case final d?)
      for (final (tag, v) in trialCases(defOf(d))) SavedForm(id: '$_pre${d.id}-$tag', formId: d.id, title: savedTitle(d, v), values: v, createdAt: now, updatedAt: now),
];

/// حالات كل نموذج: ما تظهر معه كل خاناته، والنموذج ذو المتن الحر مرة في صفحة ومرة بأقصى ما تقبله الخانات.
List<(String, FValues)> trialCases(FormDef d) {
  if (formInputLimits(d).containsValue(kFreeText)) return [('0', trialValues(d, free: kFreeOnePage)), ('full', trialValues(d, free: kFreeText))];
  return [
    for (final variant in d.inputs.any((i) => i.when.isNotEmpty) ? const [0, 1] : const [0]) ('$variant', trialValues(d, variant: variant)),
  ];
}
