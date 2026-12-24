/// أمثلة نماذج ضريبة الدمغة (الإصدار 1.7)، وكل بياناتها مخترعة. تُضم إلى الأمثلة في examples.dart.
library;

const _who = {'taxpayer': 'شركة المثال', 'regNo': '000123456', 'fileNo': '5/123/456/78/9'};
const _office = {
  ..._who,
  'office_name': 'النموذج أول',
  'office_unit': 'الثانية',
  'office_address': '5 شارع النموذج، مدينة النموذج',
  'office_phone': '0200000000',
  'office_email': 'office@example.com',
  'office_fax': '0200000',
  'outNo': '125',
  'outDate': '10/1/2027',
  'activity': 'تجارة أدوات مكتبية',
  'activityAddress': '10 شارع المثال، مدينة النموذج',
};
const _notice = {
  'regNo': '000123456',
  'fileNo': '5/123/456/78/9',
  'taxpayer': 'شركة المثال المساهمة',
  'office': 'النموذج أول',
  'address': '10 شارع المثال، مدينة النموذج',
  'chequeNo': '00012345',
  'payDate': '10/2/2027',
  'finName': 'أحمد المثال',
  'gmName': 'محمود المثال',
  'docDate': '12/2/2027',
};

/// صفوف جدول: مفتاح الصف ثم قيم أعمدته بترتيب [cols].
Map<String, String> _t(List<String> cols, Map<String, List<Object>> rows) => {
  for (final r in rows.entries)
    for (final (i, v) in r.value.indexed) '${r.key}_${cols[i]}': '$v',
};

/// صفوف التأمين: القيمة، ثم حتى الشهر الحالي، ثم الضريبة بنسبتها [rate] في المائة، مستحقة ومسددة.
Map<String, String> _ins(Map<String, int> values, int rate) => _t(const ['value', 'sum', 'due', 'paid'], {for (final e in values.entries) e.key: [e.value, e.value * 2, e.value * 2 * rate ~/ 100, e.value * 2 * rate ~/ 100]});

const _sites = ['شركة المثال للأغذية', 'مصنع النموذج للأثاث', 'مكتبة المثال', 'مطعم النموذج', 'معرض المثال', 'شركة النموذج للنقل', 'مدرسة المثال'];

Map<String, String> _ads() => {
  for (var i = 0; i < 21; i++) ...{
    'r${i + 1}_name': _sites[i % 7],
    'r${i + 1}_address': '${i + 1} شارع النموذج، مدينة المثال',
    'r${i + 1}_fee': '${2000 + 500 * (i % 4)}',
    'r${i + 1}_period': '${7 * (i % 3 + 1)} يوم',
    'r${i + 1}_date': '${i + 1}/1/2027',
  },
};

/// صفوف ظهر 13: [n] صفاً، والضريبة [rate] في المائة من [base]، وصف الإجمالي بمجاميعها.
Map<String, String> _lots(String p, int n, int rate, Map<String, String> Function(int i) text, Map<String, int Function(int i)> nums, String base) => {
  for (var i = 1; i <= n; i++) ...{
    for (final e in text(i).entries) '$p${i}_${e.key}': e.value,
    for (final e in nums.entries) '$p${i}_${e.key}': '${e.value(i)}',
    for (final k in const ['due', 'paid']) '$p${i}_$k': '${nums[base]!(i) * rate ~/ 100}',
  },
  for (final e in nums.entries) '${p}T_${e.key}': '${[for (var i = 1; i <= n; i++) e.value(i)].reduce((a, b) => a + b)}',
  for (final k in const ['due', 'paid']) '${p}T_$k': '${[for (var i = 1; i <= n; i++) nums[base]!(i) * rate ~/ 100].reduce((a, b) => a + b)}',
};

Map<String, String> _claim(String who) => {
  ..._office,
  'taxpayer': who,
  'address': '10 شارع المثال، مدينة النموذج',
  'years': '2023 / 2025',
  'basis': 'عدم الطعن',
  'due': '45000',
  'delay': '3000',
  'previous': '2000',
  'settlementNo': '15',
  'settlementDate': '5/3/2026',
  'totalDue': '50000',
  'paid': '18000',
  'other1_item': 'شيك رقم 00012345',
  'other1': '1500',
  'other2_item': 'تسوية رصيد سابق',
  'other2': '500',
  'balance': '30000',
  'debit': '30000',
  'auditor': 'أحمد المثال',
  'collector': 'محمود المثال',
  'manager': 'سامي المثال',
  'docDate': '10/1/2027',
}..remove('activityAddress');

