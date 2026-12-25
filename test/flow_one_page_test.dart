import 'package:flutter_test/flutter_test.dart';
import 'package:tax_forms_encyclopedia/catalog.dart';
import 'package:tax_forms_encyclopedia/forms/forms.dart';
import 'package:tax_forms_encyclopedia/logic/trial.dart';

import 'helper.dart';

/// صحيفة الطعن صفحة واحدة كالأصل: فارغة، وكل خاناتها مليئة بمتن متوسط؛ والبريد يقبل العنوان الطويل.
void main() {
  test('عدد صفحات كل نموذج مملوء بالحد الأقصى كالأصل', () async {
    final st = await loadStyle();
    for (final d in availableForms) {
      for (final (tag, v) in trialCases(d)) {
        final im = await renderForm(d, v, st, k: 0.5);
        if (tag == 'full') {
          expect(im.length, greaterThan(1), reason: d.id);
        } else {
          expect(im.length, (d.expand?.call(v) ?? d).pages.length, reason: '${d.id} $tag'); // نسخة لكل جهة
        }
        for (final i in im) {
          i.dispose();
        }
      }
      if (formInputLimits(d)['email'] case final n?) expect(n, greaterThanOrEqualTo(28), reason: d.id);
    }
  }, timeout: const Timeout(Duration(minutes: 2)));
}
