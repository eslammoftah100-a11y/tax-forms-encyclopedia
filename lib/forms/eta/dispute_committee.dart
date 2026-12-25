/// نماذج لجنة إنهاء المنازعات الضريبية: 1 (إخطار للمحكمة أو اللجنة) و4 (توصية بالاتفاق) و5 (إخطار بإنهاء منازعة).
/// النص كالأصل المطبوع الذي أرسله أستاذ إسلام 2026-12-25 بلا خط يد ولا أختام، مع تصحيح الإملاء
/// (الاتفاق، للاتفاق، وبعرض، إثباتاً، اتخاذ، في، الآتي، فني، الإخطار، باسم، الضريبي، بناءً، وفقاً، قانوناً). رقم القانون ثابت «79 لسنة 2016» كالأصل.
library;

import '../form_dsl.dart';
import '../form_paint.dart' show FlowTight, flowFreeHeight;
import 'notice_kit.dart';

const kDispute1Id = 'eta-dispute-1-court-notice';
const kDispute4Id = 'eta-dispute-4-recommendation';
const kDispute5Id = 'eta-dispute-5-notice';

const kRecipientCourt = 'المحكمة المختصة أو لجنة الطعن';
const kRecipientOffice = 'المأمورية المختصة أو المركز';
const kRecipientTaxpayer = 'الممول';
const kRecipients = [kRecipientCourt, kRecipientOffice, kRecipientTaxpayer];

const kDisputeJudges = ['رئيس محكمة القضاء الإداري', 'رئيس المحكمة الإدارية العليا', 'رئيس لجنة الطعن'];
const kSirOffice = 'رئيس المأمورية', kSirCentre = 'رئيس المركز';
const kDisputeSirs = [kSirOffice, kSirCentre];
const kDisputeResults = ['بالاتفاق', 'عدم الاتفاق'];

/// قوائم يضيف إليها المستخدم ما ليس فيها، ويبقى ما أضافه في القائمة.
const kAddableChoices = {'judge', 'sirTitle', 'court1'};

const kToCourt = 'المحكمة', kToCommittee = 'لجنة الطعن';
const kAddressKinds = [kToCourt, kToCommittee];
const kCourts = ['القضاء الإداري', 'الإدارية العليا'];

const _crop = [0.0, 0.0, 1271.0, 1797.0];
const _cat = 'إنهاء المنازعات';
const _gCom = 'بيانات اللجنة', _gMembers = 'أعضاء اللجنة', _gTp = 'بيانات الممول', _gCase = 'النزاع', _gSession = 'الجلسة', _gAgree = 'ما تم الاتفاق عليه', _gTo = 'المخاطبة';

const _r = 1176.0, _l = 95.0;

/// خانة على سطر نقط رفيع، يصغر كلامها حتى سطرين إن طال.
List<FE> _f(double x, double xl, double c, String key, String label, {double size = 23, String group = '', FSrc src = FSrc.none, FKind kind = FKind.text, bool center = false, bool input = true}) => [
  FField(key, label, x, nTop(c, size), x - xl, size: size, lineGap: 40, fit: kind == FKind.text, kind: kind, group: group, src: src, centerValue: center, input: input),
  FDots(x, xl, c + 0.32 * size, step: 5, r: 0.8),
];

/// ترويسة اللجنة: الجهات يميناً، والشعار ورقم النموذج يساراً، وتحتها خط فاصل.
List<FE> _head(String no) => [
  nc(1000, 64, 'جمهورية مصر العربية', 25),
  nc(1000, 103, 'وزارة المالية', 25),
  nc(1000, 142, 'مصلحة الضرائب المصرية', 25),
  nc(1000, 182, 'لجنة إنهاء المنازعات الضريبية', 24),
  const FEmblem(180, 42, 128),
  nc(244, 196, no, 21),
  nt(_r, 232, 'الدائرة :', 23, b: true),
  ..._f(1075, 700, 232, 'disp_circle', 'الدائرة', group: _gCom),
  nt(_r, 274, 'العنوان :', 23, b: true),
  ..._f(1075, 700, 274, 'disp_address', 'عنوان اللجنة', group: _gCom),
];

