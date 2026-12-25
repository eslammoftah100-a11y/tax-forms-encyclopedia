/// أمثلة نماذج رد الضريبة والإيصال الإلكتروني (الإصدار 1.9) ومعها «طلب إنهاء المنازعة»، وكل بياناتها مخترعة.
library;

import '../forms/eta/dispute.dart';

const _co = {'taxpayer': 'شركة المثال للتجارة والتوزيع', 'regNo': '000123456'};
const _refund = {..._co, 'amount': '48250', 'periodFrom': '1/1/2026', 'periodTo': '30/6/2026'};
const _accountant = {'accountant': 'محاسب المثال', 'accountantNo': '12345', 'accountantRegNo': '000654321'};
const _period = {'periodFrom': '1/1/2026', 'periodTo': '30/6/2026'};

/// ثلاثة سطور لجدول ببادئة [p].
Map<String, String> _rows(String p, List<Map<String, String>> rows) => {
  for (final (i, r) in rows.indexed)
    for (final MapEntry(:key, :value) in r.entries) '$p${i + 1}_$key': value,
};

final refundExamples = <String, Map<String, dynamic>>{
  'eta-refund-1-declaration': {..._refund, 'signerName': 'ممثل شركة المثال', 'signerRole': 'الممثل القانوني'},
  'eta-refund-2-accountant': {..._refund, ..._accountant, 'taxKind': 'القيمة المضافة'},
  'eta-refund-3-purchases': {
    ..._period,
    ..._rows('p', [
      for (final (i, (name, v, vat)) in const [('شركة النموذج للتوريدات', '100000', '14000'), ('مؤسسة المثال الصناعية', '75500', '10570'), ('شركة المثال للتعبئة', '32000', '4480')].indexed)
        {'no': '${1001 + i}', 'date': '${10 + i}/2/2026', 'supplier': name, 'reg': '00011122${i + 1}', 'value': v, 'vat': vat, 'table': '0'},
    ]),
  },
  'eta-refund-4-customs': {
    ..._period,
    ..._rows('c', [
      for (final (i, (port, vat)) in const [('الإسكندرية', '14000'), ('الدخيلة', '9800'), ('دمياط', '5600')].indexed)
        {'date': '${5 + i}/3/2026', 'no': '${5501 + i}', 'port': port, 'system': 'وارد نهائي', 'receipt': '${7701 + i}', 'paid': '${6 + i}/3/2026', 'vat': vat, 'table': '0', 'kind': 'قطعي'},
    ]),
  },
  'eta-refund-5-income': {
    'taxpayer': 'شركة المثال للتجارة والتوزيع',
    ..._rows('i', [
      for (final (i, (name, total, got)) in const [('جهة المثال الأولى', '25000', '250'), ('جهة المثال الثانية', '18400', '184'), ('جهة المثال الثالثة', '9600', '96')].indexed)
        {'year': '2025', 'reg': '00022233${i + 1}', 'name': name, 'doc': '${901 + i}', 'type': 'إيصال سداد', 'total': total, 'date': '${15 + i}/4/2025', 'collected': got},
    ]),
  },
  'eta-ereceipt-1-authorization': {
    ..._co,
    'system': 'الإيصال',
    'joinKind': 'تطوعي',
    'office': 'النموذج أول',
    'address': '10 شارع المثال، مدينة النموذج',
    'email': 'info@example.com',
    'phone': '01000000000',
    'delegate': 'مفوض شركة المثال',
    'delegateEn': 'Example Delegate',
    'delegateId': '00000000000000',
    'delegatePhone': '01000000000',
    'delegateEmail': 'delegate@example.com',
    'signerName': 'ممثل شركة المثال',
    'signerRole': 'المدير المسئول',
    'poaNo': '123 لسنة 2026',
    'signerId': '00000000000000',
    'signerPhone': '01000000000',
  },
  'eta-ereceipt-2-voluntary': {
    ..._co,
    'office': 'النموذج أول',
    'email': 'info@example.com',
    'phone': '01000000000',
    'activity': 'تجارة أدوات مكتبية',
    'address': '10 شارع المثال، مدينة النموذج',
    'branches': '2',
    'receipts': '1500',
    'delegate': 'مسئول شركة المثال',
    'delegatePhone': '01000000000',
    'delegateEmail': 'delegate@example.com',
    'docDate': '1/12/2026',
    'signerName': 'ممثل شركة المثال',
    'signerRole': 'المدير المسئول',
    'poaNo': '123 لسنة 2026',
  },
  kDisputeId: {
    ..._co,
    'office': 'النموذج أول',
    'activity': 'تجارة أدوات مكتبية',
    'activityAddress': '10 شارع المثال، مدينة النموذج',
    'mailAddress': '10 شارع المثال، مدينة النموذج',
    'email': 'info@example.com',
    'phone': '01000000000',
    'taxTypes': [kDisputeTaxBoxes.first],
    'yearFrom': '2019',
    'yearTo': '2022',
    'base': '500000',
    'tax': '112500',
    'forum': 'لجنة الطعن',
    'committee': 'الطعن الضريبي بالنموذج',
    'appealNo': '456 لسنة 2025',
    'signerName': 'ممثل شركة المثال',
    'signerRole': 'المدير المسئول',
    'poa': '123 لسنة 2026',
  },
};
