/// ملف Excel للبيانات الجدولية ([FSheet]): عنوان الورقة وسطورها وجدولها كما في Word، من اليمين لليسار،
/// طولي أو عرضي كالنموذج، وبلا حماية ليضيف المستخدم ما يشاء من سطور وأعمدة.
library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'form_dsl.dart';

/// الشعار يظهر في الملف فقط لو كان في النموذج نفسه.
bool formHasEmblem(FormDef def) => def.pages.any((p) => p.any((e) => e is FEmblem));

String _x(String s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;').replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '');

String _latin(String s) {
  const ar = '٠١٢٣٤٥٦٧٨٩';
  for (var i = 0; i < 10; i++) {
    s = s.replaceAll(ar[i], '$i');
  }
  return s.replaceAll('٫', '.').replaceAll('٬', ',').trim();
}

double? _amount(String s) {
  final t = _latin(s).replaceAll(',', '').replaceAll(' ', '');
  return RegExp(r'^\d+(\.\d+)?$').hasMatch(t) ? double.parse(t) : null;
}

/// «يوم/شهر/سنة» ← رقم التاريخ في Excel؛ null لو لم يكن تاريخاً صحيحاً (فيُكتب نصاً كما هو).
int? _date(String s) {
  final m = RegExp(r'^(\d{1,2})\s*[/\-.]\s*(\d{1,2})\s*[/\-.]\s*(\d{4})$').firstMatch(_latin(s));
  if (m == null) return null;
  final d = int.parse(m[1]!), mo = int.parse(m[2]!), y = int.parse(m[3]!);
  final t = DateTime.utc(y, mo, d);
  return t.day != d || t.month != mo || y < 1900 ? null : t.difference(DateTime.utc(1899, 12, 30)).inDays;
}

String _col(int i) => i < 26 ? String.fromCharCode(65 + i) : '${_col(i ~/ 26 - 1)}${_col(i % 26)}';

// ترتيب الأنماط في cellXfs
const _sTitle = 1, _sLine = 2, _sHead = 3, _sText = 4, _sDate = 5, _sAmount = 6, _sLabel = 7, _sSum = 8, _sNo = 9;

const _styles = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
    '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
    '<numFmts count="2"><numFmt numFmtId="164" formatCode="dd/mm/yyyy"/><numFmt numFmtId="165" formatCode="#,##0.00"/></numFmts>'
    '<fonts count="4"><font><sz val="11"/><name val="Arial"/></font><font><b/><sz val="15"/><name val="Arial"/></font>'
    '<font><b/><sz val="12"/><name val="Arial"/></font><font><b/><sz val="11"/><name val="Arial"/></font></fonts>'
    '<fills count="2"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill></fills>'
    '<borders count="2"><border/><border><left style="thin"/><right style="thin"/><top style="thin"/><bottom style="thin"/></border></borders>'
    '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
    '<cellXfs count="10">'
    '<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
    '${_xfTitle}${_xfLine}${_xfHead}${_xfText}${_xfDate}${_xfAmount}${_xfLabel}${_xfSum}${_xfNo}'
    '</cellXfs><cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles></styleSheet>';

const _center = '<alignment horizontal="center" vertical="center" wrapText="1" readingOrder="2"/></xf>';
const _all = 'fillId="0" xfId="0" applyNumberFormat="1" applyFont="1" applyBorder="1" applyAlignment="1">$_center';
const _xfTitle = '<xf numFmtId="0" fontId="1" borderId="0" $_all';
const _xfLine = '<xf numFmtId="0" fontId="2" borderId="0" $_all';
const _xfHead = '<xf numFmtId="0" fontId="3" borderId="1" $_all';
const _xfText = '<xf numFmtId="49" fontId="0" borderId="1" $_all';
const _xfDate = '<xf numFmtId="164" fontId="0" borderId="1" $_all';
const _xfAmount = '<xf numFmtId="165" fontId="0" borderId="1" $_all';
const _xfLabel = '<xf numFmtId="0" fontId="2" borderId="1" $_all';
const _xfSum = '<xf numFmtId="165" fontId="3" borderId="1" $_all';
const _xfNo = '<xf numFmtId="1" fontId="0" borderId="1" $_all';

/// [emblem]: صورة PNG للشعار، تُستعمل فقط إن كان النموذج يحمله.
Uint8List formXlsx(FormDef def, FValues v, {Uint8List? emblem}) {
  final s = def.sheet!;
  final values = {...v, ...?def.derive?.call(v)};
  final n = s.cols.length, last = _col(n - 1);
  String get(String k) => '${values[k] ?? ''}'.trim();

  var filled = 0;
  for (var r = s.maxRows; r > 0 && filled == 0; r--) {
    if (s.cols.skip(1).any((c) => get(s.rowKey(r, c.$1)).isNotEmpty)) filled = r;
  }
  final count = math.max(s.minRows, filled);

  final rows = <String>[], merges = <String>[];
  var at = 0;
  String str(String ref, int style, String t) => t.isEmpty ? '<c r="$ref" s="$style"/>' : '<c r="$ref" s="$style" t="inlineStr"><is><t xml:space="preserve">${_x(t)}</t></is></c>';
  String num_(String ref, int style, num x) => '<c r="$ref" s="$style"><v>$x</v></c>';
  void row(String cells, {double? height}) {
    at++;
    rows.add('<row r="$at"${height == null ? '' : ' ht="$height" customHeight="1"'}>$cells</row>');
  }

  void full(String t, int style, double height) {
    row([for (var i = 0; i < n; i++) str('${_col(i)}${at + 1}', style, i == 0 ? t : '')].join(), height: height);
    merges.add('A$at:$last$at');
  }

  full(s.title, _sTitle, s.title.length > 55 && n < 10 ? 46 : 30);
  for (final l in s.lines) {
    full(l(values), _sLine, 24);
  }
  row('', height: 10);
  row([for (final (i, c) in s.cols.indexed) str('${_col(i)}${at + 1}', _sHead, c.$2)].join(), height: 34);
  final headRow = at, first = at + 1;

  final totals = <String, int>{};
  for (var r = 1; r <= count; r++) {
    final cells = StringBuffer();
    for (final (i, c) in s.cols.indexed) {
      final ref = '${_col(i)}${at + 1}';
      if (i == 0) {
        cells.write(num_(ref, _sNo, r));
        continue;
      }
      final t = get(s.rowKey(r, c.$1));
      final style = switch (c.$4) { FKind.date => _sDate, FKind.amount => _sAmount, _ => _sText };
      final number = t.isEmpty ? null : (c.$4 == FKind.amount ? _amount(t) : (c.$4 == FKind.date ? _date(t) : null));
      if (number != null && s.sums.contains(c.$1)) totals[c.$1] = (totals[c.$1] ?? 0) + (number * 100).round();
      cells.write(number != null ? num_(ref, style, number) : str(ref, style, t));
    }
    row(cells.toString(), height: 22);
  }

  if (s.sums.isNotEmpty) {
    final cells = StringBuffer();
    for (final (i, c) in s.cols.indexed) {
      final col = _col(i), ref = '$col${at + 1}';
      if (s.sums.contains(c.$1)) {
        // المجموع حتى السطر السابق للإجمالي، فيشمل أي سطر يضيفه المستخدم
        cells.write('<c r="$ref" s="$_sSum"><f>SUM($col$first:INDEX($col:$col,ROW()-1))</f><v>${(totals[c.$1] ?? 0) / 100}</v></c>');
      } else {
        cells.write(str(ref, _sLabel, i == 0 ? 'الإجمالي' : ''));
      }
    }
    row(cells.toString(), height: 26);
    if (s.totalFrom > 1) merges.add('A$at:${_col(s.totalFrom - 1)}$at');
  }

  final sum = s.cols.fold<double>(0, (a, c) => a + c.$3), page = def.landscape ? 132.0 : 92.0;
  final widths = [for (final (i, c) in s.cols.indexed) '<col min="${i + 1}" max="${i + 1}" width="${math.max(7.0, page * c.$3 / sum).toStringAsFixed(1)}" customWidth="1"/>'].join();
  final logo = emblem != null && formHasEmblem(def);
  final sheetName = s.name.replaceAll(RegExp(r'[\[\]:*?/\\]'), ' ');
  final sheetXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
      '<sheetPr><pageSetUpPr fitToPage="1"/></sheetPr>'
      '<sheetViews><sheetView workbookViewId="0" rightToLeft="1"/></sheetViews>'
      '<sheetFormatPr defaultRowHeight="20"/><cols>$widths</cols><sheetData>${rows.join()}</sheetData>'
      '<mergeCells count="${merges.length}">${[for (final m in merges) '<mergeCell ref="$m"/>'].join()}</mergeCells>'
      '<printOptions horizontalCentered="1"/>'
      '<pageMargins left="0.35" right="0.35" top="0.5" bottom="0.6" header="0.2" footer="0.3"/>'
      '<pageSetup paperSize="9" orientation="${def.landscape ? 'landscape' : 'portrait'}" fitToWidth="1" fitToHeight="0"/>'
      '<headerFooter><oddFooter>&amp;C&amp;P / &amp;N</oddFooter></headerFooter>'
      '${logo ? '<drawing r:id="rId1"/>' : ''}</worksheet>';

  const head = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>';
  const rel = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
  String rels(List<(String, String)> l) => '$head<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">${[for (final (i, r) in l.indexed) '<Relationship Id="rId${i + 1}" Type="$rel/${r.$1}" Target="${r.$2}"/>'].join()}</Relationships>';
  const ct = 'application/vnd.openxmlformats-officedocument';
  final files = <String, List<int>>{};
  void put(String name, String text) => files[name] = utf8.encode(text);
  put(
    '[Content_Types].xml',
    '$head<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Default Extension="png" ContentType="image/png"/>'
        '<Override PartName="/xl/workbook.xml" ContentType="$ct.spreadsheetml.sheet.main+xml"/>'
        '<Override PartName="/xl/worksheets/sheet1.xml" ContentType="$ct.spreadsheetml.worksheet+xml"/>'
        '<Override PartName="/xl/styles.xml" ContentType="$ct.spreadsheetml.styles+xml"/>'
        '${logo ? '<Override PartName="/xl/drawings/drawing1.xml" ContentType="$ct.drawing+xml"/>' : ''}</Types>',
  );
  put('_rels/.rels', rels([('officeDocument', 'xl/workbook.xml')]));
  put(
    'xl/workbook.xml',
    '$head<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="$rel">'
        '<bookViews><workbookView/></bookViews><sheets><sheet name="${_x(sheetName)}" sheetId="1" r:id="rId1"/></sheets>'
        // صف العناوين يتكرر أعلى كل صفحة مطبوعة
        '<definedNames><definedName name="_xlnm.Print_Titles" localSheetId="0">\'${_x(sheetName)}\'!\$$headRow:\$$headRow</definedName></definedNames>'
        '<calcPr fullCalcOnLoad="1"/></workbook>',
  );
  put('xl/_rels/workbook.xml.rels', rels([('worksheet', 'worksheets/sheet1.xml'), ('styles', 'styles.xml')]));
  put('xl/styles.xml', _styles);
  put('xl/worksheets/sheet1.xml', sheetXml);
  if (logo) {
    const emu = 640000;
    put('xl/worksheets/_rels/sheet1.xml.rels', rels([('drawing', '../drawings/drawing1.xml')]));
    put(
      'xl/drawings/drawing1.xml',
      '$head<xdr:wsDr xmlns:xdr="http://schemas.openxmlformats.org/drawingml/2006/spreadsheetDrawing" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="$rel">'
          '<xdr:oneCellAnchor><xdr:from><xdr:col>${n - 1}</xdr:col><xdr:colOff>0</xdr:colOff><xdr:row>0</xdr:row><xdr:rowOff>0</xdr:rowOff></xdr:from><xdr:ext cx="$emu" cy="$emu"/>'
          '<xdr:pic><xdr:nvPicPr><xdr:cNvPr id="1" name="emblem"/><xdr:cNvPicPr/></xdr:nvPicPr><xdr:blipFill><a:blip r:embed="rId1"/><a:stretch><a:fillRect/></a:stretch></xdr:blipFill>'
          '<xdr:spPr><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></xdr:spPr></xdr:pic><xdr:clientData/></xdr:oneCellAnchor></xdr:wsDr>',
    );
    put('xl/drawings/_rels/drawing1.xml.rels', rels([('image', '../media/emblem.png')]));
    files['xl/media/emblem.png'] = emblem;
  }
  final zip = Archive();
  for (final MapEntry(key: k, value: b) in files.entries) {
    zip.addFile(ArchiveFile(k, b.length, b));
  }
  return Uint8List.fromList(ZipEncoder().encode(zip)!);
}