/// قوس يضم أطراف أحد الطرفين واسمه يساره.
List<FE> _brace(double x, double top, double bottom, String t) {
  final mid = (top + bottom) / 2;
  return [
    FLineE(x, top + 8, x, bottom - 8, width: 1.8),
    FLineE(x, top + 8, x + 14, top, width: 1.8),
    FLineE(x, bottom - 8, x + 14, bottom, width: 1.8),
    FLineE(x - 14, mid, x, mid, width: 1.8),
    nt(x - 26, mid, t, 23, b: true),
  ];
}

// ---------------- نموذج 4 ----------------

const _sigAt = [0.0, 0.38, 0.75];

FBlock _line(String t, {double before = 6, double size = 23, bool bold = true, FAlign align = FAlign.right}) =>
    FBlock(text: t, size: size, bold: bold, before: before, align: align);

/// سطر أعمدة ثابتة: كل نص عند نسبته من العرض من اليمين.
FBlock _cols(List<(String, double)> cells, {double before = 8, double size = 23, bool bold = true}) =>
    FBlock(size: size, bold: bold, before: before, pairs: [for (final (t, at) in cells) FPair(t, '', at: at)]);

const _dots4 = '................................';

/// هامش التوقيعات واعتماد الوزير: أسفل كل صفحة من المحضر (قراره 2026-12-25)، فلا صفحة بلا توقيعات.
List<FBlock> _foot4() => [
  _cols([('توقيع الممول / المسجل', _sigAt[0]), ('توقيع أعضاء اللجنة', _sigAt[1]), ('توقيع رئيس اللجنة', _sigAt[2])], before: 10),
  _cols([(_dots4, _sigAt[0]), (_dots4, _sigAt[1]), (_dots4, _sigAt[2])], before: 10, bold: false),
  _cols([(_dots4, _sigAt[1])], before: 4, bold: false),
  const FBlock(rule: true, size: 20, before: 4),
  _line('للعرض على السيد الأستاذ وزير المالية أو من يفوضه للنظر في مدى اعتماد هذا المحضر .', before: 2, size: 22),
  _cols(const [('يعتمد ،،،', 0.79)], before: 0),
  _cols(const [('وزير المالية أو من يفوضه', 0.73)], before: 0),
  _cols(const [('..................................', 0.74)], before: 8, bold: false),
];

/// سطر الختام في الصفحة الأخيرة، و«يتبع» في غيرها.
List<FBlock> _end4(bool last) => last
    ? [_line('وبعرض التوصية أعلاه على الممول / المكلف وقع أدناه بقبولها .', before: 6), _line('وقد أقفل المحضر في تاريخه إثباتاً لما تقدم .', before: 0)]
    : [_line('يتبع ،،،', before: 6, align: FAlign.left)];

/// سطور نص الاتفاق التي تسعها الصفحة: الوحيدة، والأولى إن تلتها صفحات، وما بعدها.
const _rowsOne = 9, _rowsFirst = 10, _rowsNext = 25;
const _rowGap = 33.5;

FFlow _flow4(double y, String key, int rows, bool last) => FFlow(y, x1: _r, x2: _l, [
  FBlock(key: key, label: 'ما تم الاتفاق عليه', size: 23, justify: true, before: 0, group: _gAgree, rows: rows, rowGap: _rowGap, limit: 40000),
  ..._end4(last),
  ..._foot4(),
]);

