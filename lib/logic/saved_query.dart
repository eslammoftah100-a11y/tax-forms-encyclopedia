/// فلاتر «المحفوظات» وترتيبها (طلبه 2026-12-24 00:29): النموذج، والفترة، والترتيب، وتعمل معاً.
/// الفترة بتاريخ آخر حفظ على الجهاز، وهو التاريخ الظاهر تحت كل نموذج في القائمة.
library;

import '../data/models.dart';
import 'search.dart';

const kMonths = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];

String monthName(int year, int month) => '${kMonths[month - 1]} $year';

enum PeriodKind { all, week, thisMonth, lastMonth, month }

class SavedPeriod {
  const SavedPeriod(this.kind, [this.year = 0, this.month = 0]);
  const SavedPeriod.month(int year, int month) : this(PeriodKind.month, year, month);
  static const all = SavedPeriod(PeriodKind.all);
  final PeriodKind kind;
  final int year, month;
  bool get isAll => kind == PeriodKind.all;

  /// بداية الفترة ونهايتها (النهاية خارجها). فارغ = كل الفترات. «آخر أسبوع» سبعة أيام منها اليوم.
  (DateTime, DateTime)? range(DateTime now) => switch (kind) {
    PeriodKind.all => null,
    PeriodKind.week => (DateTime(now.year, now.month, now.day - 6), DateTime(now.year, now.month, now.day + 1)),
    PeriodKind.thisMonth => (DateTime(now.year, now.month), DateTime(now.year, now.month + 1)),
    PeriodKind.lastMonth => (DateTime(now.year, now.month - 1), DateTime(now.year, now.month)),
    PeriodKind.month => (DateTime(year, month), DateTime(year, month + 1)),
  };

  bool has(DateTime at, DateTime now) {
    final r = range(now);
    return r == null || !at.isBefore(r.$1) && at.isBefore(r.$2);
  }

  String get label => switch (kind) {
    PeriodKind.all => 'كل الفترات',
    PeriodKind.week => 'آخر أسبوع',
    PeriodKind.thisMonth => 'الشهر الحالي',
    PeriodKind.lastMonth => 'الشهر السابق',
    PeriodKind.month => monthName(year, month),
  };

  /// اسم الشهر بجانب «الشهر الحالي» و«الشهر السابق».
  String detail(DateTime now) {
    if (kind != PeriodKind.thisMonth && kind != PeriodKind.lastMonth) return '';
    final m = range(now)!.$1;
    return monthName(m.year, m.month);
  }

  @override
  bool operator ==(Object o) => o is SavedPeriod && o.kind == kind && o.year == year && o.month == month;
  @override
  int get hashCode => Object.hash(kind, year, month);
}

enum SavedSort {
  newest('الأحدث أولاً'),
  oldest('الأقدم أولاً'),
  name('أبجدي');

  const SavedSort(this.label);
  final String label;
}

/// مفتاح الترتيب الأبجدي: الألفات سواء، و«ال» التعريف لا تُحسب في أي كلمة، والأرقام بقيمتها (8 قبل 19).
String sortKey(String t) =>
    norm(t)
        .replaceAll(RegExp(r'[^\p{L}\p{N} ]', unicode: true), ' ')
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w.length > 3 && w.startsWith('ال') ? w.substring(2) : w)
        .map((w) => int.tryParse(w) != null ? w.padLeft(9, '0') : w)
        .join(' ');

/// [forms] بعد النوع والفترة والترتيب.
List<SavedForm> querySaved(List<SavedForm> forms, {String? formId, SavedPeriod period = SavedPeriod.all, SavedSort sort = SavedSort.newest, required DateTime now}) {
  final l = [
    for (final f in forms)
      if ((formId == null || f.formId == formId) && period.has(f.updatedAt, now)) f,
  ];
  int newest(SavedForm a, SavedForm b) => b.updatedAt.compareTo(a.updatedAt);
  switch (sort) {
    case SavedSort.newest:
      l.sort(newest);
    case SavedSort.oldest:
      l.sort((a, b) => newest(b, a));
    case SavedSort.name:
      final keys = {for (final f in l) f: (sortKey(f.title), sortKey(f.taxpayer))};
      l.sort((a, b) {
        final (ta, na) = keys[a]!;
        final (tb, nb) = keys[b]!;
        final t = ta.compareTo(tb);
        if (t != 0) return t;
        final n = na.compareTo(nb);
        return n != 0 ? n : newest(a, b);
      });
  }
  return l;
}