final stampExamples = <String, Map<String, dynamic>>{
  'eta-stamp-1-audit-date': {
    ..._office,
    'officer': 'أحمد المثال',
    'visitDate': '1/2/2027',
    'periodFrom': '1/2025',
    'periodTo': '12/2025',
    'auditFrom': '1/2/2027',
    'auditTo': '15/2/2027',
    'duration': '15 يوماً',
    'docDate': '10/1/2027',
    'manager': 'سامي المثال',
  },
  'eta-stamp-2-access-request': {
    ..._office,
    'request': '1- بيان بالعقود المبرمة خلال عام 2025.\n2- دفتر اليومية ودفتر الأستاذ عن الفترة ذاتها.\n3- صور إيصالات سداد ضريبة الدمغة عن كل شهر.\n4- كشف بالإعلانات المنشورة وتكلفتها.\n5- كشف بأسماء الموردين وقيمة التعامل مع كل منهم.',
    'docDate': '10/1/2027',
    'manager': 'سامي المثال',
  },
  'eta-stamp-3-access-minutes': {
    ..._office,
    'accessDate': '1/2/2027',
    'officer': 'أحمد المثال',
    'seen1': 'دفتر اليومية ودفتر الأستاذ عن عام 2025.\nالعقود المبرمة مع الموردين وعددها 12 عقداً.\nإيصالات سداد ضريبة الدمغة عن الأشهر من يناير إلى يونيو 2025.',
    'seen2': 'كشف بالإعلانات المنشورة خلال عام 2025.\nفواتير الشراء من رقم 1 إلى رقم 150.',
    'violations': '1- عدم توريد ضريبة الدمغة المستحقة على عقدين.\n2- عدم إخطار المأمورية بإعلانات شهري يوليو وأغسطس 2025.',
    'docDate': '1/2/2027',
    'taxOfficer': 'أحمد المثال',
  },
  'eta-stamp-4-claim-natural': _claim('أحمد محمد المثال'),
  'eta-stamp-5-claim-legal': _claim('شركة المثال'),
  'eta-stamp-6-insurance': {
    ..._notice,
    'taxpayer': 'شركة المثال للتأمين',
    'month': 'يناير 2027',
    'cash': '37800',
    ..._ins(const {'a1': 50000, 'a2': 30000, 'a3': 20000, 'a4': 10000, 'a9': 110000}, 1),
    ..._ins(const {'b1': 20000, 'b2': 10000, 'b3': 15000, 'b4': 25000, 'b5': 10000, 'b6': 10000, 'b7': 20000, 'b8': 30000, 'b9': 140000, 'c1': 38000, 'c9': 38000}, 10),
    // 110000 بنسبة 1٪ و178000 بنسبة 10٪، عن شهرين
    't_value': '288000',
    't_sum': '576000',
    't_due': '37800',
    't_paid': '37800',
  },
  'eta-stamp-7-insurance-annual': {..._notice, 'taxpayer': 'شركة المثال للتأمين', 'cash': '9600', 'count': '240', 'value': '1200000', 'due': '9600', 'paid': '9600'},
  'eta-stamp-8-credit': {
    ..._notice,
    'taxpayer': 'بنك المثال',
    'quarter': 'الأولى',
    'cash': '5000',
    ..._t(const ['value', 'due', 'paid', 'sum'], {
      'a': [4000000, 2000, 2000, 4000000],
      'b': [3000000, 1500, 1500, 3000000],
      'c': [1000000, 500, 500, 1000000],
      'd': [1500000, 750, 750, 1500000],
      'e': [500000, 250, 250, 500000],
      't': [10000000, 5000, 5000, 10000000],
    }),
  },
  'eta-stamp-9-ads-natural': {..._notice, 'taxpayer': 'وكالة المثال للإعلان', 'month': 'يناير 2027', 'cash': '11400', 'value': '57000', 'due': '11400', 'paid': '11400', ..._ads()},
  'eta-stamp-10-ads-legal': {..._notice, 'taxpayer': 'شركة المثال للدعاية', 'month': 'يناير 2027', 'cash': '11400', 'value': '57000', 'due': '11400', 'paid': '11400', ..._ads()},
  'eta-stamp-11-travel': {
    ..._notice,
    'taxpayer': 'شركة المثال للنقل',
    'month': 'يناير 2027',
    'cash': '3550',
    ..._t(const ['count', 'value', 'due', 'paid'], {
      'a': [100, 20000, 500, 500],
      'b': [50, 5000, 250, 250],
      'c': [80, 40000, 400, 400],
      'd': [120, 360000, 1200, 1200],
      'e': [60, 30000, 300, 300],
      'f': [150, 45000, 750, 750],
      'g': [20, 2000, 100, 100],
      'h': [10, 1000, 50, 50],
      't': [590, 503000, 3550, 3550],
    }),
  },
  'eta-stamp-12-freight': {
    ..._notice,
    'taxpayer': 'شركة المثال للشحن',
    'month': 'يناير 2027',
    'cash': '1550',
    ..._t(const ['docs', 'papers', 'value', 'due', 'paid'], {
      'a': [40, 80, 200000, 400, 400],
      'b': [60, 60, 90000, 300, 300],
      'c': [25, 50, 150000, 250, 250],
      'd': [15, 30, 45000, 150, 150],
      'e': [100, 100, 10000, 200, 200],
      'f': [50, 50, 7500, 100, 100],
      'g': [20, 20, 4000, 60, 60],
      'h': [15, 15, 3000, 40, 40],
      'i': [10, 10, 2000, 30, 30],
      'j': [5, 5, 1000, 20, 20],
    }),
  },
  'eta-stamp-13-lottery': {
    ..._notice,
    'taxpayer': 'جمعية المثال',
    'cash': '159000',
    'kinds': ['المراهنات', 'اليانصيب', 'المسابقات', 'الأنصبة والمزايا'],
    // بنود الوجه الأربعة، ومجموع (أ) = المراهنون واليانصيب
    ..._t(const ['value', 'due', 'paid'], {
      'a': [80000, 48000, 48000],
      'b': [80000, 48000, 48000],
      'c': [75000, 15000, 15000],
      'd': [320000, 48000, 48000],
    }),
    ..._lots('l', 16, 60, (i) => {'name': i <= 8 ? 'نادي المثال' : 'جمعية المثال', 'winNo': '${1000 + 37 * i}'}, {'value': (_) => 10000, 'pool': (_) => 50000, 'win': (_) => 10000}, 'win'),
    ..._lots('m', 15, 20, (i) => {'name': 'شركة المثال، مسابقة رقم $i'}, {'value': (_) => 5000}, 'value'),
    ..._lots('s', 16, 15, (i) => {'name': 'بنك المثال', 'drawNo': '$i / 2027', 'nature': 'سحب شهري', 'prize': '400 دولار'}, {'egp': (_) => 20000}, 'egp'),
  },
  'eta-stamp-14-utilities': {
    ..._notice,
    'taxpayer': 'شركة المثال للمرافق',
    'month': 'يناير 2027',
    'cash': '3000',
    'utilities': ['المياه', 'الكهرباء'],
    ..._t(const ['current', 'fresh', 'due', 'paid'], {
      'a': [1000, 50, 1050, 1050],
      'b': [800, 40, 840, 840],
      'c': [500, 20, 520, 520],
      'd': [400, 10, 410, 410],
      'e': [170, 10, 180, 180],
    }),
  },
  'eta-stamp-15-electricity': {..._gas, 'utility': 'الكهرباء', ..._gasRows},
  'eta-stamp-15b-gas': {..._gas, ..._gasRows},
  'eta-stamp-15c-gas-industrial': {..._gas, 'cash': '6000', 'a_qty': '200000', 'a_due': '6000', 'a_paid': '6000'},
  'eta-stamp-16-telephone': {
    ..._notice,
    'taxpayer': 'شركة المثال للاتصالات',
    'month': 'يناير 2027',
    'cash': '3000',
    'f_item': 'خطوط بيانات',
    'g_item': 'خطوط مؤجرة',
    ..._t(const ['current', 'fresh', 'due', 'paid'], {
      'a': [1000, 50, 1050, 1050],
      'b': [1875, 75, 1950, 1950], // مجموع أنظمته
      'c': [700, 30, 730, 730],
      'd': [800, 20, 820, 820],
      'e': [200, 10, 210, 210],
      'f': [100, 10, 110, 110],
      'g': [75, 5, 80, 80],
      't': [2875, 125, 3000, 3000],
    }),
  },
};

const _gas = {'taxpayer': 'شركة المثال المساهمة', 'regNo': '000123456', 'office': 'النموذج أول', 'address': '10 شارع المثال، مدينة النموذج', 'month': 'يناير 2027', 'chequeNo': '00012345', 'cash': '9000', 'payDate': '10/2/2027', 'finName': 'أحمد المثال', 'gmName': 'محمود المثال', 'docDate': '12/2/2027'};
const _gasRows = {'a_qty': '200000', 'a_due': '6000', 'a_paid': '6000', 'b_qty': '100000', 'b_due': '3000', 'b_paid': '3000', 't_due': '9000', 't_paid': '9000'};
