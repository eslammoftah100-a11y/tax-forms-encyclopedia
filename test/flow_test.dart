import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tax_forms_encyclopedia/catalog.dart';
import 'package:tax_forms_encyclopedia/data/models.dart';
import 'package:tax_forms_encyclopedia/data/store.dart';
import 'package:tax_forms_encyclopedia/forms/forms.dart';
import 'package:tax_forms_encyclopedia/logic/saved_query.dart';
import 'package:tax_forms_encyclopedia/logic/search.dart';
import 'package:tax_forms_encyclopedia/logic/session.dart';
import 'package:tax_forms_encyclopedia/logic/trial.dart';
import 'package:tax_forms_encyclopedia/main.dart';
import 'package:tax_forms_encyclopedia/screens/backup.dart';
import 'package:tax_forms_encyclopedia/screens/bodies.dart';
import 'package:tax_forms_encyclopedia/screens/fill.dart';
import 'package:tax_forms_encyclopedia/screens/form_page.dart';
import 'package:tax_forms_encyclopedia/screens/home.dart';
import 'package:tax_forms_encyclopedia/screens/law.dart';
import 'package:tax_forms_encyclopedia/screens/more.dart';
import 'package:tax_forms_encyclopedia/screens/preview.dart';
import 'package:tax_forms_encyclopedia/screens/saved.dart';
import 'package:tax_forms_encyclopedia/screens/shell.dart';
import 'package:tax_forms_encyclopedia/screens/splash.dart';
import 'package:tax_forms_encyclopedia/screens/trash.dart';
import 'package:tax_forms_encyclopedia/services/output.dart';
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

  testWidgets('صحيفة الطعن: النموذج المطعون عليه من القائمة يعلّم نوع الضريبة، و«إضافة نموذج آخر» تُحفظ في القائمة', (t) async {
    await start(t, FillScreen(def: def('eta-1-appeal-petition')));
    await t.tap(find.text('المطعون عليه').first);
    await settle(t, 3);
    Future<void> pick(String from, String to) async {
      await t.tap(find.text(from).last);
      await settle(t, 3);
      await t.ensureVisible(find.text(to).last);
      await t.tap(find.text(to).last);
      await settle(t, 3);
    }

    await pick('على النموذج رقم', '19 دمغة');
    expect(find.text('ضريبة الدمغة'), findsOneWidget);
    await pick('19 دمغة', '15 قيمة مضافة');
    expect(find.text('ضريبة القيمة المضافة'), findsOneWidget);
    await pick('ضريبة القيمة المضافة', 'رسم التنمية');
    expect(find.text('رسم التنمية'), findsOneWidget);
    await pick('15 قيمة مضافة', 'إضافة نموذج آخر');
    await t.enterText(find.byType(TextField).last, '7 ملاهي');
    await t.tap(find.text('حفظ').last);
    await settle(t, 6);
    expect(store.extraFormTypes, ['7 ملاهي']);
    await t.tap(find.text('حفظ على الجهاز'));
    await settle(t);
    expect(store.forms.single.values, {'formType': '7 ملاهي', 'taxType': 'رسم التنمية'});
    expect(store.forms.single.title, contains('7 ملاهي'));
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

  testWidgets('اللون والوضع من «المزيد»: يتغيران فوراً ويُحفظان، و«حسب الموبايل» يتبعه مباشرة', (t) async {
    addTearDown(t.platformDispatcher.clearAllTestValues);
    await start(t, const Shell(tab: 3));
    expect(Look.cur, Look.white);
    Future<void> pick(String name, Look want, String msg) async {
      await t.tap(find.text(name).hitTestable());
      await settle(t, 6);
      expect(Look.of(t.element(find.text('المظهر'))), want, reason: name);
      // الشاشات المبنية قبل التغيير أخذت الألوان الجديدة
      expect(t.widget<Text>(find.text('المظهر')).style!.color, want.main);
      expect(find.text(msg), findsOneWidget);
      await t.pump(const Duration(seconds: 5));
    }

    await pick('أخضر', Look.green, 'تم اختيار اللون الأخضر');
    await pick('ليلي', Look.greenNight, 'تم اختيار الوضع الليلي');
    await pick('رملي', Look.sandNight, 'تم اختيار اللون الرملي');
    await pick('حسب الموبايل', Look.sand, 'تم اختيار وضع الموبايل');
    t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await settle(t, 1);
    expect(t.widget<Text>(find.text('المظهر')).style!.color, Look.sandNight.main);
    t.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await settle(t, 1);
    expect(t.widget<Text>(find.text('المظهر')).style!.color, Look.sand.main);
    final again = AppStore(dir);
    await t.runAsync(again.load);
    expect((LookColor.of(again.lookId), LookMode.of(again.modeId)), (LookColor.sand, LookMode.auto));
    // من نسخة 1.1: لونه كما هو، ونهاري
    expect((LookColor.of('blue'), LookMode.of(null)), (LookColor.blue, LookMode.day));
  });

  testWidgets('الموسوعة: 106 نماذج كلها متاحة، والبحث يفتح أي نموذج', (t) async {
    expect(catalog.length, 106);
    expect(allReady, isTrue);
    expect({for (final c in catalog) c.def!.id}.length, 106);
    await start(t, const Shell());
    expect(find.text('106 نماذج في إحدى عشرة مجموعة'), findsOneWidget);
    expect(find.textContaining('قادمة'), findsNothing);
    await t.enterText(find.byType(TextField).first, '٢ طعن');
    await settle(t, 2);
    expect(find.text('نموذج 2 طعن'), findsOneWidget);
    await t.enterText(find.byType(TextField).first, 'عقار مملوك');
    await settle(t, 2);
    await t.tap(find.textContaining('عقار مملوك').last);
    await settle(t, 2);
    expect(find.byType(FormPage), findsOneWidget);
    await t.pump(const Duration(seconds: 4));
  });

  testWidgets('نماذج الموضوع الواحد وراء بعضها، وعنوانه يظهر مرة واحدة', (t) async {
    for (final g in FormGroup.values) {
      final l = [for (final c in catalog) if (c.group == g) c.topic];
      expect(l.toSet().length == 1 || !l.contains(''), isTrue, reason: g.title);
      expect([for (final (i, x) in l.indexed) if (i == 0 || l[i - 1] != x) x].length, l.toSet().length, reason: g.title);
    }
    expect([for (final c in catalog) if (c.topic == 'التقسيط') c.no], ['قرار تقسيط', '1 تقسيط', '3 تقسيط', '5 تقسيط', '7 تقسيط']);
    await start(t, const GroupScreen(FormGroup.collection));
    await t.drag(find.byType(ListView), const Offset(0, -500));
    await settle(t, 2);
    expect(find.text('التقسيط'), findsOneWidget);
    expect(find.text('استمارة 7 تقسيط'), findsOneWidget);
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
    await start(t, const Shell(tab: 1));
    await t.tap(find.text('إخطار'));
    await settle(t, 3);
    final del = find.descendant(of: find.byType(SavedScreen), matching: find.byTooltip('حذف النموذج'));
    await t.tap(del);
    await settle(t, 2);
    expect(find.textContaining('سيُنقل «إخطار» الخاص بـ«شركة أ»'), findsOneWidget);
    await t.tap(find.text('إلغاء'));
    await settle(t, 2);
    expect(store.forms.length, 1);
    await t.tap(del);
    await settle(t, 2);
    await t.tap(find.text('حذف'));
    await settle(t, 6);
    expect(store.forms, isEmpty);
    expect(find.byType(SavedScreen), findsNothing);
    expect(find.text('تم نقل النموذج إلى سلة المهملات'), findsOneWidget);
    // الجهة من قائمة «جهاتي»: إلغاء ثم تأكيد
    await t.pumpWidget(const SizedBox());
    await start(t, const Shell(tab: 2));
    for (final (press, left) in [('إلغاء', 1), ('حذف', 0)]) {
      await t.tap(find.byTooltip('حذف الجهة'));
      await settle(t, 2);
      expect(find.textContaining('ستُنقل «مأمورية»'), findsOneWidget);
      await t.tap(find.text(press));
      await settle(t, 6);
      expect(store.bodies.length, left);
    }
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

  testWidgets('الحذف من قائمة المحفوظات مع فلتر: تأكيد بالاسم، والعدد يتحدث، والاسترجاع بتاريخه، والتفريغ بتأكيد', (t) async {
    const id = 'eta-2-appeal-session';
    SavedForm f(String i, String who, DateTime d, [String form = id]) => SavedForm(id: i, formId: form, title: savedTitle(def(form), const {}), values: {'taxpayer': who}, createdAt: d, updatedAt: d);
    await t.runAsync(
      () => store.saveForms([
        f('a', 'شركة أ', DateTime(2026, 12, 3)),
        f('b', 'شركة ب', DateTime(2026, 12, 9)),
        f('c', 'شركة ج', DateTime(2026, 11, 2)),
        f('d', 'شركة د', DateTime(2026, 12, 4), 'eta-1-appeal-petition'),
      ]),
    );
    final filter = SavedFilter(clock: () => DateTime(2026, 12, 24));
    await start(t, Shell(tab: 1, filter: filter));
    filter.set(() {
      filter.kind = catalog.firstWhere((c) => c.def?.id == id);
      filter.period = const SavedPeriod(PeriodKind.thisMonth);
    });
    await settle(t, 2);
    List<String> rows() => [for (final w in t.widgetList<SavedRow>(find.byType(SavedRow))) w.f.id];
    Future<void> del(String i, String press) async {
      await t.tap(find.descendant(of: find.byKey(ValueKey(i)), matching: find.byTooltip('حذف النموذج')));
      await settle(t, 2);
      expect(find.textContaining('الخاص بـ«${store.forms.firstWhere((x) => x.id == i).taxpayer}»'), findsOneWidget);
      await t.tap(find.text(press));
      await settle(t, 6);
    }

    expect(rows(), ['b', 'a']);
    expect(find.text('نموذجان'), findsOneWidget);
    await del('b', 'إلغاء');
    expect(rows(), ['b', 'a']);
    // الرجوع من رسالة التأكيد إلغاء أيضاً
    await t.tap(find.byTooltip('حذف النموذج').first);
    await settle(t, 2);
    await t.binding.handlePopRoute();
    await settle(t, 2);
    expect(store.forms.length, 4);
    await del('b', 'حذف');
    expect(find.text('تم نقل النموذج إلى سلة المهملات'), findsOneWidget);
    expect(rows(), ['a']);
    expect(find.text('نموذج واحد'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await del('a', 'حذف');
    expect(rows(), isEmpty);
    expect(find.text('لا توجد نماذج محفوظة بهذا الاختيار'), findsOneWidget);
    expect({for (final x in store.forms) x.id}, {'c', 'd'});
    // الاسترجاع يعيد النموذج بتاريخه، فيرجع إلى مكانه في الفلتر
    unawaited(store.restoreTrash(store.trash.firstWhere((x) => x.id == 'b')));
    await settle(t, 6);
    expect(rows(), ['b']);
    expect(store.forms.firstWhere((x) => x.id == 'b').updatedAt, DateTime(2026, 12, 9));
    // إفراغ السلة: إلغاء ثم تأكيد
    await t.pumpWidget(const SizedBox());
    await start(t, const TrashScreen());
    for (final (press, left) in [('إلغاء', 1), ('تأكيد', 0)]) {
      await t.tap(find.text('إفراغ سلة المهملات'));
      await settle(t, 2);
      expect(find.textContaining('ولا يمكن استرجاعه'), findsOneWidget);
      await t.tap(find.text(press));
      await settle(t, 6);
      expect(store.trash.length, left);
    }
    expect(find.text('تم إفراغ سلة المهملات'), findsOneWidget);
    expect(store.forms.length, 3);
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('لو تعذرت الكتابة على الجهاز: السبب بدل «تم»، ولا يتغير شيء', (t) async {
    final d = DateTime(2026, 12, 9);
    await t.runAsync(() async {
      await store.saveForm(SavedForm(id: 'a', formId: 'eta-2-appeal-session', title: 'إخطار', values: {'taxpayer': 'شركة أ'}, createdAt: d, updatedAt: d));
      await store.saveBody(Body(id: 'b', kind: BodyKind.office, data: {'name': 'مأمورية'}));
      await store.saveForm(SavedForm(id: 'x', formId: 'eta-2-appeal-session', title: 'محذوف', values: const {}, createdAt: d, updatedAt: d));
      await store.deleteForm('x');
    });
    dir.deleteSync(recursive: true);
    addTearDown(() => dir.createSync(recursive: true));
    Future<void> fails(Widget home, String msg, Future<void> Function() go) async {
      await t.pumpWidget(const SizedBox());
      await start(t, home);
      await go();
      await settle(t, 6);
      expect(find.textContaining(msg), findsOneWidget, reason: msg);
      expect(find.textContaining('تأكد من وجود مساحة'), findsOneWidget);
      expect(find.textContaining(RegExp('^تم ')), findsNothing, reason: msg);
      expect(([for (final x in store.forms) x.id], [for (final x in store.bodies) x.id], store.trash.length, store.lawNo, store.fontStep).toString(), '([a], [b], 1, 152, 0)', reason: msg);
      await t.pump(const Duration(seconds: 5));
    }

    Future<void> tap(Finder f) async {
      await t.tap(f);
      await settle(t, 2);
    }

    await fails(const Shell(tab: 1), 'لم يُحذف النموذج', () async {
      await tap(find.byTooltip('حذف النموذج'));
      await tap(find.text('حذف'));
    });
    await fails(const Shell(tab: 2), 'لم تُحذف الجهة', () async {
      await tap(find.byTooltip('حذف الجهة'));
      await tap(find.text('حذف'));
    });
    await fails(BodyEdit(kind: BodyKind.office, edit: store.bodies.single), 'لم تُحفظ الجهة', () => tap(find.text('حفظ')));
    await fails(const TrashScreen(), 'لم يتم الإفراغ', () async {
      await tap(find.text('إفراغ سلة المهملات'));
      await tap(find.text('تأكيد'));
    });
    await fails(const TrashScreen(), 'لم يُسترجع النموذج', () async {
      await tap(find.text('محذوف'));
      await tap(find.text('استرجاع'));
    });
    await fails(const FontScreen(), 'لم يتغير حجم الخط', () => tap(find.text('كبير')));
    await fails(const LawScreen(), 'لم يُحفظ رقم القانون', () async {
      await t.enterText(find.byType(TextField).first, '200');
      await tap(find.text('حفظ'));
    });
  });

  testWidgets('الجهة والقانون: الخروج بلا حفظ يسأل أولاً، والحفظ مباشر برسالته', (t) async {
    await t.runAsync(() => store.saveBody(Body(id: 'b', kind: BodyKind.office, data: {'name': 'مأمورية'})));
    await start(t, const Shell(tab: 2));
    Future<void> open() async {
      await t.tap(find.text('مأمورية').first);
      await settle(t, 3);
    }

    Future<void> back() async {
      await t.binding.handlePopRoute();
      await settle(t, 3);
    }

    // بلا تغيير: يخرج مباشرة
    await open();
    await back();
    expect(find.byType(BodyEdit), findsNothing);
    // بتغيير: سؤال، والرجوع منه يبقيه في الشاشة، ثم خروج بلا حفظ، ثم حفظ وخروج
    await open();
    await t.enterText(find.byType(TextField).first, 'مأمورية جديدة');
    await back();
    expect(find.text('تحفظ الجهة قبل الخروج؟'), findsOneWidget);
    await back();
    expect(find.byType(BodyEdit), findsOneWidget);
    await back();
    await t.tap(find.text('خروج بلا حفظ'));
    await settle(t, 3);
    expect(find.byType(BodyEdit), findsNothing);
    expect(store.bodies.single.name, 'مأمورية');
    await open();
    await t.enterText(find.byType(TextField).first, 'مأمورية جديدة');
    await back();
    await t.tap(find.text('حفظ وخروج'));
    await settle(t, 6);
    expect(find.byType(BodyEdit), findsNothing);
    expect(find.text('تم حفظ التعديل'), findsOneWidget);
    expect(store.bodies.single.name, 'مأمورية جديدة');
    await t.pump(const Duration(seconds: 5));

    await t.pumpWidget(const SizedBox());
    // رقم القانون داخل صفحة طلب إنهاء المنازعة لا في «المزيد»، ومعه علامة معلومات بالرقم الحالي
    await start(t, const Shell(tab: 3));
    expect(find.textContaining('قانون إنهاء المنازعات'), findsNothing);
    await t.pumpWidget(const SizedBox());
    await start(t, FormPage(itemById(kDisputeId)!));
    await t.tap(find.byTooltip('معلومات عن رقم القانون'));
    await settle(t, 3);
    expect(find.textContaining('المكتوب في النموذج الآن هو القانون رقم 152 لسنة 2026.'), findsOneWidget);
    await t.tap(find.text('فهمت'));
    await settle(t, 3);
    await t.tap(find.text('اضغط هنا لتعديل رقم القانون'));
    await settle(t, 3);
    await t.enterText(find.byType(TextField).first, '200');
    await back();
    expect(find.text('تحفظ التعديل قبل الخروج؟'), findsOneWidget);
    await t.tap(find.text('حفظ وخروج'));
    await settle(t, 6);
    expect(store.lawNo, '200');
    expect(find.text('طلب إنهاء منازعة ضريبية (القانون 200 لسنة 2026)'), findsOneWidget);
    expect(find.text('المكتوب الآن: القانون رقم 200 لسنة 2026'), findsOneWidget);
    expect(find.text('تم حفظ رقم القانون وسنته'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('قائمة نماذج الربط والمظهر والخط: «تم» بعد كل تغيير، والحذف بتأكيد', (t) async {
    await start(t, const FormTypesScreen());
    Future<void> add() async {
      await t.tap(find.text('إضافة نموذج'));
      await settle(t, 2);
      await t.enterText(find.byType(TextField), 'نموذج 99');
      await t.tap(find.text('حفظ'));
      await settle(t, 6);
    }

    await add();
    expect(find.text('تم إضافة النموذج إلى القائمة'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await add();
    expect(find.text('«نموذج 99» موجود في القائمة'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await t.scrollUntilVisible(find.byTooltip('حذف من القائمة'), 200);
    for (final (press, left) in [('إلغاء', 1), ('حذف', 0)]) {
      await t.tap(find.byTooltip('حذف من القائمة'));
      await settle(t, 2);
      await t.tap(find.text(press));
      await settle(t, 6);
      expect(store.extraFormTypes.length, left);
    }
    expect(find.text('تم الحذف من القائمة'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await t.pumpWidget(const SizedBox());
    await start(t, const Shell(tab: 3));
    await t.tap(find.text('أزرق'));
    await settle(t, 6);
    expect(find.text('تم اختيار اللون الأزرق'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('المشاركة وWord والطباعة: «تم» حين يُسلَّم الملف فقط', (t) async {
    addTearDown(() => debugDeliver = null);
    var ok = true;
    String? got;
    debugDeliver = (n) async {
      got = n;
      return ok;
    };
    final d = def('eta-2-appeal-session');
    late FormPages pages;
    await t.runAsync(() async => pages = await renderFormChecked(d, const {'taxpayer': 'شركة أ'}, await formStyle()));
    await start(t, PreviewScreen(def: d, values: const {'taxpayer': 'شركة أ'}, pages: pages, name: 'ملف'));
    for (final (press, ext, msg) in [('مشاركة PDF', '.pdf', 'تم تسليم ملف PDF للتطبيق الذي اخترته'), ('طباعة', '', 'تم إرسال النموذج للطباعة')]) {
      for (final done in [false, true]) {
        ok = done;
        await t.tap(find.text(press));
        await settle(t, 8);
        expect(got, 'ملف$ext');
        expect(find.text(msg), done ? findsOneWidget : findsNothing);
        await t.pump(const Duration(seconds: 5));
      }
    }
    ok = true;
    for (final (press, msg) in [('مشاركة', 'تم تسليم ملف Word للتطبيق الذي اخترته'), ('فتح للتعديل', 'تم فتح ملف Word')]) {
      await t.tap(find.text('Word'));
      await settle(t, 2);
      await t.tap(find.text(press));
      await settle(t, 10);
      expect(got, 'ملف.docx');
      expect(find.text(msg), findsOneWidget);
      await t.pump(const Duration(seconds: 5));
    }
  });

  testWidgets('بيانات الجهة لا تستبدل ما كُتب قبل سؤال، و«حفظ وخروج» يقول تم', (t) async {
    await t.runAsync(() => store.saveBody(Body(id: 'b', kind: BodyKind.innerCommittee, data: {'name': 'اللجنة الأولى', 'seat': 'المقر'}, auto: false)));
    final d = def('eta-2-appeal-session'), now = DateTime(2026, 12, 9);
    final f = SavedForm(id: 'a', formId: d.id, title: 'إخطار', values: const {'inner_name': 'لجنة كتبتها'}, createdAt: now, updatedAt: now);
    await t.runAsync(() => store.saveForm(f));
    await start(t, const SavedScreen('a'));
    await t.tap(find.text('تعديل'));
    await settle(t, 3);
    await t.tap(find.text(tabName(kBodySection)).first);
    await settle(t, 3);
    await t.tap(find.textContaining('املأ من جهاتي').hitTestable());
    await settle(t, 2);
    expect(find.text('استبدال المكتوب؟'), findsOneWidget);
    await t.tap(find.text('إلغاء'));
    await settle(t, 2);
    expect(find.text('لجنة كتبتها'), findsOneWidget);
    await t.tap(find.textContaining('املأ من جهاتي').hitTestable());
    await settle(t, 2);
    await t.tap(find.text('استبدال'));
    await settle(t, 3);
    expect(find.text('لجنة كتبتها'), findsNothing);
    await t.pump(const Duration(seconds: 5));
    await t.binding.handlePopRoute();
    await settle(t, 2);
    await t.tap(find.text('حفظ وخروج'));
    await settle(t, 6);
    expect(find.text('تم حفظ التعديل'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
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
