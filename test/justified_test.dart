import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tax_forms_encyclopedia/ui/look.dart';
import 'package:tax_forms_encyclopedia/ui/widgets.dart';

import 'helper.dart';

/// يقيس الحبر المرسوم نفسه: أطراف كل سطر على الصورة.
void main() {
  testWidgets('فقرة مضبوطة الطرفين: السطور على خط واحد، والكلام كما هو', (t) async {
    await t.runAsync(loadUiFonts);
    for (final text in [kDedication, kPrayer]) {
      for (final width in [232.0, 272.0, 312.0, 342.0, 364.0, 672.0]) {
        for (final scale in [1.0, 1.15, 1.3, 1.6]) {
          final key = GlobalKey();
          await t.pumpWidget(
            Directionality(
              textDirection: TextDirection.rtl,
              child: MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: RepaintBoundary(
                    key: key,
                    child: SizedBox(width: width, child: Justified(text, tx(14.2, h: 1.85, c: Colors.black))),
                  ),
                ),
              ),
            ),
          );
          final rows = t.renderObjectList<RenderParagraph>(find.byType(RichText)).map((r) => r.text.toPlainText()).toList();
          expect(rows.join(' '), text);
          final n = rows.length, at = '$width × $scale';
          late ByteData px;
          late int w, h;
          await t.runAsync(() async {
            final im = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
            (w, h) = (im.width, im.height);
            px = (await im.toByteData(format: ui.ImageByteFormat.rawRgba))!;
          });
          var loose = 0;
          for (var i = 0; i < n; i++) {
            int left = w, right = -1;
            // أول 15% من السطر قد تنزل فيها ذيول حروف السطر الذي قبله
            for (var y = (h * (i + .15)) ~/ n; y < h * (i + 1) ~/ n; y++) {
              for (var x = 0; x < w; x++) {
                if (px.getUint8((y * w + x) * 4 + 3) > 90) {
                  if (x < left) left = x;
                  if (x > right) right = x;
                }
              }
            }
            final a = left / 2, b = width - right / 2;
            if (i == n - 1 || a > 4 || b > 4) {
              expect((a - b).abs(), lessThan(5), reason: 'ليس في المنتصف: $at سطر ${i + 1} ($a، $b)');
              if (i < n - 1) loose++;
            }
          }
          if (loose > 0) debugPrint('LOOSE $at: $loose من $n');
          if (width >= 312 && scale <= 1.15) expect(loose, 0, reason: at);
        }
      }
    }
  });
}
