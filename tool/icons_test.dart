// flutter test tool/icons_test.dart : يولّد أيقونات أندرويد من لوجو الموسوعة نفسه.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tax_forms_encyclopedia/ui/logo.dart';
import 'package:tax_forms_encyclopedia/ui/look.dart';

Future<void> _png(String path, int size, void Function(ui.Canvas c, double s) draw) async {
  final r = ui.PictureRecorder();
  draw(ui.Canvas(r), size.toDouble());
  final im = await r.endRecording().toImage(size, size);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync((await im.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
}

void _logo(ui.Canvas c, double s, double part, VolumeLogo l) {
  final d = s * part;
  c
    ..save()
    ..translate((s - d) / 2, (s - d) / 2);
  l.paint(c, Size(d, d));
  c.restore();
}

void main() {
  test('أيقونات أندرويد', () async {
    const res = 'android/app/src/main/res';
    const mono = VolumeLogo(page: Color(0xFFFFFFFF), ink: Color(0xFF000000), tab: Color(0xFF999999), tabs: Color(0xFFFFFFFF));
    for (final (d, k) in [('mdpi', 1.0), ('hdpi', 1.5), ('xhdpi', 2.0), ('xxhdpi', 3.0), ('xxxhdpi', 4.0)]) {
      await _png('$res/mipmap-$d/ic_launcher.png', (48 * k).round(), (c, s) {
        c.clipRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, s, s), Radius.circular(s * 0.23)));
        c.drawColor(kBlue, BlendMode.src);
        _logo(c, s, 0.86, const VolumeLogo());
      });
      // مساحة الأيقونة المتكيفة 108، والآمن منها دائرة قطرها 66
      await _png('$res/mipmap-$d/ic_launcher_foreground.png', (108 * k).round(), (c, s) => _logo(c, s, 0.6, const VolumeLogo()));
      await _png('$res/mipmap-$d/ic_launcher_monochrome.png', (108 * k).round(), (c, s) {
        // الأبيض يبقى، والسطور السوداء تصير شفافة
        c.saveLayer(null, Paint()..colorFilter = const ColorFilter.matrix([0, 0, 0, 0, 255, 0, 0, 0, 0, 255, 0, 0, 0, 0, 255, 1, 0, 0, 0, 0]));
        _logo(c, s, 0.6, mono);
        c.restore();
      });
    }
    await _png('build/icon-1024.png', 1024, (c, s) {
      c.drawColor(kBlue, BlendMode.src);
      _logo(c, s, 0.86, const VolumeLogo());
    });
  });
}
