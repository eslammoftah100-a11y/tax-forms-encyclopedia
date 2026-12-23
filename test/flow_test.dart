import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tax_forms_encyclopedia/catalog.dart';
import 'package:tax_forms_encyclopedia/data/models.dart';
import 'package:tax_forms_encyclopedia/data/store.dart';
import 'package:tax_forms_encyclopedia/forms/forms.dart';
import 'package:tax_forms_encyclopedia/logic/search.dart';
import 'package:tax_forms_encyclopedia/logic/session.dart';
import 'package:tax_forms_encyclopedia/logic/trial.dart';
import 'package:tax_forms_encyclopedia/main.dart';
import 'package:tax_forms_encyclopedia/screens/backup.dart';
import 'package:tax_forms_encyclopedia/screens/fill.dart';
import 'package:tax_forms_encyclopedia/screens/form_page.dart';
import 'package:tax_forms_encyclopedia/screens/preview.dart';
import 'package:tax_forms_encyclopedia/screens/saved.dart';
import 'package:tax_forms_encyclopedia/screens/shell.dart';
import 'package:tax_forms_encyclopedia/screens/splash.dart';
import 'package:tax_forms_encyclopedia/screens/trash.dart';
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
    await t.tap(find.text('تعديل'));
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

  testWidgets('رقم ناقص: السبب تحت خانته والانتقال إليه، ثم يُحفظ بعد التصحيح مرة واحدة', (t) async {
    await start(t, FillScreen(def: def('eta-2-appeal-session')));
    await t.enterText(field('رقم التسجيل الضريبي'), '12345');
    // لمس خانة أخرى يفتحها للكتابة، والسحب من فوقها يقلب القسم
    await t.tap(field('اسم الممول / المكلف'), warnIfMissed: false);
    await settle(t, 1);
    expect(t.widget<TextField>(field('اسم الممول / المكلف')).focusNode!.hasFocus, isTrue);
    await t.fling(field('العنوان'), const Offset(200, 0), 1200, warnIfMissed: false); // السحب لليمين يذهب للقسم التالي
    await settle(t, 3);
    expect(field('رقم التسجيل الضريبي'), findsNothing);
    await t.tap(find.text('حفظ على الجهاز'));
    await settle(t, 4);
    expect(store.forms, isEmpty);
    expect(find.text('رقم التسجيل 9 أرقام، والمكتوب 5'), findsOneWidget);
    expect(t.widget<TextField>(field('رقم التسجيل الضريبي')).focusNode!.hasFocus, isTrue);
    await t.enterText(field('رقم التسجيل الضريبي'), '123456789');
    await t.pump();
    expect(find.text('رقم التسجيل 9 أرقام، والمكتوب 5'), findsNothing);
    await t.tap(find.text('حفظ على الجهاز'));
    await t.tap(find.text('حفظ على الجهاز')); // ضغطة مزدوجة
    await settle(t);
    expect(store.forms.length, 1);
  });

  testWidgets('المبلغ بالحروف: يظهر بعد مغادرة خانة الرقم فقط، والمؤشر لا ينتقل وحده', (t) async {
    final d = availableForms.firstWhere((d) => d.amountWords.isNotEmpty);
    final key = d.amountWords.first.amountKey, i = d.inputs.firstWhere((i) => i.key == key);
    await start(t, FillScreen(def: d));
    final secs = FormSession(d).sections, at = secs.indexWhere((s) => s.$2.any((x) => x.key == key));
    if (at > 0) {
      await t.ensureVisible(find.text(tabName(secs[at].$1)).first);
      await t.tap(find.text(tabName(secs[at].$1)).first);
      await settle(t, 3);
    }
    final f = find.byKey(ValueKey(key)), box = find.descendant(of: f, matching: find.byType(TextField));
    await t.ensureVisible(f);
    await t.enterText(box, '1250.5');
    await settle(t, 2);
    expect(find.textContaining('ألف ومائتا'), findsNothing);
    expect(t.widget<TextField>(box).focusNode!.hasFocus, isTrue, reason: i.label);
    FocusManager.instance.primaryFocus!.unfocus();
    await settle(t, 2);
    expect(find.textContaining('ألف ومائتا'), findsOneWidget);
    expect(find.textContaining('قرش'), findsOneWidget);
  });

  test('إبراز المطابق في مكانه من النص كما هو مكتوب', () {
    String cut(String s, String q) => [for (final (a, b) in hitRanges(s, q)) s.substring(a, b)].join('|');
    expect(cut('إخطار بالإحالة إلى لجنة الطعن', 'احاله الطعن'), 'إحالة|الطعن');
    expect(cut('نموذج 2 طعن', '٢ طعن'), '2|طعن');
    expect(cut('المُصلحة', 'مصل'), 'مُصل');
    expect(cut('الطعن', 'فحص'), '');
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
    expect(Look.of(t.element(find.text('المظهر'))).blue, isTrue);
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
    await t.runAsync(() => store.setSetting('font', 3)); // مع «حجم الخط» الأكبر: 1.5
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
      while (find.textContaining('التالي: ').evaluate().isNotEmpty || find.byType(Scrollable).evaluate().length > 2) {
        await t.scrollUntilVisible(find.textContaining('التالي: '), 300, scrollable: find.byType(Scrollable).at(2), maxScrolls: 30).catchError((_) {});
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

  testWidgets('المحفوظات: قوائم النموذج والفترة والترتيب تعمل معاً، و«عرض الكل» والرجوع يعيدان كل شيء', (t) async {
    SavedForm f(String id, String formId, Map<String, dynamic> v, DateTime at) => SavedForm(id: id, formId: formId, title: savedTitle(def(formId), v), values: v, createdAt: at, updatedAt: at);
    await t.runAsync(
      () => store.saveForms([
        f('a', 'eta-1-appeal-petition', {'taxpayer': 'شركة أ', 'formType': '19 ض', 'yearFrom': '2020', 'yearTo': '2023'}, DateTime(2027, 1, 3)),
        f('b', 'eta-2-appeal-session', {'taxpayer': 'شركة ب', 'periodFrom': '1/1/2021', 'periodTo': '31/12/2021'}, DateTime(2026, 12, 23)),
        f('c', 'eta-2-appeal-session', {'taxpayer': 'شركة ج'}, DateTime(2026, 12, 2)),
      ]),
    );
    final filter = SavedFilter(clock: () => DateTime(2027, 1, 5, 10));
    await start(t, Shell(tab: 1, filter: filter));
    List<String> names() => [for (final w in t.widgetList<SavedRow>(find.byType(SavedRow))) w.f.id];
    expect(names(), ['a', 'b', 'c']);
    expect(find.text('الفترة 2020 / 2023، 3/1/2027'), findsOneWidget);
    expect(find.text('عرض الكل'), findsNothing);
    // النموذج: كل النماذج في القائمة، وما له محفوظات أولاً بعدده، والبحث بالرقم
    await t.tap(find.text('كل النماذج'));
    await settle(t, 2);
    expect(find.text('لها محفوظات عندك'), findsOneWidget);
    await t.enterText(find.byType(TextField).hitTestable().first, '2 طعن');
    await settle(t, 2);
    await t.tap(find.textContaining('إخطار بالحضور لجلسة نظر الطعن').hitTestable().first);
    await settle(t, 2);
    expect(names(), ['b', 'c']);
    expect(find.text('نموذجان'), findsOneWidget);
    // معها الفترة: الشهر السابق من يناير هو ديسمبر من السنة الماضية
    await t.tap(find.text('كل الفترات'));
    await settle(t, 2);
    expect(find.text('ديسمبر 2026'), findsOneWidget);
    await t.tap(find.text('الشهر السابق'));
    await settle(t, 2);
    expect(names(), ['b', 'c']);
    // ومعها الترتيب
    await t.tap(find.text('الأحدث أولاً'));
    await settle(t, 2);
    await t.tap(find.text('الأقدم أولاً'));
    await settle(t, 2);
    expect(names(), ['c', 'b']);
    // شهر بلا محفوظات من هذا النموذج: ملاحظة قصيرة
    await t.tap(find.text('الشهر السابق').hitTestable().first);
    await settle(t, 2);
    await t.tap(find.text('يناير'));
    await settle(t, 2);
    expect(find.text('لا توجد نماذج محفوظة بهذا الاختيار'), findsOneWidget);
    await t.tap(find.text('عرض الكل'));
    await settle(t, 2);
    expect(names(), ['a', 'b', 'c']);
    expect(find.text('عرض الكل'), findsNothing);
    // شهر من سنة سابقة
    await t.tap(find.text('كل الفترات'));
    await settle(t, 2);
    await t.tap(find.byTooltip('السنة السابقة'));
    await settle(t, 1);
    await t.tap(find.text('ديسمبر'));
    await settle(t, 2);
    expect(names(), ['b', 'c']);
    // الرجوع: القائمة المفتوحة، ثم «الكل»، ثم الموسوعة
    await t.tap(find.text('الأحدث أولاً'));
    await settle(t, 2);
    await t.binding.handlePopRoute();
    await settle(t, 2);
    expect(names(), ['b', 'c']);
    await t.binding.handlePopRoute();
    await settle(t, 2);
    expect(names(), ['a', 'b', 'c']);
    // حذف كل المحفوظ من النوع المختار: ملاحظة قصيرة بلا خطأ
    filter.set(() => filter.kind = catalog.firstWhere((c) => c.def?.id == 'eta-1-appeal-petition'));
    await t.runAsync(() => store.deleteForm('a'));
    await settle(t, 2);
    expect(find.text('لا توجد نماذج محفوظة بهذا الاختيار'), findsOneWidget);
  });

  testWidgets('السحب بين الأقسام الأربعة يتبع الإصبع، ولليمين يذهب للتالي، والرجوع خطوة واحدة', (t) async {
    final now = DateTime(2026, 12, 23);
    for (final id in ['eta-2-appeal-session', 'eta-5-appeal-committee-session']) {
      await t.runAsync(() => store.saveForm(SavedForm(id: id, formId: id, title: 'محفوظ $id', values: const {}, createdAt: now, updatedAt: now)));
    }
    await start(t, const Shell());
    final screen = find.byType(PageView);
    double mark() => t.getCenter(find.byKey(const ValueKey('tab-mark'))).dx;
    double icon(String l) => t.getCenter(find.text(l).last).dx;
    int tab() => [
      for (final l in ['الموسوعة', 'المحفوظات', 'جهاتي', 'المزيد']) icon(l),
    ].indexWhere((x) => (x - mark()).abs() < 2);
    Future<void> swipe(double dx, [double dy = 0]) async {
      await t.flingFrom(t.getCenter(screen) + const Offset(0, 120), Offset(dx, dy), 1200);
      await settle(t, 3);
    }

    expect(tab(), 0);
    // نصف سحبة: التظليل بين الأيقونتين، وتركها قبل النصف يرجعها
    final g = await t.startGesture(const Offset(100, 560));
    for (var i = 0; i < 8; i++) {
      await g.moveBy(const Offset(20, 0));
      await t.pump(const Duration(milliseconds: 60));
    }
    expect(mark(), lessThan(icon('الموسوعة') - 15));
    expect(mark(), greaterThan(icon('المحفوظات') + 15));
    await t.pump(const Duration(milliseconds: 400));
    await g.up();
    await settle(t, 3);
    expect(tab(), 0);
    // المحفوظات بنوعين: السحب ينقل للقسم التالي مباشرة
    for (final want in [1, 2, 3, 3]) {
      await swipe(300);
      expect(tab(), want);
    }
    for (final want in [2, 1]) {
      await t.binding.handlePopRoute();
      await settle(t, 3);
      expect(tab(), want);
    }
    // التمرير الرأسي لا يقلب القسم، والسحب العكسي يرجع
    await swipe(0, -200);
    expect(tab(), 1);
    await swipe(-300);
    expect(tab(), 0);
    // الضغط كما هو، ولو عن بعد أو مرتين بسرعة
    await t.tap(find.text('جهاتي'));
    await t.pump(const Duration(milliseconds: 60));
    await t.tap(find.text('المزيد'));
    await settle(t, 3);
    expect(tab(), 3);
    await t.binding.handlePopRoute();
    await settle(t, 3);
    expect(tab(), 2);
    // قائمة مفتوحة في المحفوظات تُغلق عند الانتقال
    await t.tap(find.text('المحفوظات').last);
    await settle(t, 3);
    await t.tap(find.text('كل الفترات'));
    await settle(t, 2);
    await swipe(300);
    expect(tab(), 2);
    await swipe(-300);
    expect(find.text('شهر معين'), findsNothing);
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
    // ثم القسم السابق بترتيب الفتح، ثم سؤال الخروج
    await t.tap(find.text('جهاتي'));
    await settle(t, 1);
    await t.tap(find.text('المزيد'));
    await settle(t, 1);
    await t.binding.handlePopRoute();
    await settle(t, 1);
    expect(find.text('سجّل جهتك مرة واحدة'), findsOneWidget);
    await t.binding.handlePopRoute();
    await settle(t, 1);
    expect(find.text('الخروج من التطبيق؟'), findsNothing);
    await t.binding.handlePopRoute();
    await settle(t, 2);
    expect(find.text('الخروج من التطبيق؟'), findsOneWidget);
    await t.tap(find.text('إلغاء'));
    await settle(t, 2);
    expect(find.byType(Shell), findsOneWidget);
  });

  testWidgets('الحذف ينقل إلى السلة، والاسترجاع يعيده، والحذف النهائي نهائي', (t) async {
    final now = DateTime(2026, 12, 23);
    await t.runAsync(() => store.saveForm(SavedForm(id: 'a', formId: 'eta-2-appeal-session', title: 'إخطار', values: {'taxpayer': 'شركة أ'}, createdAt: now, updatedAt: now)));
    await t.runAsync(() => store.saveBody(Body(id: 'b', kind: BodyKind.office, data: {'name': 'مأمورية'})));
    await start(t, const SavedScreen('a'));
    await t.tap(find.byTooltip('خيارات'));
    await settle(t, 2);
    await t.tap(find.text('حذف من المحفوظات'));
    await settle(t, 2);
    await t.tap(find.text('حذف'));
    await settle(t, 3);
    expect(store.forms, isEmpty);
    await t.runAsync(() => store.deleteBody('b'));
    expect(store.bodies, isEmpty);
    await t.pumpWidget(const SizedBox());
    final again = AppStore(dir);
    await t.runAsync(again.load);
    expect(again.trash.length, 2);
    store = again;
    await start(t, const TrashScreen());
    await t.tap(find.text('إخطار'));
    await settle(t, 2);
    await t.tap(find.text('استرجاع'));
    await settle(t, 3);
    expect(store.forms.single.taxpayer, 'شركة أ');
    await t.tap(find.text('مأمورية'));
    await settle(t, 2);
    await t.tap(find.text('حذف نهائي'));
    await settle(t, 2);
    await t.tap(find.text('حذف نهائي').last);
    await settle(t, 3);
    expect(store.trash, isEmpty);
    expect(find.text('السلة فارغة'), findsOneWidget);
    await t.pump(const Duration(seconds: 4));
  });

  testWidgets('النسخة الاحتياطية: تُحفظ وتُسترجع على جهاز آخر، ولا تمسح الأحدث', (t) async {
    final d1 = DateTime(2026, 12, 1), d2 = DateTime(2026, 12, 20);
    SavedForm f(String id, String n, DateTime d) => SavedForm(id: id, formId: 'eta-2-appeal-session', title: 'إخطار', values: {'taxpayer': n}, createdAt: d1, updatedAt: d);
    await t.runAsync(() async {
      await store.saveForms([f('a', 'قديم', d1), f('b', 'ثاني', d1)]);
      await store.saveBody(Body(id: 'x', kind: BodyKind.office, data: {'name': 'مأمورية'}));
      await store.setSetting('formTypes', ['نموذج إضافي']);
    });
    late List<int> file;
    BackupScreen.debugSave = (n, b) async {
      expect(n, endsWith('.json'));
      file = b;
      return true;
    };
    addTearDown(() => BackupScreen.debugSave = BackupScreen.debugPick = null);
    await start(t, const BackupScreen());
    await t.tap(find.text('حفظ نسخة احتياطية'));
    await settle(t, 3);
    await t.pumpWidget(const SizedBox());
    final dir2 = Directory.systemTemp.createTempSync('flow2');
    addTearDown(() => dir2.deleteSync(recursive: true));
    store = AppStore(dir2);
    await t.runAsync(() => store.saveForm(f('a', 'أحدث', d2)));
    BackupScreen.debugPick = () async => Uint8List.fromList('{"x":1}'.codeUnits);
    await start(t, const BackupScreen());
    await t.tap(find.text('استرجاع من ملف'));
    await settle(t, 2);
    expect(find.text('هذا الملف ليس نسخة احتياطية من الموسوعة'), findsOneWidget);
    BackupScreen.debugPick = () async => Uint8List.fromList(file);
    await t.pump(const Duration(seconds: 4));
    await settle(t, 2);
    await t.tap(find.text('استرجاع من ملف'));
    await settle(t, 2);
    await t.tap(find.text('استرجاع'));
    await settle(t, 3);
    expect({for (final x in store.forms) x.id: x.taxpayer}, {'a': 'أحدث', 'b': 'ثاني'});
    expect(store.bodies.single.name, 'مأمورية');
    expect(store.extraFormTypes, ['نموذج إضافي']);
    await t.pump(const Duration(seconds: 4));
  });

  test('ما مر عليه 30 يوماً في السلة يُحذف نهائياً عند الفتح', () async {
    await store.load();
    store.trash.addAll([
      TrashItem(isForm: true, data: {'id': 'old', 'title': 'قديم'}, at: DateTime.now().subtract(const Duration(days: 31))),
      TrashItem(isForm: true, data: {'id': 'new', 'title': 'جديد'}, at: DateTime.now().subtract(const Duration(days: 29))),
    ]);
    await store.purgeTrash(TrashItem(isForm: true, data: {}, at: DateTime(2026)));
    final again = AppStore(dir);
    await again.load();
    expect(again.trash.single.id, 'new');
    expect(again.trash.single.daysLeft(DateTime.now()), 1);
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
