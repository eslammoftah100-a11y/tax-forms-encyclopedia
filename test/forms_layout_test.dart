import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:tax_forms_encyclopedia/forms/eta/audit_notices.dart';
import 'package:tax_forms_encyclopedia/forms/forms.dart';
import 'package:tax_forms_encyclopedia/forms/form_paint.dart' show FMap, formTextWidth, formFieldSpan, formValueStyle, formFitLine;
import 'package:tax_forms_encyclopedia/forms/form_demo.dart' show longestAmount;

import 'helper.dart';

/// النماذج الـ24 المضافة بعد الإصدار الأول.
final newForms = [...auditNotices];

/// نص أو خانة على الصفحة: (وصف، يسار، يمين، مركز السطر، حجم الخط) ببكسل الأصل.
typedef _Box = (String, double, double, double, double);

List<_Box> _boxes(FormDef d, int pi) {
  final m = FMap(d, pi), els = d.pages[pi], out = <_Box>[];
  double w(String t, double s, bool b) => formTextWidth(t, m.d(s), bold: b) / m.s;
  for (final e in els) {
    switch (e) {
      case FText() when e.w == null && e.showIf.isEmpty:
        final tw = w(e.text, e.size, e.bold);
        final r = switch (e.align) { FAlign.right => e.x, FAlign.center => e.x + tw / 2, FAlign.left => e.x + tw };
        out.add((e.text, r - tw, r, e.y + e.size * .675, e.size));
      case FLabeled():
        final lw = w(e.label, e.size, e.bold);
        out.add((e.label, math.min(e.xEnd, e.x - lw), e.x, e.y + e.size * .675, e.size));
      case FField() when e.lines == 1:
        final (xr, xl) = formFieldSpan(d, pi, e, els);
        final r = m.crop[0] + xr / m.s, l = m.crop[0] + xl / m.s;
        final ew = e.empty.isEmpty ? 0.0 : w(e.empty, e.emptySize ?? e.size, false);
        out.add(('{${e.key}}', math.min(l, r - ew), r, e.y + e.size * .675, e.size));
      case FDots():
        // النقط على خط الأساس: مركز سطرها فوقها بنحو 0.3 من حجم الخط
        out.add(('نقط', math.min(e.x1, e.x2), math.max(e.x1, e.x2), e.y - 4, 0));
      default:
        break;
    }
  }
  return out;
}

void main() {
  setUpAll(loadStyle);

  test('لا تراكب بين عناصر السطر الواحد، ولا نص خارج الصفحة', () {
    final bad = <String>[];
    for (final d in newForms) {
      for (var pi = 0; pi < d.pages.length; pi++) {
        final c = d.cropOf(pi), b = _boxes(d, pi);
        for (final (i, x) in b.indexed) {
          if (x.$2 < c[0] + 12 || x.$3 > c[2] - 12) bad.add('${d.id} ص${pi + 1}: خارج الصفحة ${x.$1} (${x.$2.round()}..${x.$3.round()})');
          for (final y in b.skip(i + 1)) {
            if ((x.$1 == 'نقط' || y.$1 == 'نقط') && ('${x.$1}${y.$1}'.contains('{') || x.$1 == y.$1)) continue; // الخانة فوق نقطها
            if ((x.$4 - y.$4).abs() > math.max(x.$5, y.$5) * .5) continue;
            final ov = math.min(x.$3, y.$3) - math.max(x.$2, y.$2);
            if (ov > 1.5) bad.add('${d.id} ص${pi + 1}: «${x.$1}» × «${y.$1}» بمقدار ${ov.toStringAsFixed(1)} عند ${x.$4.round()}');
          }
        }
      }
    }
    if (Platform.environment['LIST'] != null) bad.forEach(print);
    expect(bad, isEmpty, reason: bad.join('\n'));
  });

  test('كل خانة لها حد للحروف، والمبلغ بالحروف محسوب من رقمه', () {
    for (final d in newForms) {
      final lim = formInputLimits(d);
      for (final i in d.inputs) {
        if (const {FKind.date, FKind.choice, FKind.multi, FKind.dayMonth}.contains(i.kind)) continue;
        expect(lim[i.key], isNotNull, reason: '${d.id} ${i.key}');
      }
      for (final w in d.amountWords) {
        expect(d.inputs.map((i) => i.key), contains(w.amountKey), reason: d.id);
        expect(d.inputs.map((i) => i.key), isNot(contains(w.key)), reason: d.id);
        expect(fv(formPrepared(d, {w.amountKey: '1200.50'}), w.key), 'ألف ومائتا جنيه وخمسون قرشاً');
        expect(fv(formPrepared(d, const {}), w.key), '');
      }
    }
  });

  test('المبلغ بالحروف سطر واحد في مكانه بأطول مبلغ تقبله الخانة', () {
    for (final d in newForms) {
      final lim = formInputLimits(d);
      for (final w in d.amountWords) {
        final text = fv(formPrepared(d, {w.amountKey: longestAmount(math.min(lim[w.amountKey]!, 15))}), w.key);
        for (final (pi, els) in d.pages.indexed) {
          for (final e in els.whereType<FField>().where((e) => e.key == w.key)) {
            final (xr, xl) = formFieldSpan(d, pi, e, els);
            final (vs, vb) = formValueStyle(d, pi, e, els);
            final f = formFitLine(text, vs, xr - xl, bold: vb);
            final why = '${d.id} ${w.key} حجم ${f.size.toStringAsFixed(1)} من ${vs.toStringAsFixed(1)} نقطة «$text»';
            if (Platform.environment['LIST'] != null) print(why);
            expect(f.lines, hasLength(1), reason: why);
            expect(formTextWidth(text, f.size, bold: vb), lessThanOrEqualTo(xr - xl), reason: why);
          }
        }
      }
    }
  });
}