/// أعلى الصفحة الأولى كالأصل.
List<FE> _top4() => [
  ..._head('( نموذج رقم ٤ توصية بإنهاء منازعة )'),
      const FLineE(_l, 302, _r, 302, width: 2.4),
      nc(635, 342, 'توصيـــة بالاتفـــاق', 38),
      nc(635, 389, 'على إنهاء منازعة ضريبية وفقاً للقانون رقم ٧٩ لسنة ٢٠١٦', 26),
      nt(_r, 440, 'إنه في يوم', 23, b: true),
      ..._f(1045, 790, 440, 'sessionDay', 'اليوم', group: _gSession, center: true),
      nt(778, 440, 'الموافق', 23, b: true),
      nd(680, 440, 430, 'sessionDate', 'تاريخ التوصية', 23, empty: '      /        /       ٢٠م', group: _gSession),
      nt(_r, 484, 'أولاً : قد تم الاتفاق بين :', 23, b: true),
      nt(_r, 528, 'الأستــــاذ :', 23, b: true),
      ..._f(1030, 520, 528, 'chairman', 'رئيس اللجنة', group: _gMembers),
      nt(508, 528, 'رئيس اللجنة :', 23, b: true),
      nt(_r, 571, 'والأستـاذين :', 23, b: true),
      ..._f(1030, 520, 571, 'councilMember', 'عضو مجلس الدولة', group: _gMembers),
      nt(508, 571, 'عضو مجلس الدولة :', 23, b: true),
      ..._f(1030, 520, 614, 'technicalMember', 'العضو الفني', group: _gMembers),
      nt(508, 614, 'عضو فني :', 23, b: true),
      ..._brace(268, 508, 634, 'طرف أول'),
      nt(_r, 668, 'ثانياً : الممول / المكلف :', 23, b: true),
      ..._f(915, 650, 668, 'taxpayer', 'اسم الممول / المكلف', group: _gTp, src: FSrc.taxpayer),
      nt(638, 668, 'النشـــاط :', 23, b: true),
      ..._f(510, 290, 668, 'activity', 'النشاط', group: _gTp, src: FSrc.activity),
      nt(_r, 711, 'المأمورية المختصة :', 23, b: true),
      ..._f(965, 650, 711, 'office', 'المأمورية المختصة', group: _gTp, src: FSrc.office),
      nt(638, 711, 'ملــف رقـم :', 23, b: true),
      ..._f(495, 290, 711, 'fileNo', 'رقم الملف', group: _gTp, src: FSrc.fileNo),
      nt(_r, 754, 'الفترة الضريبية :', 23, b: true),
      ..._f(990, 650, 754, 'periods', 'الفترة الضريبية', input: false),
      nt(638, 754, 'رقم التسجيل :', 23, b: true),
      ..._f(490, 290, 754, 'regNo', 'رقم التسجيل الضريبي', group: _gTp, src: FSrc.regNo, kind: FKind.regNo),
      nt(_r, 797, 'الكيــان القانوني :', 23, b: true),
      ..._f(985, 650, 797, 'entity', 'الكيان القانوني', group: _gTp, src: FSrc.entity),
      ..._brace(268, 648, 774, 'طرف ثان'),
      nc(635, 846, 'الموضـــــوع', 30, u: true),
      nt(_r, 894, 'قدم الممول / المكلف طلب برقم', 23, b: true),
      ..._f(843, 700, 894, 'requestNo', 'رقم الطلب', group: _gCase, center: true),
      nt(690, 894, 'بتاريخ', 23, b: true),
      nd(620, 894, 420, 'requestDate', 'تاريخ الطلب', 23, empty: '      /      /     ٢٠م', group: _gCase),
      nr(_l, 894, 'وفقاً للقانون رقم ٧٩ لسنة ٢٠١٦', 23, b: true),
      nt(_r, 937, 'لإنهاء النزاع موضوع الدعوى / الطعن / التظلم رقم', 23, b: true),
      ..._f(650, 390, 937, 'caseNo', 'رقم الدعوى / الطعن / التظلم', group: _gCase, center: true),
      nt(378, 937, 'لسنة', 23, b: true),
      ..._f(318, _l, 937, 'caseYear', 'لسنة', group: _gCase, center: true),
      nt(_r, 980, 'المنظور أمام', 23, b: true),
      ..._f(1030, 620, 980, 'forumName', 'المنظور أمام', group: _gCase),
      nt(608, 980, 'بخصوص', 23, b: true),
      ..._f(515, _l, 980, 'subject', 'بخصوص', group: _gCase),
      nt(_r, 1024, 'وقد تم التوصل للاتفاق معه كالآتي :', 23, b: true),
];

/// خلية في جدول البيانات: العنوان ثم قيمته.
List<FE> _cell(double right, double left, double c, double labelW, String label, String key) => [
  nt(right - 10, c, label, 19, b: true),
  FField(key, label, right - labelW, nTop(c, 19), right - labelW - left - 8, size: 19, lineGap: 34, fit: true, input: false, own: true),
];

const _sheetRows = [
  [('اسم الممول / المكلف :', 'taxpayer'), ('رقم التسجيل :', 'regNo')],
  [('النشاط :', 'activity'), ('رقم الملف :', 'fileNo')],
  [('الكيان القانوني :', 'entity'), ('المأمورية المختصة :', 'office')],
  [('رقم الطلب وتاريخه :', 'sheetRequest'), ('الفترة الضريبية :', 'periods')],
  [('الدعوى / الطعن / التظلم :', 'sheetCase'), ('المنظور أمام :', 'forumName')],
  [('نوع الوعاء :', 'subject'), ('تاريخ التوصية :', 'sessionDate')],
];

