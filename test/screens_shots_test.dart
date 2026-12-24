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
import 'package:tax_forms_encyclopedia/forms/forms.dart';
import 'package:tax_forms_encyclopedia/logic/session.dart';
import 'package:tax_forms_encyclopedia/logic/trial.dart';
import 'package:tax_forms_encyclopedia/main.dart';
import 'package:tax_forms_encyclopedia/screens/about.dart';
import 'package:tax_forms_encyclopedia/screens/backup.dart';
import 'package:tax_forms_encyclopedia/screens/fill.dart';
import 'package:tax_forms_encyclopedia/screens/form_page.dart';
import 'package:tax_forms_encyclopedia/screens/guide.dart';
import 'package:tax_forms_encyclopedia/screens/home.dart';
import 'package:tax_forms_encyclopedia/screens/intro.dart';
import 'package:tax_forms_encyclopedia/screens/more.dart';
import 'package:tax_forms_encyclopedia/screens/saved.dart';
import 'package:tax_forms_encyclopedia/screens/bodies.dart';
import 'package:tax_forms_encyclopedia/ui/widgets.dart';
import 'package:tax_forms_encyclopedia/screens/shell.dart';
import 'package:tax_forms_encyclopedia/screens/splash.dart';
import 'package:tax_forms_encyclopedia/screens/trash.dart';
import 'package:tax_forms_encyclopedia/screens/updates.dart';
import 'package:tax_forms_encyclopedia/services/update_service.dart';
import 'package:tax_forms_encyclopedia/ui/look.dart';
import 'package:tax_forms_encyclopedia/ui/update_sheet.dart';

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
      if (env['FONT'] != null) await store.setSetting('font', int.parse(env['FONT']!));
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
    await t.runAsync(() async {
      await store.saveForm(SavedForm(id: 'del', formId: f.formId, title: f.title, values: const {'taxpayer': 'شركة محذوفة'}, createdAt: d, updatedAt: d));
      await store.deleteForm('del');
    });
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

    // LOOKS=white,blue-night … (الافتراضي: الشكلان الأصليان نهاراً)
    for (final look in (env['LOOKS'] ?? 'white,blue').split(',')) {
      if (kTrial) await t.runAsync(() => store.saveForms(trialForms((d) => d, d)));
      final color = look.split('-').first;
      await t.runAsync(() => store.setSettings({'look': color == 'white' ? null : color, 'mode': look.endsWith('-night') ? 'night' : null}));
      await shot('$look-1-splash', Splash(ready: Completer<void>().future, next: (_) => const SizedBox()));
      await shot('$look-2-home', const Shell());
      await shot('$look-3-group', const GroupScreen(FormGroup.registration));
      for (final g in [FormGroup.audit, FormGroup.appeal, FormGroup.collection]) {
        await shot('$look-3-${g.name}', GroupScreen(g));
      }
      await shot('$look-4-fill', FillScreen(def: item.def!, edit: f));
      await shot('$look-5-about', const AboutScreen());
      await shot('$look-6-form', FormPage(item));
      final dispute = itemById(kDisputeId)!;
      await shot('$look-6-dispute', FormPage(dispute));
      await shot(
        '$look-6-dispute-info',
        FormPage(dispute),
        act: () async {
          if (h < 800) await t.drag(find.byType(ListView).first, const Offset(0, -400));
          await t.pumpAndSettle();
          await t.tap(find.byTooltip('معلومات عن رقم القانون'));
          await t.pumpAndSettle();
        },
      );
      await shot('$look-7-saved', const Shell(tab: 1));
      await shot('$look-8-bodies', const Shell(tab: 2));
      await shot('$look-9-more', const Shell(tab: 3));
      await shot('$look-10-savedform', const SavedScreen('f1'));
      await shot('$look-14-font', const FontScreen());
      await shot('$look-15-trash', const TrashScreen());
      await shot('$look-16-body', const BodyEdit(kind: BodyKind.innerCommittee));
      await shot(
        '$look-17-confirm',
        const Shell(tab: 1),
        act: () async {
          await t.tap(find.byTooltip('حذف النموذج').first);
          await t.pump();
        },
      );
      await shot(
        '$look-18-saved-toast',
        const Shell(tab: 1),
        act: () async {
          toast(t.element(find.byType(SavedTab)), 'تم الحفظ على جهازك');
          await t.pump();
        },
      );
      await shot(
        '$look-19-date',
        FillScreen(def: item.def!, edit: f),
        act: () async {
          unawaited(showDatePicker(context: t.element(find.byType(FillScreen)), initialDate: d, firstDate: DateTime(2020), lastDate: DateTime(2030)));
          await t.pump();
        },
      );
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
      // التعريف: صفحة صفحة
      for (var i = 0; i < 5; i++) {
        await shot(
          '$look-20-intro${i + 1}',
          IntroScreen(onDone: () {}),
          act: () async {
            for (var j = 0; j < i; j++) {
              await t.tap(find.text('التالي'));
              await t.pump();
              await t.pump(const Duration(milliseconds: 400));
            }
          },
        );
      }
      await shot('$look-21-whatsnew', WhatsNewScreen(onDone: () {}));
      await shot(
        '$look-22-guide',
        const GuideScreen(),
        act: () async {
          await t.tap(find.text('ملء نموذج'));
          await t.pump();
        },
      );
      await shot('$look-23-updates', const UpdatesScreen());
      await shot('$look-24-releases', const ReleasesScreen());
      await shot('$look-25-font', const FontScreen());
      await shot('$look-26-backup', const BackupScreen());
      await t.runAsync(() async {
        await store.saveForm(SavedForm(id: 'del', formId: formAppealSession.id, title: formAppealSession.title, values: v, createdAt: d, updatedAt: d));
        await store.deleteForm('del');
      });
      await shot('$look-27-trash', const TrashScreen());
      await t.runAsync(store.purgeTrash);
      await shot(
        '$look-28-more-end',
        const Shell(tab: 3),
        act: () async {
          await t.drag(find.byType(ListView).last, const Offset(0, -1500));
          await t.pump();
        },
      );
      // التحديث: الحالات بلا شبكة
      final info = UpdateInfo(version: '1.2', build: 99, url: '', notes: const ['تسعة نماذج فحص جديدة', 'تحسينات في المعاينة']);
      final c = UpdateController.I;
      for (final (n, st) in [('new', UpdStage.idle), ('down', UpdStage.downloading), ('ready', UpdStage.ready), ('failed', UpdStage.failed)]) {
        await shot(
          '$look-29-update-$n',
          const Shell(),
          act: () async {
            c
              ..err = 'توقف التنزيل عند 42%. تأكد من الإنترنت ثم اضغط «استكمال التحديث»، وسيكمل من حيث توقف.'
              ..debugSet(st, i: info, g: 13000000, t: 31000000);
            unawaited(showUpdateSheet(t.element(find.byType(HomeTab)), info));
            await t.pump();
            await t.pump(const Duration(milliseconds: 400));
          },
        );
      }
      c.debugSet(UpdStage.downloading, i: info, g: 13000000, t: 31000000);
      c.setSheetOpen(false);
      await shot('$look-30-strip', const Shell());
      c.debugSet(UpdStage.idle);
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 7));
    dir.deleteSync(recursive: true);
    debugDisableShadows = true;
  }, timeout: const Timeout(Duration(minutes: 5)));
}
