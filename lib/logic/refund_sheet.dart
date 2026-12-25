/// ورقة «بيان المستندات» للطباعة: تُبنى من القائمة المختارة بمحرك النماذج نفسه (PDF وWord).
library;

import '../forms/forms.dart';

/// [rows]: كل بند وهل هو مؤشر عليه.
FormDef refundSheet(String reason, String kind, List<(String, bool)> rows) => FormDef(
  id: 'refund-checklist',
  title: 'بيان المستندات المؤيدة لطلب الرد',
  formNo: 'بيان المستندات',
  dense: true,
  crop: const [0, 0, 1240, 1754],
  pages: [
    [
      FFlow(60, x1: 1165, x2: 75, [
        const FBlock(text: 'بيان المستندات المؤيدة لطلب رد ضريبة القيمة المضافة', size: 30, bold: true, align: FAlign.center, before: 0),
        FBlock(text: reason, size: 23, bold: true, before: 18),
        FBlock(text: kind, size: 22, bold: true, before: 6),
        const FBlock(text: 'اسم المسجل: ..............................................   رقم التسجيل: ....................................', size: 21, before: 14),
        const FBlock(rule: true, size: 20, before: 8),
        for (final (i, (t, on)) in rows.indexed)
          for (final (j, line) in t.split('\n').indexed)
            FBlock(text: j == 0 ? '[ ${on ? '×' : '    '} ]  ${i + 1}. $line' : line, size: 20, justify: true, before: j == 0 ? 12 : 3, indent: j == 0 ? 0 : 60),
        const FBlock(rule: true, size: 20, before: 14),
        const FBlock(text: 'المصدر: دليل المستندات الداعمة لرد الضريبة على القيمة المضافة (الإصدار 1.3).', size: 17, before: 4),
      ]),
    ],
  ],
);