/// أعلى صفحات المتابعة: ترويسة مختصرة، وجدول بيانات متقارب من المكتوب في النموذج نفسه، وسطر خفيف، ثم «تابع».
List<FE> _sheet4(String page) {
  const top = 176.0, h = 42.0, mid = 635.0;
  final bottom = top + h * _sheetRows.length;
  return [
    nc(1000, 50, 'مصلحة الضرائب المصرية', 22),
    nc(1000, 86, 'لجنة إنهاء المنازعات الضريبية', 21),
    nt(_r, 134, 'الدائرة :', 21, b: true),
    FField('disp_circle', 'الدائرة', 1080, nTop(134, 21), 380, size: 21, lineGap: 34, fit: true, input: false),
    const FEmblem(195, 30, 88),
    nc(240, 138, '( نموذج رقم ٤ توصية بإنهاء منازعة )', 19),
    FRect(_l, top, _r - _l, bottom - top, width: 1.4),
    FLineE(mid, top, mid, bottom, width: 1),
    for (var i = 1; i < _sheetRows.length; i++) FLineE(_l, top + h * i, _r, top + h * i, width: 1),
    for (final (i, row) in _sheetRows.indexed) ...[
      ..._cell(_r, mid, top + h * (i + .5), 270, row[0].$1, row[0].$2),
      ..._cell(mid, _l, top + h * (i + .5), 215, row[1].$1, row[1].$2),
    ],
    FLineE(_l, bottom + 22, _r, bottom + 22, width: .7),
    nt(_r, bottom + 54, 'تابع توصية بالاتفاق على إنهاء منازعة ضريبية', 23, b: true),
    nt(762, bottom + 54, '($page)', 17),
  ];
}

String _join(List<String> l) => l.where((x) => x.isNotEmpty).join(' ');

Map<String, String> _sheetValues(FValues v) => {
  'sheetRequest': _join([fv(v, 'requestNo'), if (fv(v, 'requestDate').isNotEmpty) 'بتاريخ ${fv(v, 'requestDate')}']),
  'sheetCase': _join([if (fv(v, 'caseNo').isNotEmpty) 'رقم ${fv(v, 'caseNo')}', if (fv(v, 'caseYear').isNotEmpty) 'لسنة ${fv(v, 'caseYear')}']),
};

/// أطول أول جزء من [text] يسعه [rows] سطراً، مقطوعاً على كلمة، والباقي.
(String, String) _take(String text, int rows) {
  final probe = _dispute4([_top4()]);
  const measureKey = '_m';
  final flow = _flow4(1046, measureKey, rows, true), block = flow.blocks.first;
  double height(String t) => flowFreeHeight(probe, 0, flow, block, {measureKey: t}, const FlowTight(0));
  final room = height(List.filled(rows, 'س').join('\n')) + 0.5;
  if (height(text) <= room) return (text, '');
  final tokens = [for (final m in RegExp(r'\n|[^\s]+|[^\S\n]+').allMatches(text)) m[0]!];
  var lo = 1, hi = tokens.length - 1;
  while (lo < hi) {
    final m = (lo + hi + 1) ~/ 2;
    height(tokens.take(m).join().trimRight()) <= room ? lo = m : hi = m - 1;
  }
  return (tokens.take(lo).join().trimRight(), tokens.skip(lo).join().trimLeft());
}

/// نص الاتفاق موزعاً على الصفحات.
List<String> dispute4Chunks(String text) {
  if (_take(text, _rowsOne).$2.isEmpty) return [text];
  var (first, rest) = _take(text, _rowsFirst);
  // لا صفحة أخيرة بلا كلام
  if (rest.isEmpty) (first, rest) = _take(text, _rowsOne - 2);
  final out = [first];
  while (_take(rest, _rowsNext).$2.isNotEmpty) {
    var (part, left) = _take(rest, _rowsNext);
    out.add(part);
    rest = left;
  }
  return out..add(rest);
}

FormDef _expand4(FValues v) {
  final parts = dispute4Chunks(fv(v, 'agreement'));
  final n = parts.length;
  return _dispute4(
    [
      for (var i = 0; i < n; i++)
        [
          // «صفحة س من ص» أعلى كل صفحة حين يزيد المحضر على صفحة، وبخط صغير (قراره 2026-12-25)
          if (i == 0) ...[..._top4(), if (n > 1) nc(635, 32, 'صفحة 1 من $n', 17, b: false)] else ..._sheet4('صفحة ${i + 1} من $n'),
          _flow4(i == 0 ? 1046 : 520, 'agreement$i', i == 0 ? (n == 1 ? _rowsOne : _rowsFirst) : _rowsNext, i == n - 1),
        ],
    ],
    derive: (v) => {for (var i = 0; i < n; i++) 'agreement$i': parts[i], ..._sheetValues(v)},
  );
}

