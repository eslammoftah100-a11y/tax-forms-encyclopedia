import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tax_forms_encyclopedia/catalog.dart';
import 'package:tax_forms_encyclopedia/forms/form_paint.dart';
import 'package:tax_forms_encyclopedia/forms/forms.dart';

import 'helper.dart';

/// قراره 2026-12-24 19:40: كل نموذج أبيض وكلامه أسود، والشعار وحده ملون ولا يلمسه كلام ولا خط.
void main() {
  test('النماذج بيضاء بلا ألوان ولا تظليل، والشعار لا يلمس شيئاً', () async {
    await loadStyle();
    final emblem = File('assets/images/eta_emblem_docx.png').readAsBytesSync();
    const k = 2.0;
    final bad = <String>[];
    for (final d in availableForms) {
      final imgs = await renderForm(d, const {}, const FormStyle(), k: k); // بلا شعار: كل ما يبقى يجب أن يكون أسود على أبيض
      for (final (pi, im) in imgs.indexed) {
        final px = (await im.toByteData())!.buffer.asUint8List(), w = im.width, h = im.height;
        int g(int x, int y) => px[(y * w + x) * 4];
        var colored = 0, flat = 0;
        for (var i = 0; i < w * h; i++) {
          final r = px[i * 4];
          if (r != px[i * 4 + 1] || r != px[i * 4 + 2]) colored++;
        }
        for (var y = 3; y < h - 3; y += 2) {
          for (var x = 3; x < w - 3; x += 2) {
            final v = g(x, y);
            if (v > 20 && v < 253 && v == g(x - 3, y - 3) && v == g(x + 3, y - 3) && v == g(x - 3, y + 3) && v == g(x + 3, y + 3) && v == g(x + 3, y) && v == g(x, y + 3)) flat++;
          }
        }
        if (colored > 0 || flat > 0) bad.add('${d.id} ص${pi + 1}: ملون $colored، رمادي $flat');
        final m = FMap(d, pi)..warp = wordsWarp(d, pi);
        for (final e in d.pages[pi].whereType<FEmblem>()) {
          final l = m.x(e.x), t = m.y(e.y), s = m.d(e.d);
          if (l < 10 || t < 6.5) bad.add('${d.id}: الشعار قريب من حافة الورقة');
          var ink = 0;
          // دائرة الشعار نفسها ومعها نقطة فراغ (لا مربعه: أركانه بيضاء)
          final cx = l + s / 2, cy = t + s / 2, rr = s / 2 + 1;
          for (var y = math.max(0, ((cy - rr) * k).floor()); y < (cy + rr) * k; y++) {
            for (var x = math.max(0, ((cx - rr) * k).floor()); x < (cx + rr) * k; x++) {
              if (g(x, y) < 200 && math.sqrt(math.pow((x + .5) / k - cx, 2) + math.pow((y + .5) / k - cy, 2)) < rr) ink++;
            }
          }
          if (ink > 0) bad.add('${d.id}: الشعار يلمس $ink');
        }
        im.dispose();
      }
      final xml = utf8.decode(ZipDecoder().decodeBytes(formDocx(d, const {}, emblem)).findFile('word/document.xml')!.content as List<int>);
      // 000000 خلايا رفيعة هي خطوط الجدول السميكة نفسها
      final fills = {for (final x in RegExp(r'w:fill="([0-9A-Fa-f]{6})"').allMatches(xml)) x[1]!}..removeAll(const ['FFFFFF', '000000']);
      final colors = {for (final x in RegExp(r'(?:<w:color w:val|w:color)="([0-9A-Fa-f]{6})"').allMatches(xml)) x[1]!}..removeAll(const ['000000', '000001']);
      if (fills.isNotEmpty || colors.isNotEmpty) bad.add('${d.id} Word: تعبئة $fills ألوان $colors');
    }
    expect(bad, isEmpty);
  }, timeout: const Timeout(Duration(minutes: 10)));
}
