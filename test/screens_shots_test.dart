import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tax_forms_encyclopedia/catalog.dart';
import 'package:tax_forms_encyclopedia/data/models.dart';
import 'package:tax_forms_encyclopedia/data/store.dart';
import 'package:tax_forms_encyclopedia/forms/eta/appeal_notices.dart';
import 'package:tax_forms_encyclopedia/logic/session.dart';
import 'package:tax_forms_encyclopedia/logic/trial.dart';
import 'package:tax_forms_encyclopedia/main.dart';
import 'package:tax_forms_encyclopedia/screens/about.dart';
import 'package:tax_forms_encyclopedia/screens/fill.dart';
import 'package:tax_forms_encyclopedia/screens/form_page.dart';
import 'package:tax_forms_encyclopedia/screens/home.dart';
import 'package:tax_forms_encyclopedia/screens/saved.dart';
import 'package:tax_forms_encyclopedia/screens/shell.dart';
import 'package:tax_forms_encyclopedia/screens/splash.dart';
import 'package:tax_forms_encyclopedia/ui/look.dart';

import 'helper.dart';

/// يصوّر شاشات التطبيق الحقيقية بالشكلين في build/shots. SCALE=1.3 لتكبير الخط، وW=360 للعرض.
void main() {
  testWidgets('صور الشاشات', (t) async {
    debugDisableShadows = false;
    final env = Platform.environment;
    final w = double.parse(env['W'] ?? '390'), h = double.parse(env['H'] ?? '844'), scale = double.parse(env['SCALE'] ?? '1');
    await t.runAsync(loadUiFonts);
    final dir = Directory.systemTemp.createTempSync('shots');
    final out = Directory('build/shots')..createSync(recursive: true);
    t.view.devicePixelRatio = 2;
    t.view.physicalSize = Size(w * 2, h * 2);
    t.view.padding = const FakeViewPadding(top: 68, bottom: 32);
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);

    final store = AppStore(dir);
    await t.runAsync(() async {
      await loadVersion();
      await store.load();
      await store.saveBody(Body(id: 'b1', kind: BodyKind.innerCommittee, data: {'name': 'اللجنة الداخلية الأولى', 'seat': 'مقر توضيحي', 'phone': '0300000000'}));
      await store.saveBody(Body(id: 'b2', kind: BodyKind.office, data: {'name': 'مأمورية توضيحية', 'region': 'منطقة توضيحية'}));
    });
    const v = {
      'regNo': '123456789',
      'taxpayer': 'شركة النموذج التوضيحي',
      'activity': 'تجارة أدوات مكتبية',
      'entity': 'شركة تضامن',
      'address': 'شارع التجربة، الإسكندرية',
      'office': 'مأمورية توضيحية',
      'taxKind': ['ضريبة الدخل'],
      'appealNo': '25 لسنة 2026',
      'sessionDay': 'الأربعاء',
      'sessionDate': '30/12/2026',
      'sessionHour': '10 صباحاً',
    };
    final d = DateTime(2026, 12, 23);
    final f = SavedForm(id: 'f1', formId: formAppealSession.id, title: formAppealSession.title, values: v, createdAt: d, updatedAt: d);
    await t.runAsync(() => store.saveForm(f));
    final item = catalog.firstWhere((c) => c.def?.id == formAppealSession.id);

    Future<void> shot(String name, Widget home, {Future<void> Function()? act}) async {
      final key = GlobalKey();
      await t.pumpWidget(
        RepaintBoundary(
          key: key,
          child: EncyclopediaApp(key: UniqueKey(), store: store, home: home),
        ),
      );
      await t.runAsync(() async {
        for (final e in find.byType(Image).evaluate()) {
          await precacheImage((e.widget as Image).image, e);
        }
      });
      await t.pump(const Duration(milliseconds: 1200));
      if (act != null) await act();
      for (var i = 0; i < 4; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
        await t.pump(const Duration(milliseconds: 300));
      }
      expect(t.takeException(), isNull, reason: name);
      await t.runAsync(() async {
        final im = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
        File('${out.path}/$name.png').writeAsBytesSync((await im.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
      });
    }

    for (final look in ['white', 'blue']) {
      if (kTrial) await t.runAsync(() => store.saveForms(trialForms((d) => d, d)));
      await t.runAsync(() => store.setSetting('look', look == 'blue' ? 'blue' : null));
      await shot('$look-1-splash', Splash(ready: Completer<void>().future, next: (_) => const SizedBox()));
      await shot('$look-2-home', const Shell());
      await shot('$look-3-group', const GroupScreen(FormGroup.registration));
      await shot('$look-4-fill', FillScreen(def: item.def!, edit: f));
      await shot('$look-5-about', const AboutScreen());
      await shot('$look-6-form', FormPage(item));
      await shot('$look-7-saved', const Shell(tab: 1));
      await shot('$look-8-bodies', const Shell(tab: 2));
      await shot('$look-9-more', const Shell(tab: 3));
      await shot('$look-10-savedform', const SavedScreen('f1'));
      await shot(
        '$look-11-about-end',
        const AboutScreen(),
        act: () async {
          await t.drag(find.byType(ListView).first, const Offset(0, -900));
          await t.pump();
        },
      );
      await shot(
        '$look-12-fill-body',
        FillScreen(def: item.def!),
        act: () async {
          await t.tap(find.text(tabName(kBodySection)).first);
          await t.pump();
        },
      );
      if (kTrial) {
        await shot(
          '$look-13-saved-kind',
          const Shell(tab: 1),
          act: () async {
            await t.ensureVisible(find.text('2 طعن'));
            await t.pumpAndSettle();
            await t.tap(find.text('2 طعن'));
            await t.pump();
          },
        );
      }
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 7));
    dir.deleteSync(recursive: true);
    debugDisableShadows = true;
  }, timeout: const Timeout(Duration(minutes: 5)));
}
