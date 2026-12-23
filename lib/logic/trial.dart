/// أدوات نسخ التجربة: تعبئة النماذج ببيانات وهمية بالحد الأقصى للحروف، لمراجعة الشكل بلا كتابة.
/// لا تعمل إلا في بناء يُمرَّر له `--dart-define=TRIAL=true`؛ وفي النسخة النهائية لا وجود لها.
library;

import '../catalog.dart';
import '../data/models.dart';
import '../forms/forms.dart';
import 'session.dart';

const kTrial = bool.fromEnvironment('TRIAL');

/// كلمات واضحة أنها وهمية؛ لا أسماء حقيقية.
const _filler = {
  'taxpayer': 'شركة النموذج التوضيحي للتجارة والتوريدات العامة',
  'address': 'شارع التجربة رقم 10، حي النموذج، المدينة التوضيحية، محافظة المثال، الدور الأول، شقة 5',
  'activity': 'تجارة وتوريد أدوات مكتبية تجريبية بالجملة والتجزئة',
  'office': 'مركز النموذج التوضيحي لكبار ومتوسطي الممولين',
  'email': 'example.company.for.trial@example.com',
};

/// قيم وهمية لكل خانات [def]. [variant] يبدّل الاختيارات، فتظهر الخانات المشروطة كلها على مرتين.
FValues trialValues(FormDef def, {int variant = 0}) {
  final limits = formInputLimits(def);
  final base = <String, dynamic>{
    for (final i in def.inputs)
      if (i.key == 'fileNo') i.key: '5/123/456/78/9' else if (_filler[i.key] case final t?) i.key: limits[i.key] == null ? t : clipText('$t ${demoText(limits[i.key]!, seed: 1)}', limits[i.key]!),
  };
  return demoValues(def, limits, base, variant);
}

const _pre = 'trial-';
bool isTrialForm(SavedForm f) => f.id.startsWith(_pre);

/// نموذج مملوء من كل نوع متاح. الإعادة تستبدل السابق ولا تكرره.
List<SavedForm> trialForms(FormDef Function(FormDef) defOf, DateTime now) => [
  for (final c in catalog)
    if (c.def case final d?)
      for (final variant in d.inputs.any((i) => i.when.isNotEmpty) ? const [0, 1] : const [0])
        if (trialValues(defOf(d), variant: variant) case final v) SavedForm(id: '$_pre${d.id}-$variant', formId: d.id, title: savedTitle(d, v), values: v, createdAt: now, updatedAt: now),
];
