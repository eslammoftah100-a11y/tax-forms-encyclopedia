import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tax_forms_encyclopedia/catalog.dart';
import 'package:tax_forms_encyclopedia/data/models.dart';
import 'package:tax_forms_encyclopedia/data/store.dart';
import 'package:tax_forms_encyclopedia/forms/forms.dart';
import 'package:tax_forms_encyclopedia/logic/session.dart';
import 'package:tax_forms_encyclopedia/logic/trial.dart';
import 'package:tax_forms_encyclopedia/main.dart';
import 'package:tax_forms_encyclopedia/screens/fill.dart';
import 'package:tax_forms_encyclopedia/screens/form_page.dart';
import 'package:tax_forms_encyclopedia/screens/preview.dart';
import 'package:tax_forms_encyclopedia/screens/saved.dart';
import 'package:tax_forms_encyclopedia/screens/shell.dart';
import 'package:tax_forms_encyclopedia/screens/splash.dart';
import 'package:tax_forms_encyclopedia/ui/look.dart';
import 'package:tax_forms_encyclopedia/ui/widgets.dart';

import 'helper.dart';

void main() {
  late AppStore store;
  late Directory dir;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadUiFonts();
  });
  setUp(() {
    dir = Directory.systemTemp.createTempSync('flow');
    store = AppStore(dir);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  FormDef def(String id) => catalog.firstWhere((c) => c.def?.id == id).def!;

  /// يمهل الرسم والملفات الحقيقية ثم يكمل الحركات.
  Future<void> settle(WidgetTester t, [int n = 6]) async {
    for (var i = 0; i < n * 4; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
      await t.pump(const Duration(milliseconds: 80));
    }
  }

  Future<void> start(WidgetTester t, Widget home) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    await t.pumpWidget(EncyclopediaApp(store: store, home: home));
    await settle(t, 2);
  }

  Finder field(String label) => find.descendant(of: find.byWidgetPredicate((w) => w is LineField && w.label == label), matching: find.byType(TextField));
  String textOf(WidgetTester t, String label) => t.widget<TextField>(field(label)).controller!.text;

  testWidgets('الكتابة: حد الخانة، وأرقام فقط، والمؤشر لا يقفز لخانة أخرى', (t) async {
    await start(t, FillScreen(def: def('eta-2-appeal-session')));
    await t.enterText(field('رقم التسجيل الضريبي'), '١٢٣ا456789012');
    await t.pump();
    expect(textOf(t, 'رقم التسجيل الضريبي'), '123456789');
    // عند اكتمال الرقم يبقى المؤشر في خانته حتى ينتقل المستخدم بنفسه
    expect(t.widget<TextField>(field('رقم التسجيل الضريبي')).focusNode!.hasFocus, isTrue);
    await t.enterText(field('النشاط'), 'نص طويل جداً ' * 20);
    await t.pump();
    expect(textOf(t, 'النشاط').length, lessThanOrEqualTo(formInputLimits(def('eta-2-appeal-session'))['activity']!));
  });

  testWidgets('المكتوب يبقى عند التنقل بين الأقسام، ثم يُحفظ ويُعدَّل', (t) async {
    await start(t, const Shell());
    await t.tap(find.text('الطعن'));
    await settle(t, 3);
    await t.tap(find.text('إخطار بالحضور لجلسة نظر الطعن'));
    await settle(t);
    await t.tap(find.text('املأ النموذج'));
    await settle(t, 3);
    await t.enterText(field('اسم الممول / المكلف'), 'شركة النموذج');
    await t.tap(find.text('الجلسة'));
    await settle(t, 2);
    await t.enterText(field('ساعة الجلسة'), '10 صباحاً');
    await t.tap(find.text('الممول'));
    await settle(t, 2);
    expect(textOf(t, 'اسم الممول / المكلف'), 'شركة النموذج');
    await t.tap(find.text('حفظ على الجهاز'));
    await settle(t);
    expect(find.byType(SavedScreen), findsOneWidget);
    expect(store.forms.single.values, {'taxpayer': 'شركة النموذج', 'sessionHour': '10 صباحاً'});
    await t.tap(find.text('تعديل البيانات'));
    await settle(t, 3);
    await t.enterText(field('اسم الممول / المكلف'), 'شركة النموذج الجديدة');
    await t.tap(find.text('حفظ على الجهاز'));
    await settle(t);
    expect(store.forms.single.taxpayer, 'شركة النموذج الجديدة');
    // نموذج جديد من نفس النوع يبدأ فارغاً
    await t.pumpWidget(const SizedBox());
    await start(t, FillScreen(def: def('eta-2-appeal-session')));
    expect(textOf(t, 'اسم الممول / المكلف'), '');
  });

  testWidgets('الخروج بلا حفظ يسأل أولاً، وبلا كتابة لا يسأل', (t) async {
    await start(t, FormPage(catalog.firstWhere((c) => c.def?.id == 'eta-1-accounts')));
    await settle(t);
    await t.tap(find.text('املأ النموذج'));
    await settle(t, 3);
    await t.tap(find.byTooltip('رجوع').last);
    await settle(t, 3);
    expect(find.byType(FillScreen), findsNothing);
    await t.tap(find.text('املأ النموذج'));
    await settle(t, 3);
    await t.enterText(field('اسم الممول'), 'شركة');
    await t.tap(find.byTooltip('رجوع').last);
    await settle(t, 3);
    expect(find.text('تحفظ النموذج قبل الخروج؟'), findsOneWidget);
    await t.tap(find.text('حفظ وخروج'));
    await settle(t);
    expect(find.byType(FillScreen), findsNothing);
    expect(store.forms.single.taxpayer, 'شركة');
  });

  testWidgets('الخانة المشروطة: لجنة الطعن أو المحكمة حسب الاختيار', (t) async {
    await start(t, FillScreen(def: def(kDisputeId)));
    await t.tap(find.text('جهة النزاع'));
    await settle(t, 2);
    expect(find.text('المحكمة'), findsNothing);
    await t.tap(find.text('الجهة المنظور أمامها النزاع').last);
    await settle(t, 2);
    await t.tap(find.text('محكمة'));
    await settle(t, 2);
    expect(field('المحكمة'), findsOneWidget);
    expect(field('لجنة الطعن'), findsNothing);
  });

  testWidgets('جهة مسجلة تنزل وحدها في نموذج جديد، ويمكن تغييرها', (t) async {
    await t.runAsync(() => store.saveBody(Body(id: '1', kind: BodyKind.innerCommittee, data: {'name': 'اللجنة الأولى', 'seat': 'المقر'})));
    await start(t, FillScreen(def: def('eta-2-appeal-session')));
    await t.tap(find.text('الجهة'));
    await settle(t, 2);
    expect(textOf(t, 'اللجنة الداخلية'), 'اللجنة الأولى');
    expect(textOf(t, 'مقر اللجنة الداخلية'), 'المقر');
  });

  testWidgets('المعاينة تعرض الصفحات مباشرة', (t) async {
    await start(t, FillScreen(def: def('eta-1-accounts')));
    await t.enterText(field('اسم الممول'), 'شركة');
    await t.tap(find.text('معاينة'));
    await settle(t, 40);
    expect(find.byType(PreviewScreen), findsOneWidget);
    expect(find.text('مشاركة PDF'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('تبديل الشكل من «المزيد» يُحفظ', (t) async {
    await start(t, const Shell(tab: 3));
    await t.tap(find.text('الأزرق'));
    await settle(t, 3);
    expect(Look.of(t.element(find.text('شكل التطبيق'))).blue, isTrue);
    final again = AppStore(dir);
    await t.runAsync(again.load);
    expect(again.blueLook, isTrue);
  });

  testWidgets('البحث في الموسوعة، والنموذج غير المتاح لا يفتح', (t) async {
    await start(t, const Shell());
    await t.enterText(find.byType(TextField).first, '٢ طعن');
    await settle(t, 2);
    expect(find.text('نموذج 2 طعن'), findsOneWidget);
    await t.enterText(find.byType(TextField).first, 'عقار مملوك');
    await settle(t, 2);
    await t.tap(find.textContaining('عقار مملوك').last);
    await settle(t, 2);
    expect(find.byType(FormPage), findsNothing);
    await t.pump(const Duration(seconds: 4));
  });

  testWidgets('شاشة الفتح لا تعلق حتى لو تأخر التجهيز', (t) async {
    final bad = Future<void>.delayed(const Duration(milliseconds: 100), () => throw 'x');
    await start(
      t,
      Splash(
        ready: bad,
        next: (_) => const Text('تم', textDirection: TextDirection.rtl),
      ),
    );
    await t.pump(const Duration(seconds: 3));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('تم'), findsOneWidget);
  });

  testWidgets('كل نموذج يفتح للملء بكل أقسامه بلا خطأ، على شاشة صغيرة وخط مكبر', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(t.platformDispatcher.clearAllTestValues);
    for (final d in availableForms) {
      await t.pumpWidget(const SizedBox());
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 640);
      addTearDown(t.view.reset);
      await t.pumpWidget(
        EncyclopediaApp(
          key: UniqueKey(),
          store: store,
          home: FillScreen(def: d),
        ),
      );
      await t.pump();
      while (find.textContaining('التالي: ').evaluate().isNotEmpty || find.byType(Scrollable).evaluate().length > 1) {
        await t.scrollUntilVisible(find.textContaining('التالي: '), 300, scrollable: find.byType(Scrollable).at(1), maxScrolls: 30).catchError((_) {});
        if (find.textContaining('التالي: ').evaluate().isEmpty) break;
        await t.ensureVisible(find.textContaining('التالي: '));
        await t.pump();
        await t.tap(find.textContaining('التالي: '));
        await t.pump();
        await t.pump(const Duration(milliseconds: 300));
      }
      expect(t.takeException(), isNull, reason: d.id);
    }
  });

  testWidgets('المحفوظات: تبويب لكل نوع بالسحب، والسطر يميز كل نموذج', (t) async {
    final now = DateTime(2026, 12, 23);
    SavedForm f(String id, String formId, Map<String, dynamic> v) => SavedForm(id: id, formId: formId, title: savedTitle(def(formId), v), values: v, createdAt: now, updatedAt: now);
    await t.runAsync(
      () => store.saveForms([
        f('a', 'eta-1-appeal-petition', {'taxpayer': 'شركة أ', 'formType': '19 ض', 'yearFrom': '2020', 'yearTo': '2023'}),
        f('b', 'eta-2-appeal-session', {'taxpayer': 'شركة ب', 'periodFrom': '1/1/2021', 'periodTo': '31/12/2021'}),
      ]),
    );
    await start(t, const Shell(tab: 1));
    expect(find.text('صحيفة طعن على نموذج 19 ض'), findsOneWidget);
    expect(find.text('الفترة 2020 / 2023، 23/12/2026'), findsOneWidget);
    expect(find.text('الفترة 2021، 23/12/2026'), findsOneWidget);
    // السحب من «الكل» إلى أول نوع: 1 طعن وحده
    await t.fling(find.byType(TabBarView), const Offset(300, 0), 1200);
    await settle(t, 3);
    expect(find.text('الفترة 2021، 23/12/2026'), findsNothing);
    expect(find.text('صحيفة طعن على نموذج 19 ض'), findsOneWidget);
    // حذف نوع بالكامل يزيل تبويبه بلا خطأ
    await t.runAsync(() => store.deleteForm('a'));
    await settle(t, 3);
    expect(find.text('الفترة 2021، 23/12/2026'), findsOneWidget);
  });

  testWidgets('الرجوع أثناء البحث يمسح البحث ولا يخرج من التطبيق', (t) async {
    await start(t, const Shell());
    await t.enterText(find.byType(TextField).first, 'تسوية');
    await settle(t, 2);
    expect(find.text('طلب تسوية أوجه الخلاف'), findsOneWidget);
    await t.binding.handlePopRoute();
    await settle(t, 2);
    expect(find.text('طلب تسوية أوجه الخلاف'), findsNothing);
    expect(find.byType(Shell), findsOneWidget);
  });

  testWidgets('أدوات التجربة: لا تظهر بلا علامتها، وبياناتها تملأ كل خانة ولا تمس نماذج المستخدم', (t) async {
    await start(t, FillScreen(def: def('eta-25-cessation')));
    expect(find.textContaining('تجربة'), kTrial ? findsOneWidget : findsNothing);
    final l = trialForms((d) => d, DateTime(2026));
    expect({for (final f in l) f.formId}.length, availableForms.length);
    for (final f in l) {
      final d = def(f.formId);
      final lim = formInputLimits(d);
      for (final i in d.inputs.where((i) => fwhen(i.when, f.values))) {
        expect(fv(f.values, i.key), isNotEmpty, reason: '${f.formId} ${i.key}');
        if (lim[i.key] case final m?) expect(fv(f.values, i.key).length, lessThanOrEqualTo(m), reason: '${f.formId} ${i.key}');
      }
    }
    final mine = SavedForm(id: 'mine', formId: l.first.formId, title: '', values: {'taxpayer': 'شركة'}, createdAt: DateTime(2026), updatedAt: DateTime(2026));
    await t.runAsync(() => store.saveForms([mine, ...l, ...l]));
    expect(store.forms.length, l.length + 1);
    await t.runAsync(() => store.deleteFormsWhere(isTrialForm));
    expect(store.forms.single.id, 'mine');
  });
}
