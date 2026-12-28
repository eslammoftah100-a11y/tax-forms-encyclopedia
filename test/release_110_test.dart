import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tax_forms_encyclopedia/catalog.dart';
import 'package:tax_forms_encyclopedia/data/store.dart';
import 'package:tax_forms_encyclopedia/forms/eta/refund.dart';
import 'package:tax_forms_encyclopedia/forms/forms.dart';
import 'package:tax_forms_encyclopedia/logic/my_parts.dart';

String _sheet(List<int> b) => String.fromCharCodes(ZipDecoder().decodeBytes(b).findFile('xl/worksheets/sheet1.xml')!.content as List<int>);

void main() {
  test('Excel لنماذج البيان وحدها، وبلا حماية ولا شعار', () {
    final sheets = [for (final c in catalog) if (c.def?.sheet != null) c.def!.id];
    expect(sheets, [kRefundPurchasesId, kRefundCustomsId, kRefundIncomeId]);
    for (final def in [formRefundPurchases, formRefundCustoms, formRefundIncome]) {
      final x = _sheet(formXlsx(def, const {}));
      expect(x, contains('rightToLeft="1"'));
      expect(x, contains('orientation="${def.landscape ? 'landscape' : 'portrait'}"'));
      expect(x, isNot(contains('sheetProtection')));
      expect(x, isNot(contains('<drawing')));
    }
  });

  test('عينات Excel مملوءة', () {
    final out = Directory('build/xlsx')..createSync(recursive: true);
    Map<String, dynamic> fill(String p, int rows, Map<String, String Function(int)> cols) => {
      'periodFrom': '1/1/2026',
      'periodTo': '31/3/2026',
      'taxpayer': 'شركة النموذج التوضيحي',
      for (var r = 1; r <= rows; r++)
        for (final MapEntry(key: k, value: f) in cols.entries) '$p${r}_$k': f(r),
    };
    final files = {
      'purchases': (formRefundPurchases, fill('p', 12, {'no': (r) => '00${1200 + r}', 'date': (r) => '$r/2/2026', 'supplier': (r) => 'مورد توضيحي $r', 'reg': (r) => '${100200300 + r}', 'value': (r) => '${10000 * r}', 'vat': (r) => '${1400 * r}', 'table': (r) => '${50 * r}.50'})),
      'customs': (formRefundCustoms, fill('c', 6, {'date': (r) => '$r/3/2026', 'no': (r) => '${4500 + r}', 'port': (r) => 'الإسكندرية', 'system': (r) => 'وارد نهائي', 'receipt': (r) => '00${7700 + r}', 'paid': (r) => '${r + 1}/3/2026', 'vat': (r) => '${2000 * r}', 'table': (r) => '${300 * r}', 'kind': (r) => r.isEven ? 'قطعي' : 'أمانة'})),
      'income': (formRefundIncome, fill('i', 8, {'year': (r) => '2025', 'reg': (r) => '${200300400 + r}', 'name': (r) => 'جهة توضيحية $r', 'doc': (r) => '${800 + r}', 'type': (r) => 'إيصال', 'total': (r) => '${5000 * r}', 'date': (r) => '$r/4/2026', 'collected': (r) => '${150 * r}'})),
    };
    for (final MapEntry(key: k, value: (def, v)) in files.entries) {
      File('${out.path}/$k.xlsx').writeAsBytesSync(formXlsx(def, v));
    }
    expect(_sheet(formXlsx(files['purchases']!.$1, files['purchases']!.$2)), contains('<v>780000.0</v>'));
  });

  test('أقسامي: الموضوع والمجموعة، ومفضلتي، والنسخة الاحتياطية', () async {
    const g = FormGroup.collection;
    final topics = topicsOf(g);
    expect(normalizeParts({for (final t in topics) topicKey(g, t)}), {g.name});
    final one = {topicKey(g, 'الحجز الإداري')};
    expect([for (final c in catalog) if (inMyParts(c, one)) c.topic].toSet(), {'الحجز الإداري'});

    final a = AppStore(Directory.systemTemp.createTempSync('a'));
    await a.load();
    await a.setMyParts(one);
    await a.toggleFav(kRefundPurchasesId);
    final b = AppStore(Directory.systemTemp.createTempSync('b'));
    await b.load();
    await b.toggleFav(kRefundIncomeId);
    await b.restoreBackup(AppStore.readBackup(a.backupText(DateTime(2026, 12, 28)))!);
    expect(b.myParts, one);
    expect(b.favs, {kRefundIncomeId, kRefundPurchasesId});
    await b.toggleFav(kRefundIncomeId);
    expect(b.favs, {kRefundPurchasesId});
  });
}
