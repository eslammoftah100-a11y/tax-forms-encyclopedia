import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tax_forms_encyclopedia/catalog.dart';
import 'package:tax_forms_encyclopedia/forms/forms.dart';

Future<FormStyle> loadStyle() async {
  final l = FontLoader('IBMPlexSansArabic');
  for (final f in ['Regular', 'Bold']) {
    l.addFont(Future.value(ByteData.sublistView(File('assets/fonts/IBMPlexSansArabic-$f.ttf').readAsBytesSync())));
  }
  await l.load();
  final codec = await ui.instantiateImageCodec(File('assets/images/eta_emblem.png').readAsBytesSync());
  return FormStyle(emblem: (await codec.getNextFrame()).image);
}

/// يُخرج كل نموذج (فارغاً ومملوءاً) صوراً وPDF وWord في build/forms للمراجعة.
/// ONLY=94,95 يقصرها على نماذج بعينها.
void main() {
  test('إخراج كل النماذج للمراجعة', () async {
    final style = await loadStyle();
    final dir = Directory('build/forms')..createSync(recursive: true);
    final only = Platform.environment['ONLY']?.split(',');
    final emblem = File('assets/images/eta_emblem.png').readAsBytesSync();
    final fr = File('assets/fonts/IBMPlexSansArabic-Regular.ttf').readAsBytesSync();
    final fb = File('assets/fonts/IBMPlexSansArabic-Bold.ttf').readAsBytesSync();
    for (final d in availableForms) {
      if (only != null && !only.any((o) => d.sources.contains(o) || d.id == o)) continue;
      final limits = formInputLimits(d);
      const base = {'office': 'كبار ومتوسطي الممولين وجه بحري', 'taxpayer': 'شركة النموذج التوضيحي للتجارة', 'regNo': '123456789'};
      for (final (tag, vals) in [
        ('blank', <String, dynamic>{}),
        ('demo', demoValues(d, limits, base, 0)),
      ]) {
        final imgs = await renderForm(d, vals, style, k: 2.5);
        for (final (i, im) in imgs.indexed) {
          File('${dir.path}/${d.id}-$tag-p${i + 1}.png').writeAsBytesSync(await pngOf(im));
        }
        File('${dir.path}/${d.id}-$tag.docx').writeAsBytesSync(formDocx(d, vals, emblem, fontRegular: fr, fontBold: fb));
        File('${dir.path}/${d.id}-$tag.pdf').writeAsBytesSync(await formPdf(d, vals, style));
      }
    }
  }, timeout: const Timeout(Duration(minutes: 5)));
}