FormDef _dispute4(List<List<FE>> pages, {Map<String, String> Function(FValues)? derive, FormDef Function(FValues)? expand}) => FormDef(
  id: kDispute4Id,
  title: 'توصية بالاتفاق على إنهاء منازعة ضريبية',
  formNo: 'نموذج رقم (4) توصية بإنهاء منازعة',
  category: _cat,
  dense: true,
  dotScale: 1.6,
  crop: _crop,
  derive: derive,
  expand: expand,
  years: const [FYears('periods', 'yearFrom', 'yearTo')],
  extraInputs: const [
    FInput(key: 'yearFrom', label: 'الفترة الضريبية من سنة', kind: FKind.year, group: _gCase),
    FInput(key: 'yearTo', label: 'إلى سنة', kind: FKind.year, group: _gCase),
  ],
  pages: pages,
);

final formDispute4 = _dispute4([
  [..._top4(), _flow4(1046, 'agreement', _rowsOne, true)],
], expand: _expand4);

// ---------------- نموذج 5 ----------------

String _bare(String office, String word) => office.startsWith('$word ') ? office.substring(word.length).trim() : office;

/// ما يُكتب بعد «السيد الأستاذ» لنسخة المأمورية أو المركز.
String sirOfficeText(FValues v) {
  final title = fv(v, 'sirTitle'), office = fv(v, 'office');
  if (title.isEmpty) return office;
  if (office.isEmpty) return title;
  if (title == kSirOffice) return 'رئيس مأمورية ${_bare(office, 'مأمورية')}';
  if (title == kSirCentre) return 'رئيس مركز ${_bare(office, 'مركز')}';
  return '$title $office';
}

/// الجهات التي تخرج لها نسخ، بترتيب ثابت. بلا اختيار: نسخة واحدة (قائمة فارغة).
List<String> dispute5Recipients(FValues v) => [
  for (final r in kRecipients)
    if (fmarked(v, 'recipients', r)) r,
];

/// «المستشار» و«الأستاذ» لنسخة [to]؛ ما لا يخص النسخة يبقى نقطاً.
(String, String) dispute5Address(FValues v, String? to) => switch (to) {
  kRecipientCourt => (fv(v, 'judge'), ''),
  kRecipientOffice => ('', sirOfficeText(v)),
  // الاسم المكتوب بجانب الاختيار، وإلا اسم الممول من بياناته
  kRecipientTaxpayer => ('', fv(v, 'toName').isEmpty ? fv(v, 'taxpayer') : fv(v, 'toName')),
  _ => (fv(v, 'judge'), sirOfficeText(v)),
};

/// كلمة الاختيار: مسطّرة إن كانت هي المختارة.
List<FE> _opt(double x, double c, String t, String value, double size) => [
  FText(x, nTop(c, size), t, size: size, bold: true, underline: true, showIf: 'result=$value'),
  FText(x, nTop(c, size), t, size: size, bold: true, showIf: '!result=$value'),
];

