import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tax_forms_encyclopedia/catalog.dart';
import 'package:tax_forms_encyclopedia/data/models.dart';
import 'package:tax_forms_encyclopedia/data/store.dart';
import 'package:tax_forms_encyclopedia/forms/eta/appeal_notices.dart';
import 'package:tax_forms_encyclopedia/forms/forms.dart';
import 'package:tax_forms_encyclopedia/logic/session.dart';

import 'helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadStyle);
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('enc'));
  tearDown(() => dir.deleteSync(recursive: true));

  Future<AppStore> open() async {
    final s = AppStore(dir);
    await s.load();
    return s;
  }

  SavedForm form(String id, String name, [int day = 1]) =>
      SavedForm(id: id, formId: formAppealSession.id, title: 'إخطار', values: {'taxpayer': name, 'regNo': '123456789'}, createdAt: DateTime(2026, 12, day), updatedAt: DateTime(2026, 12, day));

  test('الحفظ يبقى بعد إعادة الفتح', () async {
    final s = await open();
    await s.saveBody(Body(id: 'x', kind: BodyKind.office, data: {'name': 'مأمورية التجربة', 'phone': '0300'}));
    final now = DateTime(2026, 12, 23);
    await s.saveForm(
      SavedForm(
        id: 'f',
        formId: formAppealSession.id,
        title: 'إخطار',
        values: {
          'taxpayer': 'شركة',
          'taxKind': ['ضريبة الدخل'],
        },
        createdAt: now,
        updatedAt: now,
      ),
    );
    await s.setSetting('lawNo', '160');
    final r = await open();
    expect(r.autoBody(BodyKind.office)!.data['phone'], '0300');
    expect(r.forms.single.values['taxKind'], ['ضريبة الدخل']);
    expect(r.lawNo, '160');
  });

  test('كتابات متتابعة سريعة: آخر واحدة هي المحفوظة', () async {
    final s = await open();
    await Future.wait([for (var i = 0; i < 20; i++) s.saveForm(form('a', 'اسم $i'))]);
    expect((await open()).forms.single.taxpayer, 'اسم 19');
  });

  test('ملف تالف: تُقرأ النسخة السابقة ولا يُمسح شيء', () async {
    final s = await open();
    await s.saveForm(form('a', 'أ'));
    await s.saveForm(form('b', 'ب', 2));
    File('${dir.path}/forms.json').writeAsStringSync('{تالف');
    final r = await open();
    expect(r.forms.single.id, 'a');
    File('${dir.path}/forms.json').writeAsStringSync('{');
    File('${dir.path}/forms.bak').writeAsStringSync('{');
    final z = await open();
    expect(z.damaged, ['forms']);
    expect(dir.listSync().where((f) => f.path.contains('damaged')), isNotEmpty);
  });

  test('البحث في المحفوظات، والأحدث أولاً', () async {
    final s = await open();
    await s.saveForm(form('a', 'شركة النموذج للتجارة'));
    await s.saveForm(form('b', 'مؤسسة الأمثلة', 5));
    expect(s.forms.first.id, 'b');
    expect(s.findForms('الامثله').single.id, 'b');
    expect(s.findForms('نموذج تجار').single.id, 'a');
    expect(s.findForms('١٢٣٤٥').length, 2);
  });

  test('جهة تلقائية واحدة من كل نوع', () async {
    final s = await open();
    await s.saveBody(Body(id: '1', kind: BodyKind.office, data: {'name': 'أ'}));
    await s.saveBody(Body(id: '2', kind: BodyKind.office, data: {'name': 'ب'}));
    await s.saveBody(Body(id: '3', kind: BodyKind.agent, data: {'name': 'ج'}));
    expect(s.autoBody(BodyKind.office)!.id, '2');
    expect(s.autoBody(BodyKind.agent)!.id, '3');
  });

  test('نموذج جديد لا يحمل أي اسم أو رقم من نموذج سابق', () async {
    final s = await open();
    await s.saveForm(form('a', 'شركة النموذج'));
    for (final c in catalog.where((c) => c.ready)) {
      final f = FormSession(c.def!);
      for (final k in BodyKind.values) {
        if (s.autoBody(k) case final b?) f.applyBody(b, onlyEmpty: true);
      }
      expect(f.values, isEmpty, reason: c.no);
    }
  });

  test('اليوم ينزل من التاريخ، ولا يغيّر يوماً كتبه المستخدم', () {
    final f = FormSession(formAppealSession);
    expect(f.setDate('sessionDate', DateTime(2026, 12, 23)), 'sessionDay');
    expect(f.values['sessionDay'], 'الأربعاء');
    expect(f.values['sessionDate'], '23/12/2026');
    f.setDate('sessionDate', DateTime(2026, 12, 24));
    expect(f.values['sessionDay'], 'الخميس');
    f.values['sessionDay'] = 'الأحد القادم';
    expect(f.setDate('sessionDate', DateTime(2026, 12, 25)), isNull);
  });

  test('الجهات تنزل في خاناتها فقط', () {
    final f = FormSession(formAppealSuspend);
    f.applyBody(Body(id: '1', kind: BodyKind.office, data: {'name': 'مأمورية التجربة', 'region': 'المنطقة الأولى'}));
    f.applyBody(Body(id: '2', kind: BodyKind.appealCommittee, data: {'name': 'الدائرة الأولى', 'seat': 'المقر'}));
    expect(f.values['office_name'], 'مأمورية التجربة');
    expect(f.values['office_region'], 'المنطقة الأولى');
    expect(f.values['appeal_name'], 'الدائرة الأولى');
    expect(f.bodyKinds, containsAll([BodyKind.office, BodyKind.appealCommittee]));
  });

  test('القيم المحفوظة بلا خانات الاختيار غير المختار', () {
    final d = catalog.firstWhere((c) => c.def?.id == kDisputeId).def!;
    final f = FormSession(d, values: {'forum': 'محكمة', 'committee': 'لجنة', 'court': 'محكمة القضاء الإداري', 'phone': '  ', 'taxTypes': []});
    expect(f.clean.keys, unorderedEquals(['forum', 'court']));
  });

  test('كل نموذج: الأقسام تغطي كل الخانات مرة واحدة، والممول أولاً ومقدّم الطلب آخراً', () {
    for (final c in catalog.where((c) => c.ready)) {
      final s = screenSections(c.def!);
      final keys = [
        for (final (_, l) in s)
          for (final i in l) i.key,
      ];
      expect(keys.toSet().length, keys.length, reason: c.no);
      expect(keys.toSet(), {for (final i in c.def!.inputs) i.key}, reason: c.no);
      // نماذج الخصم والتحصيل تقدمها جهة العمل، والممولون صفوف في الجدول: بياناتها هي الأولى
      // ونماذج الإعفاءات 2 و4 و5 و7 و8 بلا «ممول»: أقسامها بترتيب الأصل
      if (c.group == FormGroup.withholding) {
        expect(s.first.$1, 'بيانات جهة العمل', reason: c.no);
      } else if (s.any((e) => e.$1 == 'بيانات الممول')) {
        expect(s.first.$1, 'بيانات الممول', reason: c.no);
      }
      final signer = s.indexWhere((e) => kSignerGroups.contains(e.$1));
      if (signer >= 0) expect(s.skip(signer).every((e) => kSignerGroups.contains(e.$1)), isTrue, reason: c.no);
      final body = s.indexWhere((e) => e.$1 == kBodySection);
      if (body >= 0) expect(s.skip(body).map((e) => e.$1).toSet().difference({kBodySection, 'لجنة الطعن', ...kSignerGroups}), isEmpty, reason: c.no);
    }
  });

  test('لا مقدّم طلب افتراضي ولا بيانات مكتب في أي نموذج', () {
    for (final c in catalog.where((c) => c.ready)) {
      expect(FormSession(c.def!).values, isEmpty);
    }
  });

  test('اختيار نوع الضريبة المحفوظ بالإملاء القديم يبقى مختاراً في إنهاء المنازعة', () {
    final f = SavedForm.fromMap({
      'id': '1',
      'formId': kDisputeId,
      'title': 't',
      'values': {
        'taxTypes': ['الضريبة على ارباح الأشخاص الاعتبارية'],
      },
    });
    expect(f.values['taxTypes'], [kDisputeTaxBoxes.first]);
  });
}
