import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tax_forms_encyclopedia/catalog.dart';
import 'package:tax_forms_encyclopedia/data/models.dart';
import 'package:tax_forms_encyclopedia/data/store.dart';
import 'package:tax_forms_encyclopedia/forms/forms.dart';
import 'package:tax_forms_encyclopedia/logic/examples.dart';
import 'package:tax_forms_encyclopedia/logic/session.dart';

import 'helper.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('examples'));
  tearDown(() => dir.deleteSync(recursive: true));
  Future<AppStore> open() async {
    final s = AppStore(dir);
    await s.load();
    await addExamples(s);
    return s;
  }

  test('بيانات كل مثال كاملة وتناسب خاناتها', () async {
    await loadStyle();
    for (final MapEntry(key: id, value: (_, v)) in kExamples.entries) {
      final d = catalog.firstWhere((c) => c.def?.id == id).def!, s = FormSession(d, values: v);
      expect(v.keys.toSet().difference({for (final i in d.inputs) i.key}), isEmpty, reason: '$id: مفتاح ليس في النموذج');
      for (final i in d.inputs) {
        final t = fv(v, i.key);
        if (id == 'eta-advance-1-request' && i.key == 'taxEstimated') continue; // (أ) أو (ب)
        if (id == 'eta-installment-1-memo' && i.key.startsWith('a3_')) continue; // السطر الثالث اختياري
        expect(t, isNotEmpty, reason: '$id ${i.key}');
        expect(s.problem(i), isNull, reason: '$id ${i.key}');
        if (s.limits[i.key] case final m?) expect(t.length, lessThanOrEqualTo(m), reason: '$id ${i.key}');
        if (i.options.isNotEmpty) expect(i.options, contains(t), reason: '$id ${i.key}');
        if (i.kind == FKind.date) {
          final p = [for (final x in t.split('/')) int.parse(x)], at = DateTime(p[2], p[1], p[0]);
          expect((at.day, at.month), (p[0], p[1]), reason: '$id ${i.key}');
        }
      }
      expect(s.clean, v, reason: '$id: يُحفظ كما هو');
    }
  });

  test('الأمثلة تنزل مرة واحدة بترتيب دفعاتها، والمحذوف لا يعود', () async {
    var s = await open();
    // الدفعة الأحدث أولاً، وداخل الدفعة بترتيب الفهرس
    final ids = [for (final c in catalog) if (kExamples.containsKey(c.def?.id)) c.def!.id];
    final days = {for (final id in ids) kExamples[id]!.$1}.toList()..sort((a, b) => b.compareTo(a));
    expect([for (final f in s.forms) f.formId], [for (final d in days) for (final id in ids) if (kExamples[id]!.$1 == d) id]);
    expect(s.forms.every((f) => f.isExample && f.label.startsWith('مثال: ')), isTrue);
    final n = s.forms.length, a = s.forms[0], b = s.forms[1];
    await s.deleteForm(a.id);
    s = await open();
    expect((s.forms.length, s.trash.single.id), (n - 1, a.id));
    await s.purgeTrash();
    s = await open();
    expect((s.forms.length, s.trash.length), (n - 1, 0));
    // مثال عدّله المستخدم يصير نموذجه ولا يُكتب فوقه، ولو ضاعت الإعدادات
    await s.saveForm(SavedForm(id: b.id, formId: b.formId, title: b.title, values: {'taxpayer': 'تعديلي'}, createdAt: b.createdAt, updatedAt: DateTime(2027)));
    await s.setSetting(kExamplesDone, null);
    s = await open();
    final e = s.forms.firstWhere((f) => f.id == b.id);
    expect((e.taxpayer, e.isExample, e.label), ('تعديلي', false, e.title));
  });

  test('محفوظات المستخدم وسلته وإعداداته كما هي، ومثال نموذج يُضاف لاحقاً ينزل وحده', () async {
    var s = AppStore(dir);
    await s.load();
    SavedForm mine(String id) => SavedForm(id: id, formId: 'eta-advance-1-request', title: 'لي', values: {'taxpayer': id}, createdAt: DateTime(2026, 5), updatedAt: DateTime(2026, 6));
    await s.saveForms([mine('a'), mine('b')]);
    await s.deleteForm('b');
    await s.setSettings({
      'look': 'green',
      kExamplesDone: [for (final id in kExamples.keys.skip(1)) id], // كأن الأول جديد في هذا التحديث
    });
    s = await open();
    expect({for (final f in s.forms) f.id}, {'a', '$kExamplePre${kExamples.keys.first}'});
    expect(s.forms.firstWhere((f) => f.id == 'a').toMap(), mine('a').toMap());
    expect((s.trash.single.id, s.settings['look']), ('b', 'green'));
  });

  test('استرجاع نسخة احتياطية: المثال المعدَّل فيها يغلب المثال الجديد على الجهاز', () async {
    final s = await open(), x = s.forms.first;
    final edited = SavedForm(id: x.id, formId: x.formId, title: x.title, values: {'taxpayer': 'تعديلي'}, createdAt: x.createdAt, updatedAt: DateTime(2026, 12, 25));
    await s.restoreBackup((forms: [edited], bodies: [], settings: {}, at: null));
    expect(s.forms.firstWhere((f) => f.id == x.id).taxpayer, 'تعديلي');
  });
}
