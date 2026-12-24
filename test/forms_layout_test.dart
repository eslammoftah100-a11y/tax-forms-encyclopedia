import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:tax_forms_encyclopedia/forms/eta/advance_payments.dart';
import 'package:tax_forms_encyclopedia/forms/eta/appeal.dart';
import 'package:tax_forms_encyclopedia/forms/eta/assessment_notices.dart';
import 'package:tax_forms_encyclopedia/forms/eta/audit_decisions.dart';
import 'package:tax_forms_encyclopedia/forms/eta/audit_notices.dart';
import 'package:tax_forms_encyclopedia/forms/eta/audit_reports.dart';
import 'package:tax_forms_encyclopedia/forms/eta/collection_notices.dart';
import 'package:tax_forms_encyclopedia/forms/eta/exemptions.dart';
import 'package:tax_forms_encyclopedia/forms/eta/installments.dart';
import 'package:tax_forms_encyclopedia/forms/eta/stamp_tax.dart';
import 'package:tax_forms_encyclopedia/forms/eta/registration_notices.dart';
import 'package:tax_forms_encyclopedia/forms/eta/withholding.dart';
import 'package:tax_forms_encyclopedia/forms/eta/writeoff.dart';
import 'package:tax_forms_encyclopedia/forms/forms.dart';
import 'package:tax_forms_encyclopedia/forms/form_paint.dart' show FMap, formTextWidth, formFieldSpan, formValueStyle, formWordFit, wordsWarp;

import 'helper.dart';

/// النماذج المضافة بعد الإصدار الأول.
final newForms = [...auditNotices, ...registrationNotices, ...collectionNotices, ...accountsNotices, ...assessmentNotices, ...advancePayments, ...installmentForms, ...withholdingForms, ...withholdingFronts, ...exemptionForms, ...writeOffForms, ...auditDecisions, ...auditReports, formAppeal, for (final (_, d) in stampForms) d];

/// نص أو خانة على الصفحة: (وصف، يسار، يمين، مركز السطر، حجم الخط) ببكسل الأصل.
typedef _Box = (String, double, double, double, double);

List<_Box> _boxes(FormDef d, int pi, [FValues v = const {}]) {
  final m = FMap(d, pi), els = fshown(d.pages[pi], formPrepared(d, v)), out = <_Box>[];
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
      for (var pi = 0; pi < d.pages.length; pi++) for (final v in <FValues>[const {}, if (d.id == 'eta-1-appeal-petition') ...const [{'formType': '15 قيمة مضافة'}, {'formType': 'نموذج أضافه المستخدم باسم طويل'}]]) {
        final c = d.cropOf(pi), b = _boxes(d, pi, v);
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
        expect(fv(formPrepared(d, {w.amountKey: '1200.50'}), w.key), w.bare ? 'ألف ومائتان و50/100' : 'ألف ومائتا جنيه وخمسون قرشاً');
        expect(fv(formPrepared(d, const {}), w.key), '');
      }
    }
  });

  test('المبلغ بالحروف: مساحة ثابتة لسطرين صغيرين بلا تراكب ولا خروج من الصفحة', () {
    for (final d in newForms.where((d) => d.amountWords.isNotEmpty)) {
      final lim = formInputLimits(d);
      for (final (pi, els) in d.pages.indexed) {
        final m = FMap(d, pi), warp = wordsWarp(d, pi);
        double at(double y) => warp == null ? y : warp(y);
        final ys = [for (final e in els) if (_top(e) case final y?) y]..sort();
        for (var i = 1; i < ys.length; i++) {
          expect(at(ys[i]), greaterThanOrEqualTo(at(ys[i - 1]) - .01), reason: '${d.id} ترتيب $i');
        }
        expect(at(ys.last), lessThanOrEqualTo(m.crop[3] - 14), reason: d.id);
        for (final e in els.whereType<FField>().where((e) => d.amountWords.any((w) => w.key == e.key))) {
          final (xr, xl) = formFieldSpan(d, pi, e, els);
          final (vs, vb) = formValueStyle(d, pi, e, els);
          var add = 0.0;
          for (final a in ['4500', '1250000', '8888888', '100000000', '555555555', '888888888.88', '999999999.99']) {
            expect(a.length, lessThanOrEqualTo(lim[d.amountWords.firstWhere((w) => w.key == e.key).amountKey]!), reason: d.id);
            final f = formWordFit(d, pi, e, els, formPrepared(d, {for (final w in d.amountWords) w.amountKey: a}));
            if (Platform.environment['LIST'] != null) print('eta حجم ${d.id} ${e.key} $a: ${f.size.toStringAsFixed(1)} من ${vs.toStringAsFixed(1)}، سطور ${f.lines.length}');
            for (final l in f.lines) {
              expect(formTextWidth(l, f.size, bold: vb), lessThanOrEqualTo(xr - xl + .01), reason: '${d.id} $a');
            }
            expect(f.lines.length, lessThanOrEqualTo(2), reason: '${d.id} $a');
            final bottom = at(e.y) + e.size * .976 + f.pitch / m.s + f.size / m.s * .3;
            for (final y in ys.where((y) => y > e.y + e.size * 1.2)) {
              expect(at(y) + 2.5, greaterThan(bottom), reason: '${d.id} $a ${e.key} عند $y');
              add = math.max(add, at(y) - y);
            }
          }
          if (Platform.environment['LIST'] != null) print('eta حجم ${d.id} ${e.key} أكبر نزول تحته ${add.toStringAsFixed(1)} بكسل');
        }
      }
    }
  });
}

double? _top(FE e) => switch (e) {
  FText() => e.y,
  FLabeled() => e.y,
  FField() => e.y,
  FDots() => e.y,
  FLineE() when (e.y1 - e.y2).abs() < 1 => e.y1,
  FMark() => e.y,
  FSlots() => e.y,
  _ => null,
};