List<FE> _page5() => [
  ..._head('( نموذج رقم ٥ )'),
  const FLineE(_l, 302, _r, 302, width: 2.4),
  nc(635, 346, 'إخطـــار بإنهـــاء منـــازعة', 36),
  ..._opt(768, 396, 'بالاتفاق', kDisputeResults[0], 30),
  nt(662, 396, '/', 30, b: true),
  ..._opt(635, 396, 'عدم الاتفاق', kDisputeResults[1], 30),
  nt(_r, 462, 'السيد المستشار :', 24, b: true),
  ..._f(975, _l, 462, 'toJudge', 'السيد المستشار', size: 24, input: false),
  nt(_r, 512, 'السيــد الأستــاذ :', 24, b: true),
  ..._f(975, _l, 512, 'toSir', 'السيد الأستاذ', size: 24, input: false),
  nc(635, 566, 'تحية طيبة وبعد ،،،', 25),
  nt(_r, 620, 'نتشرف أن نحيط علم سيادتكم أنه بخصوص طلب إنهاء المنازعة المقدم :', 23, b: true),
  nt(_r, 668, 'بتاريخ :', 23, b: true),
  nd(1075, 668, 870, 'requestDate', 'تاريخ الطلب', 23, empty: '      /      /     ٢٠م', group: _gCase),
  nt(850, 668, 'برقم :', 23, b: true),
  ..._f(775, 620, 668, 'requestNo', 'رقم الطلب', group: _gCase, center: true),
  nt(600, 668, 'من :', 23, b: true),
  ..._f(540, _l, 668, 'requestFrom', 'مقدم الطلب (من)', group: _gCase),
  for (final (i, (label, key, name, src)) in const [
    ('الاســـــــــم :', 'taxpayer', 'اسم الممول / المكلف', FSrc.taxpayer),
    ('النشـــــــاط :', 'activity', 'النشاط', FSrc.activity),
    ('العــنـــــوان :', 'address', 'العنوان', FSrc.address),
    ('الكيان القانوني :', 'entity', 'الكيان القانوني', FSrc.entity),
    ('رقم التسجيـل :', 'regNo', 'رقم التسجيل الضريبي', FSrc.regNo),
    ('رقـم المــلـف :', 'fileNo', 'رقم الملف', FSrc.fileNo),
    ('نوع الوعــــاء :', 'baseType', 'نوع الوعاء', FSrc.none),
  ].indexed) ...[
    nt(_r, 716.0 + 46 * i, label, 23, b: true),
    ..._f(975, _l, 716.0 + 46 * i, key, name, group: i == 6 ? _gCase : _gTp, src: src, kind: key == 'regNo' ? FKind.regNo : FKind.text),
  ],
  nt(_r, 1050, 'في الدعوى / الطعن / التظلم رقم', 23, b: true),
  ..._f(833, 650, 1050, 'caseNo', 'رقم الدعوى / الطعن / التظلم', group: _gCase, center: true),
  nt(638, 1050, 'لسنة', 23, b: true),
  ..._f(575, 450, 1050, 'caseYear', 'لسنة', group: _gCase, center: true),
  nt(438, 1050, 'المقيد أمام', 23, b: true),
  ..._f(300, _l, 1050, 'forumName', 'المقيد أمام', group: _gCase),
  nt(_r, 1100, 'والذي تم إيقافه لإنهاء المنازعة مع المصلحة بأنه قد تم', 23, b: true),
  ..._opt(674, 1100, 'الاتفاق', kDisputeResults[0], 23),
  nt(601, 1100, '/', 23, b: true),
  ..._opt(580, 1100, 'عدم الاتفاق', kDisputeResults[1], 23),
  nt(460, 1100, 'مع الممول / المسجل / المذكور .', 23, b: true),
  nt(_r, 1147, 'ومرفق لسيادتكم صورة معتمدة من المحضر المحرر في هذا الشأن .', 23, b: true),
  nt(_r, 1194, 'نأمل اتخاذ الإجراء القانوني بهذا الخصوص.', 23, b: true),
  nc(635, 1252, 'وتقبلوا وافر الاحترام والتحية ،،،', 25),
  nc(1020, 1315, 'أمين السر', 24),
  const FDots(1120, 920, 1395, step: 5, r: 0.8),
  nc(270, 1315, 'رئيس اللجنة', 24),
  const FDots(385, 155, 1395, step: 5, r: 0.8),
  nt(_r, 1450, 'تحريراً في :', 23, b: true),
  nd(1035, 1450, 820, 'docDate', 'تحريراً في', 23, empty: '      /        /       ٢٠م', group: _gSession),
  nt(_r, 1514, 'يتم مراسلة الجهة الوارد منها الملف (المحكمة / لجنة الطعن / لجنة التوفيق أو التظلمات المختصة – المأمورية / .... إلخ)', 19.5, b: true),
  nt(_r, 1550, 'الإدارة المركزية لإنهاء المنازعات / الإدارة المركزية للقضايا الضريبية .', 19.5, b: true),
  const FLineE(_l, 1590, _r, 1590, width: 1.8),
  nt(_r, 1630, 'العنوان :', 22, b: true),
  ..._f(1075, 560, 1630, 'disp_address', 'عنوان اللجنة', size: 22, input: false),
  nt(540, 1630, 'فاكس اللجنة :', 22, b: true),
  ..._f(385, _l, 1630, 'disp_fax', 'فاكس اللجنة', size: 22, group: _gCom),
];

