import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tax_forms_encyclopedia/catalog.dart';
import 'package:tax_forms_encyclopedia/forms/forms.dart';
import 'package:tax_forms_encyclopedia/logic/examples.dart';

import 'helper.dart';

String _bare(String s) => s.replaceAll(RegExp(r'[\s\u0640]'), '');

/// كل نص مطبوع وكل شعار في نماذج الدمغة موجود في ملف Word (صف متداخل كان يُسقطهما بصمت).
void main() {
  test('Word: كل نصوص نماذج الدمغة وشعاراتها موجودة', () async {
    await loadStyle();
    final em = File('assets/images/eta_emblem_docx.png').readAsBytesSync();
    final fr = File('assets/fonts/IBMPlexSansArabic-Regular.ttf').readAsBytesSync();
    final fb = File('assets/fonts/IBMPlexSansArabic-Bold.ttf').readAsBytesSync();
    final missing = <String>[];
    for (final d in availableForms.where((d) => d.id.startsWith(Platform.environment['IDS'] ?? 'eta-stamp-'))) {
      for (final v in [<String, dynamic>{}, kExamples[d.id]?.$2 ?? <String, dynamic>{}]) {
        final z = ZipDecoder().decodeBytes(formDocx(d, v, em, fontRegular: fr, fontBold: fb));
        final xml = utf8.decode(z.findFile('word/document.xml')!.content as List<int>);
        final text = _bare(RegExp(r'<w:t[ >][^<]*').allMatches(xml).map((m) => m[0]!.substring(m[0]!.indexOf('>') + 1)).join()).replaceAll('&amp;', '&').replaceAll('&lt;', '<').replaceAll('&gt;', '>').replaceAll('&quot;', '"');
        final els = [for (final p in d.pages) ...p];
        for (final e in els.whereType<FText>().where((e) => e.showIf.isEmpty)) {
          if (!text.contains(_bare(e.text))) missing.add('${d.id}: ${e.text}');
        }
        final logos = els.whereType<FEmblem>().length, found = RegExp('r:embed="rIdEmblem"').allMatches(xml).length;
        if (found < logos) missing.add('${d.id}: شعار $found/$logos');
      }
    }
    expect(missing, isEmpty);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
