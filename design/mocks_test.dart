import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'direction_a.dart' as a;
import 'direction_b.dart' as b;

Future<void> loadFonts() async {
  Future<void> f(String fam, List<String> files) async {
    final l = FontLoader(fam);
    for (final x in files) {
      l.addFont(Future.value(ByteData.sublistView(File(x).readAsBytesSync())));
    }
    await l.load();
  }

  await f('Alexandria', ['design/fonts/Alexandria.ttf']);
  await f('Almarai', ['design/fonts/Almarai-Regular.ttf', 'design/fonts/Almarai-Bold.ttf', 'design/fonts/Almarai-ExtraBold.ttf']);
  await f('MaterialIcons', ['/root/work/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
}

void main() {
  testWidgets('mocks', (t) async {
    await t.runAsync(loadFonts);
    t.view.devicePixelRatio = 1;
    Future<void> shot(String name, Widget w, Size size) async {
      t.view.physicalSize = size;
      final key = GlobalKey();
      await t.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Directionality(textDirection: TextDirection.rtl, child: w),
          ),
        ),
      );
      await t.runAsync(() async {
        for (final e in find.byType(Image).evaluate()) {
          await precacheImage((e.widget as Image).image, e);
        }
      });
      await t.pump();
      await t.runAsync(() async {
        final im = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 3);
        final d = await im.toByteData(format: ui.ImageByteFormat.png);
        Directory('build/mocks').createSync(recursive: true);
        File('build/mocks/$name.png').writeAsBytesSync(d!.buffer.asUint8List());
      });
    }

    const ph = Size(390, 844);
    for (final (n, w) in a.screens) {
      await shot('a-$n', w, n == 'icon' ? const Size(320, 320) : ph);
    }
    for (final (n, w) in b.screens) {
      await shot('b-$n', w, n == 'icon' ? const Size(320, 320) : ph);
    }
  });
}