/// نسخة لكل جهة مختارة بنفس البيانات في ملف واحد.
FormDef _expand5(FValues v) {
  final to = dispute5Recipients(v);
  final copies = to.isEmpty ? <String?>[null] : <String?>[...to];
  return _dispute5(
    [
      for (var i = 0; i < copies.length; i++)
        [
          for (final e in _page5())
            e is FField && (e.key == 'toJudge' || e.key == 'toSir')
                ? FField('${e.key}$i', e.label, e.x, e.y, e.w, size: e.size, lineGap: e.lineGap, fit: e.fit, input: false)
                : e,
        ],
    ],
    derive: (v) => {
      for (final (i, c) in copies.indexed) ...{'toJudge$i': dispute5Address(v, c).$1, 'toSir$i': dispute5Address(v, c).$2},
    },
  );
}

FormDef _dispute5(List<List<FE>> pages, {Map<String, String> Function(FValues)? derive, FormDef Function(FValues)? expand}) => FormDef(
  id: kDispute5Id,
  title: 'إخطار بإنهاء منازعة (بالاتفاق / عدم الاتفاق)',
  formNo: 'نموذج رقم (5) إخطار بإنهاء منازعة',
  category: _cat,
  dense: true,
  dotScale: 1.6,
  crop: _crop,
  derive: derive,
  expand: expand,
  extraInputs: const [
    FInput(key: 'result', label: 'نتيجة المنازعة', kind: FKind.choice, options: kDisputeResults, group: _gCase),
    FInput(key: 'recipients', label: 'الجهات المخاطَبة (نسخة لكل جهة)', kind: FKind.multi, options: kRecipients, group: _gTo),
    FInput(key: 'toName', label: 'اسم الممول أو الشركة', group: _gTo, when: 'recipients~$kRecipientTaxpayer', hint: 'إن تُرك فارغاً يُكتب اسم الممول من بياناته', limit: 60),
    FInput(key: 'judge', label: 'السيد المستشار', kind: FKind.choice, options: kDisputeJudges, group: _gTo),
    FInput(key: 'sirTitle', label: 'السيد الأستاذ (للمأمورية أو المركز)', kind: FKind.choice, options: kDisputeSirs, group: _gTo),
    FInput(key: 'office', label: 'اسم المأمورية أو المركز', src: FSrc.office, group: _gTo),
  ],
  pages: pages,
);

final formDispute5 = _dispute5([_page5()], expand: _expand5);

// ---------------- نموذج 1 ----------------

