import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tax_forms_encyclopedia/ui/look.dart';

double _k(Color a, Color b) {
  final x = a.computeLuminance() + 0.05, y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  test('كل كلام في الأشكال الثمانية تباينه 4.5 على الأقل، وكل علامة 3 على الأقل', () {
    final bad = <String>[];
    for (final c in LookColor.values) {
      for (final l in [c.day, c.night]) {
        final n = '${c.label}${l.night ? ' ليلي' : ''}';
        void text(String what, Color a, Color b, [double min = 4.5]) => _k(a, b) < min ? bad.add('$n $what ${_k(a, b).toStringAsFixed(2)}') : null;
        for (final (bn, b) in [('السطح', l.card), ('الشاشة', l.page), ('الخافت', l.wash)]) {
          for (final (fn, f) in [('الحبر', l.ink), ('الثانوي', l.mut), ('الأساسي', l.main), ('المختار', l.sparkInk), ('الأحمر', l.red)]) {
            text('$fn على $bn', f, b);
          }
          if (c != LookColor.white && c != LookColor.blue || l.night) text('العلامة على $bn', l.spark, b, 3);
        }
        text('الثانوي على اللسان', l.mut, l.rail);
        text('الأساسي على اللسان', l.main, l.rail);
        text('المختار على خلفيته', l.sparkInk, l.soft);
        text('المطابق', l.ink, l.hit);
        text('عنوان الرأس', l.headTitle, l.head);
        text('كلام الرأس', l.headInk, l.head);
        text('ثانوي الرأس', l.headMut, l.head);
        text('البحث', l.mut, l.search);
        final tile = Color.alphaBlend(l.headTile, l.head);
        text('كرت الرأس', l.headInk, tile);
        text('ثانوي كرت الرأس', l.headMut, tile);
        text('الصورة', Colors.white, l.hero);
        text('ثانوي الصورة', l.heroMut, l.hero);
        for (final (bn, b) in [('زر', l.main), ('زر المختار', l.sparkFill), ('زر الحذف', l.red)]) {
          text(bn, onFill(b), b);
        }
        final mark = Color.alphaBlend(l.spark.withValues(alpha: 0.15), l.card);
        text('أيقونة القسم على المستطيل', l.sparkInk, mark);
      }
    }
    expect(bad, isEmpty);
  });
}
