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

  final t1 = Taxpayer(id: 'a', regNo: '123456789', name: 'شركة النموذج للتجارة', activity: 'تجارة', address: 'شارع التجربة', email: 'a@example.com');
  final t2 = Taxpayer(id: 'b', regNo: '987654321', name: 'مؤسسة الأمثلة', activity: 'مقاولات');

  test('الحفظ يبقى بعد إعادة الفتح', () async {
    final s = await open();
    await s.saveTaxpayer(t1);
    await s.saveBody(Body(id: 'x', kind: BodyKind.office, data: {'name': 'مأمورية التجربة', 'phone': '0300'}));
    final now = DateTime(2026, 12, 23);
    await s.saveForm(SavedForm(id: 'f', formId: formAppealSession.id, title: 'إخطار', values: {'taxpayer': 'شركة', 'taxKind': ['ضريبة الدخل']}, createdAt: now, updatedAt: now));
    await s.setSetting('lawNo', '160');
    final r = await open();
    expect(r.taxpayers.single.name, t1.name);
    expect(r.autoBody(BodyKind.office)!.data['phone'], '0300');
    expect(r.forms.single.values['taxKind'], ['ضريبة الدخل']);
    expect(r.lawNo, '160');
  });

  test('كتابات متتابعة سريعة: آخر واحدة هي المحفوظة', () async {
    final s = await open();
    await Future.wait([for (var i = 0; i < 20; i++) s.saveTaxpayer(Taxpayer(id: 'a', name: 'اسم $i'))]);
    expect((await open()).taxpayers.single.name, 'اسم 19');
  });

  test('ملف تالف: تُقرأ النسخة السابقة ولا يُمسح شيء', () async {
    final s = await open();
    await s.saveTaxpayer(t1);
    await s.saveTaxpayer(t2);
    File('${dir.path}/taxpayers.json').writeAsStringSync('{تالف');
    final r = await open();
    expect(r.taxpayers.single.id, 'a');
    File('${dir.path}/taxpayers.json').writeAsStringSync('{');
    File('${dir.path}/taxpayers.bak').writeAsStringSync('{');
    final z = await open();
    expect(z.damaged, ['taxpayers']);
    expect(dir.listSync().where((f) => f.path.contains('damaged')), isNotEmpty);
  });

  test('البحث الفوري برقم التسجيل أو جزء من الاسم', () async {
    final s = await open();
    await s.saveTaxpayer(t1);
    await s.saveTaxpayer(t2);
    expect(s.findTaxpayers('١٢٣').single.id, 'a');
    expect(s.findTaxpayers('الامثله').single.id, 'b');
    expect(s.findTaxpayers('نموذج تجار').single.id, 'a');
    expect(s.findTaxpayers(''), isEmpty);
    expect(s.byRegNo('123 456 789')!.id, 'a');
    expect(s.byRegNo('123456789', exceptId: 'a'), isNull);
  });

  test('جهة تلقائية واحدة من كل نوع', () async {
    final s = await open();
    await s.saveBody(Body(id: '1', kind: BodyKind.office, data: {'name': 'أ'}));
    await s.saveBody(Body(id: '2', kind: BodyKind.office, data: {'name': 'ب'}));
    await s.saveBody(Body(id: '3', kind: BodyKind.agent, data: {'name': 'ج'}));
    expect(s.autoBody(BodyKind.office)!.id, '2');
    expect(s.autoBody(BodyKind.agent)!.id, '3');
  });

  test('اختيار ممول آخر لا يترك بيانات السابق، ولا يمس المكتوب باليد', () {
    final f = FormSession(formAppealSession)..applyTaxpayer(t1);
    f.values['office'] = 'مأمورية كتبها المستخدم';
    f.applyTaxpayer(t2);
    expect(f.values['taxpayer'], t2.name);
    expect(f.values.containsKey('address'), isFalse);
    expect(f.values.containsKey('email'), isFalse);
    expect(f.values['office'], 'مأمورية كتبها المستخدم');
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
      final keys = [for (final (_, l) in s) for (final i in l) i.key];
      expect(keys.toSet().length, keys.length, reason: c.no);
      expect(keys.toSet(), {for (final i in c.def!.inputs) i.key}, reason: c.no);
      expect(s.first.$1, 'بيانات الممول', reason: c.no);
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
}
