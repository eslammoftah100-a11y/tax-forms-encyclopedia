/// أمثلة نماذج الخصم والتحصيل (42 و44 و48)، وأمثلة وجوه 43 و45 و46 و47 لحين اكتمالها.
/// كل البيانات مخترعة: الرقم القومي بشهر ويوم 00 فلا يطابق أحداً.
library;

import '../forms/form_dsl.dart';

final _b3 = DateTime(2026, 12, 24, 21);

const _body = {
  'docNo': '15',
  'bodyNo': '000123456',
  'bodyName': 'شركة المثال للتجارة',
  'bodyAddress': '10 شارع المثال',
  'bodyCode': 'خاص',
  'body_phone': '0200000000',
};

String _two(int i) => '$i'.padLeft(2, '0');

/// [n] صفاً: البيانات المشتركة وما يخص النموذج من [more].
FValues _table(int n, Map<String, String> Function(int i) more, {bool person = true, bool coding = true}) => {
  for (var i = 1; i <= n; i++)
    for (final e in {
      'regNo': '0001234${_two(i)}',
      'fileNo': '5/123/${_two(i)}',
      'name': 'ممول المثال رقم $i',
      'nid': '299000000000${_two(i)}',
      if (person) ...{'address': '$i شارع النموذج، مدينة المثال', 'office': 'النموذج أول', 'officeCode': '123'},
      if (coding) 'coding': '7000${_two(i)}',
      ...more(i),
    }.entries)
      'r${i}_${e.key}': e.value,
};

int _v(int i) => 10000 + (i % 5) * 2000;
int _sum(int n) => [for (var i = 1; i <= n; i++) _v(i) ~/ 10].reduce((a, b) => a + b);

FValues _cheque(int n) => {
  'chequeNo': '00012345',
  'total': '${_sum(n)}',
  'chequeDate': '10/1/2027',
  'bank': 'المثال',
  'branch': 'النموذج',
  'attached': '1',
  'period': 'الربع الأخير',
  'year': '2026',
};

FValues _taxed(int n) => {
  ..._body,
  ..._cheque(n),
  ..._table(n, (i) => {'date': '${1 + i % 28}/12/2026', 'value': '${_v(i)}', 'rate': '10%', 'tax': '${_v(i) ~/ 10}'}),
};

final withholdingExamples = <String, (DateTime, FValues)>{
  'eta-42-dividends': (_b3, _taxed(31)),
  'eta-44-dividends': (_b3, _taxed(34)),
  'eta-48-settlement': (
    _b3,
    {
      ..._body,
      'period': 'الربع الأخير',
      'year': '2026',
      ..._table(14, (i) => {'date': '${1 + i}/12/2026', 'due': '${_v(i) ~/ 10}', 'paid': '${_v(i) ~/ 10 + 500}', 'refund': '500'}),
    },
  ),
};

/// ليست في «المحفوظات»: نماذجها ناقصة الظهر وليست في الفهرس بعد.
final withholdingFrontExamples = <String, (DateTime, FValues)>{
  'eta-43-capital-gains': (
    _b3,
    {
      ..._body,
      'attached': '1',
      'period': 'ديسمبر',
      'year': '2026',
      ..._table(14, (i) => {'date': '${1 + i}/12/2026', 'value': '${_v(i)}'}),
    },
  ),
  'eta-45-capital-gains': (_b3, _taxed(14)),
  'eta-46-dealings': (
    _b3,
    {
      ..._body,
      'quarter': 'الرابعة',
      'year': '2026',
      ..._table(13, (i) => {'activity': 'تجارة أدوات مكتبية', 'date': '${1 + i}/12/2026', 'kind': 'توريدات', 'value': '${_v(i)}'}, person: false, coding: false),
    },
  ),
  'eta-47-dealings': (
    _b3,
    {
      ..._body,
      'attached': '1',
      'quarter': 'الرابعة',
      'year': '2026',
      ..._table(17, (i) => {'kind': 'بيع سلع', 'kindCode': '1', 'date': '${1 + i}/12/2026', 'value': '${_v(i)}'}, coding: false),
    },
  ),
};
