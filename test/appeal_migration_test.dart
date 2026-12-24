// صحيفة الطعن الجديدة (الإصدار 1.7): خانة أسباب واحدة. ما حُفظ بالأقسام الأربعة القديمة ينتقل إليها بلا فقد حرف.
import 'package:flutter_test/flutter_test.dart';
import 'package:tax_forms_encyclopedia/data/models.dart';
import 'package:tax_forms_encyclopedia/forms/eta/appeal.dart';
import 'package:tax_forms_encyclopedia/forms/forms.dart';

Map<String, dynamic> _old(FValues v, [String form = kAppealFormId]) =>
    {'id': '7', 'formId': form, 'title': 'طعن قديم', 'values': v, 'createdAt': '2026-12-01T10:00:00', 'updatedAt': '2026-12-02T10:00:00'};

void main() {
  const parts = {'subject': 'موضوع أ\nسطر ثانٍ', 'formal': 'دفع شكلي ب', 'grounds': '1. سبب ج\n\n2. سبب د  ', 'requests': 'طلب هـ'};

  test('الأقسام الأربعة تنتقل كلها بترتيبها وعناوينها، والمفاتيح القديمة لا تبقى', () {
    final v = SavedForm.fromMap(_old({...parts, 'taxpayer': 'ممول المثال', 'poaNo': '12'})).values;
    final r = v['reasons'] as String;
    var at = -1;
    for (final t in parts.values) {
      final i = r.indexOf(t.trim());
      expect(i, greaterThan(at), reason: t);
      at = i;
    }
    expect(v.keys.toSet().intersection(parts.keys.toSet()), isEmpty);
    expect(v['taxpayer'], 'ممول المثال');
    expect(v['poaNo'], '12');
    expect(v.keys.toSet().difference({for (final i in formAppeal.inputs) i.key}), isEmpty);
  });

  test('كل تركيبة من الأقسام: لا يضيع نص أي قسم، والترحيل مرة ثانية لا يغير شيئاً', () {
    final ks = parts.keys.toList();
    for (var m = 0; m < 16; m++) {
      final p = {for (var i = 0; i < 4; i++) if (m >> i & 1 == 1) ks[i]: parts[ks[i]]!};
      final v = migrateAppeal({...p});
      for (final t in p.values) {
        expect(v['reasons'], contains(t.trim()));
      }
      expect(migrateAppeal({...v}), v);
      if (m == 0) expect('${v['reasons'] ?? ''}', isEmpty);
    }
    expect(migrateAppeal({'grounds': 'سبب وحيد'})['reasons'], 'سبب وحيد');
  });

  test('نص الأسباب الجديد يبقى أولاً، والأقسام القديمة بعده', () {
    final r = migrateAppeal({'reasons': 'جديد', ...parts})['reasons'] as String;
    expect(r.startsWith('جديد'), isTrue);
    for (final t in parts.values) {
      expect(r, contains(t.trim()));
    }
  });

  test('أقصى نص كان مسموحاً به ينتقل كاملاً، وتسعه الخانة الجديدة', () {
    final v = migrateAppeal({for (final k in parts.keys) k: List.filled(4000, k[0]).join()});
    final r = v['reasons'] as String;
    for (final k in parts.keys) {
      expect(r, contains(List.filled(4000, k[0]).join()));
    }
    expect(r.length, lessThan(20000));
  });

  test('نموذج آخر فيه مفتاح باسم subject لا يُمس', () {
    expect(SavedForm.fromMap(_old({'subject': 'كما هو'}, 'x')).values, {'subject': 'كما هو'});
  });
}