final formDispute1 = FormDef(
  id: kDispute1Id,
  title: 'إخطار للمحكمة / لجنة الطعن بطلب إنهاء المنازعة',
  formNo: 'نموذج رقم (1) إخطار للمحكمة / لجنة طعن / لجنة توفيق',
  category: _cat,
  dense: true,
  dotScale: 1.6,
  crop: _crop,
  extraInputs: const [
    FInput(key: 'addressKind', label: 'يُرسل الإخطار إلى', kind: FKind.choice, options: kAddressKinds, group: _gTo),
    FInput(key: 'court1', label: 'محكمة', kind: FKind.choice, options: kCourts, group: _gTo, when: 'addressKind=$kToCourt'),
    FInput(key: 'committee', label: 'أمين سر لجنة', group: _gTo, when: 'addressKind=$kToCommittee', hint: 'مثل: الطعن الضريبي'),
    FInput(key: 'toAddress', label: 'عنوان الجهة المرسل إليها', group: _gTo),
  ],
  pages: [
    [
      ..._head('( نموذج ١ )'),
      nc(244, 228, 'إخطار للمحكمة / لجنة طعن / لجنة توفيق', 19),
      const FLineE(_l, 302, _r, 302, width: 2.4),
      nt(_r, 352, 'السيد الأستاذ / رئيس قلم كتاب محكمة', 24, b: true),
      ..._f(798, _l, 352, 'court1', 'محكمة', size: 24, input: false),
      nt(_r, 402, 'السيــد الأستــاذ / أمين ســر لجنة', 24, b: true),
      ..._f(874, _l, 402, 'committee', 'أمين سر لجنة', size: 24, input: false),
      nt(_r, 452, 'العنــــــوان /', 24, b: true),
      ..._f(1015, _l, 452, 'toAddress', 'عنوان الجهة', size: 24, input: false),
      nc(635, 508, 'تحية طيبة وبعد ،،', 25),
      nt(_r, 560, 'بناءً على أحكام القانون رقم ٧٩ لسنة ٢٠١٦م .', 23, b: true),
      nt(_r, 606, 'نتشرف بإخطاركم أنه بخصوص الدعوى / الطعن / التظلم رقم :', 23, b: true),
      ..._f(520, 320, 606, 'caseNo', 'رقم الدعوى / الطعن / التظلم', group: _gCase, center: true),
      nt(308, 606, 'لسنة :', 23, b: true),
      ..._f(232, _l, 606, 'caseYear', 'لسنة', group: _gCase, center: true),
      for (final (i, (label, key, name, src)) in const [
        ('المقيـــــــــــــد باسم :', 'taxpayer', 'اسم الممول / المكلف', FSrc.taxpayer),
        ('رقـــم التسجيـــــل :', 'regNo', 'رقم التسجيل الضريبي', FSrc.regNo),
        ('رقم الملف الضريبي :', 'fileNo', 'رقم الملف', FSrc.fileNo),
        ('المأموريـة المختصـة :', 'office', 'المأمورية المختصة', FSrc.office),
        ('النـشـــــــــــــــاط :', 'activity', 'النشاط', FSrc.activity),
      ].indexed) ...[
        nt(_r, 652.0 + 46 * i, label, 23, b: true),
        ..._f(920, _l, 652.0 + 46 * i, key, name, group: _gTp, src: src, kind: key == 'regNo' ? FKind.regNo : FKind.text),
      ],
      nt(_r, 882, 'قد تقدم الممول / المسجل :', 23, b: true),
      ..._f(880, _l, 882, 'taxpayer', 'اسم الممول / المكلف', input: false),
      nt(_r, 930, 'بطلب لإنهاء المنازعة القائمة بينه وبين المصلحة عن الفترة الضريبية من :', 23, b: true),
      ..._f(425, 285, 930, 'yearFrom', 'الفترة الضريبية من سنة', group: _gCase, center: true, kind: FKind.year),
      nt(272, 930, 'إلى :', 23, b: true),
      ..._f(212, _l, 930, 'yearTo', 'إلى سنة', group: _gCase, center: true, kind: FKind.year),
      nt(_r, 978, 'نوع الوعاء /', 23, b: true),
      ..._f(1030, _l, 978, 'baseType', 'نوع الوعاء', group: _gCase),
      nt(_r, 1026, 'والمنظورة أمام سيادتكم .', 23, b: true),
      nt(_r - 40, 1082, 'نأمل التكرم بعرض هذا الإخطار « خلال خمسة أيام من تاريخ استلامه » على السيد المستشار', 23, b: true),
      nt(_r, 1124, 'رئيس « المحكمة / اللجنة » وفقاً لنص المادة الرابعة من القانون المذكور مع مراعاة ما يترتب على', 23, b: true),
      nt(_r, 1166, 'هذا الإخطار قانوناً .', 23, b: true),
      nt(_r - 40, 1214, 'ونرجو التكرم بتسليم مندوب اللجنة صور المستندات المودعة بملف الدعوى / الطعن .', 23, b: true),
      nc(635, 1284, 'وتقبلوا وافر الاحترام والتحية ،،', 25),
      nc(1020, 1360, 'أمين السر', 24),
      const FDots(1120, 920, 1445, step: 5, r: 0.8),
      nc(270, 1360, 'رئيس اللجنة', 24),
      const FDots(385, 155, 1445, step: 5, r: 0.8),
      nt(_r, 1520, 'تحريراً في :', 23, b: true),
      nd(1035, 1520, 820, 'docDate', 'تحريراً في', 23, empty: '          /          /', group: _gSession),
      const FLineE(_l, 1590, _r, 1590, width: 1.8),
      nt(_r, 1635, 'العنوان :', 22, b: true),
      ..._f(1075, 640, 1635, 'disp_address', 'عنوان اللجنة', size: 22, input: false),
      nt(625, 1635, 'ت :', 22, b: true),
      ..._f(585, 385, 1635, 'disp_phone', 'تليفون اللجنة', size: 22, group: _gCom),
      nt(370, 1635, 'فاكس اللجنة :', 22, b: true),
      ..._f(218, _l, 1635, 'disp_fax', 'فاكس اللجنة', size: 22, group: _gCom),
    ],
  ],
);
