import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tax_forms_encyclopedia/catalog.dart';
import 'package:tax_forms_encyclopedia/data/models.dart';
import 'package:tax_forms_encyclopedia/data/store.dart';
import 'package:tax_forms_encyclopedia/logic/saved_query.dart';
import 'package:tax_forms_encyclopedia/logic/session.dart';
import 'package:tax_forms_encyclopedia/main.dart';
import 'package:tax_forms_encyclopedia/screens/saved.dart';
import 'package:tax_forms_encyclopedia/screens/shell.dart';

import 'helper.dart';

/// صور السحب بين الأقسام وفلاتر المحفوظات بالشكلين في build/shots. W وH وSCALE وFONT كما في screens_shots_test.
void main() {
  testWidgets('صور السحب والفلاتر', (t) async {
    final env = Platform.environment;
    final w = double.parse(env['W'] ?? '390'), h = double.parse(env['H'] ?? '844');
    await t.runAsync(loadUiFonts);
    final dir = Directory.systemTemp.createTempSync('shots');
    Directory('build/shots').createSync(recursive: true);
    t.view.devicePixelRatio = 2;
    t.view.physicalSize = Size(w * 2, h * 2);
    t.view.padding = const FakeViewPadding(top: 68, bottom: 32);
    t.platformDispatcher.textScaleFactorTestValue = double.parse(env['SCALE'] ?? '1');
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    final store = AppStore(dir);
    CatalogItem item(String no) => catalog.firstWhere((c) => c.no == no);
    final names = ['شركة النموذج التوضيحي', 'مؤسسة المثال للتجارة', 'مكتب التجربة الهندسي', 'شركة العينة للتوريدات'];
    final rows = [('2 طعن', 2026, 12, 23), ('4 تسجيل', 2026, 12, 21), ('2 طعن', 2026, 12, 12), ('1/4 فحص', 2026, 12, 3), ('2 طعن', 2026, 11, 18), ('4 تسجيل', 2026, 11, 9), ('6 طعن', 2026, 10, 6)];
    await t.runAsync(() async {
      if (env['FONT'] != null) await store.setSetting('font', int.parse(env['FONT']!));
      await store.saveForms([
        for (final (i, (no, y, m, d)) in rows.indexed)
          if (item(no).def! case final f)
            SavedForm(id: '$i', formId: f.id, title: savedTitle(f, const {}), values: {'taxpayer': names[i % 4]}, createdAt: DateTime(y, m, d), updatedAt: DateTime(y, m, d)),
      ]);
    });
    for (final look in (env['LOOKS'] ?? 'white,blue').split(',')) {
      final color = look.split('-').first;
      await t.runAsync(() => store.setSettings({'look': color == 'white' ? null : color, 'mode': look.endsWith('-night') ? 'night' : null}));
      Future<void> shot(String name, {void Function(SavedFilter f)? set, double drag = 0}) async {
        final key = GlobalKey(), f = SavedFilter(clock: () => DateTime(2026, 12, 24, 10));
        await t.pumpWidget(
          RepaintBoundary(
            key: key,
            child: EncyclopediaApp(
              key: UniqueKey(),
              store: store,
              home: Shell(tab: drag == 0 ? 1 : 0, filter: f),
            ),
          ),
        );
        await t.runAsync(() async {
          for (final e in find.byType(Image).evaluate()) {
            await precacheImage((e.widget as Image).image, e);
          }
        });
        await t.pump(const Duration(milliseconds: 600));
        set?.call(f);
        TestGesture? g;
        if (drag > 0) {
          g = await t.startGesture(Offset(60, h * 0.6));
          for (var i = 0; i < 10; i++) {
            await g.moveBy(Offset(drag / 10, 0));
            await t.pump(const Duration(milliseconds: 16));
          }
        }
        for (var i = 0; i < 3; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
          await t.pump(const Duration(milliseconds: 200));
        }
        expect(t.takeException(), isNull, reason: name);
        await t.runAsync(() async {
          final im = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
          File('build/shots/$look-$name.png').writeAsBytesSync((await im.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
        });
        await g?.up();
        await t.pump(const Duration(seconds: 1));
      }

      await shot('40-swipe', drag: w * 0.5);
      await shot('41-all');
      await shot('42-kinds', set: (f) => f.toggle(FilterList.kind));
      await shot('43-period', set: (f) => f.toggle(FilterList.period));
      await shot('44-sort', set: (f) => f.toggle(FilterList.sort));
      await shot(
        '45-chosen',
        set: (f) => f.set(() {
          f.kind = item('4 تسجيل');
          f.period = const SavedPeriod.month(2026, 11);
          f.sort = SavedSort.oldest;
        }),
      );
      await shot('46-none', set: (f) => f.set(() => f.kind = item('5 تسجيل')));
    }
    dir.deleteSync(recursive: true);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
