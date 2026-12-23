import 'package:flutter_test/flutter_test.dart';
import 'package:tax_forms_encyclopedia/data/models.dart';
import 'package:tax_forms_encyclopedia/logic/saved_query.dart';

SavedForm f(String title, DateTime at, {String formId = 'x', String taxpayer = ''}) =>
    SavedForm(id: '$title$at', formId: formId, title: title, values: {'taxpayer': taxpayer}, createdAt: DateTime(2000), updatedAt: at);

void main() {
  List<int> days(SavedPeriod p, DateTime now, List<DateTime> at) => [
    for (final (i, d) in at.indexed)
      if (p.has(d, now)) i,
  ];

  test('حدود الفترات: يناير والشهر السابق ديسمبر من السنة الماضية', () {
    final now = DateTime(2027, 1, 3, 9);
    final at = [DateTime(2026, 11, 30, 23, 59, 59), DateTime(2026, 12), DateTime(2026, 12, 31, 23, 59, 59, 999), DateTime(2027), DateTime(2027, 1, 31, 23, 59), DateTime(2027, 2)];
    expect(days(const SavedPeriod(PeriodKind.lastMonth), now, at), [1, 2]);
    expect(days(const SavedPeriod(PeriodKind.thisMonth), now, at), [3, 4]);
    expect(days(const SavedPeriod.month(2026, 12), now, at), [1, 2]);
    expect(days(const SavedPeriod.month(2026, 11), now, at), [0]);
    expect(days(SavedPeriod.all, now, at), [0, 1, 2, 3, 4, 5]);
    expect(const SavedPeriod(PeriodKind.lastMonth).detail(now), 'ديسمبر 2026');
    expect(const SavedPeriod(PeriodKind.thisMonth).detail(now), 'يناير 2027');
    // آخر يوم في مارس: الشهر السابق فبراير كاملاً، لا ثلاثة أيام من مارس
    expect(days(const SavedPeriod(PeriodKind.lastMonth), DateTime(2028, 3, 31), [DateTime(2028, 1, 31), DateTime(2028, 2), DateTime(2028, 2, 29, 23), DateTime(2028, 3)]), [1, 2]);
  });

  test('آخر أسبوع: سبعة أيام منها اليوم، وعبر نهاية السنة', () {
    final now = DateTime(2027, 1, 3, 9);
    expect(days(const SavedPeriod(PeriodKind.week), now, [DateTime(2026, 12, 27, 23, 59), DateTime(2026, 12, 28), DateTime(2027, 1, 3, 23, 59), DateTime(2027, 1, 4)]), [1, 2]);
  });

  test('الترتيب: الأحدث والأقدم، والأبجدي بلا فرق بين الألفات ولا «ال» ومع الأرقام بقيمتها', () {
    final d = DateTime(2026, 12, 1);
    List<String> by(SavedSort s, List<SavedForm> l) => [for (final x in querySaved(l, sort: s, now: d)) x.title];
    final l = [f('ب', DateTime(2026, 5)), f('أ', DateTime(2026, 9)), f('ت', DateTime(2025, 9))];
    expect(by(SavedSort.newest, l), ['أ', 'ب', 'ت']);
    expect(by(SavedSort.oldest, l), ['ت', 'ب', 'أ']);
    expect(
      by(SavedSort.name, [
        for (final t in ['طلب تسوية', 'إخطار بميعاد', 'صحيفة طعن على نموذج 19 ض', 'آخر', 'المطالبة', 'اخطار بالحضور', 'صحيفة طعن على نموذج 8 عقاري', 'محضر', 'أمر حجز', 'الإعلان']) f(t, d),
      ]),
      ['آخر', 'اخطار بالحضور', 'إخطار بميعاد', 'الإعلان', 'أمر حجز', 'صحيفة طعن على نموذج 8 عقاري', 'صحيفة طعن على نموذج 19 ض', 'طلب تسوية', 'محضر', 'المطالبة'],
    );
    // الاسم نفسه: باسم الممول، ثم الأحدث
    final same = [f('أ', d, taxpayer: 'شركة ب'), f('أ', d, taxpayer: 'الشركة أ')];
    expect([for (final x in querySaved(same, sort: SavedSort.name, now: d)) x.taxpayer], ['الشركة أ', 'شركة ب']);
  });

  test('الفلاتر معاً: النموذج والفترة والترتيب', () {
    final now = DateTime(2027, 1, 15);
    final l = [f('أ1', DateTime(2026, 12, 5), formId: 'a'), f('ب', DateTime(2026, 12, 6), formId: 'b'), f('أ2', DateTime(2026, 12, 20), formId: 'a'), f('أ3', DateTime(2027, 1, 2), formId: 'a')];
    expect([for (final x in querySaved(l, formId: 'a', period: const SavedPeriod(PeriodKind.lastMonth), sort: SavedSort.oldest, now: now)) x.title], ['أ1', 'أ2']);
    expect(querySaved(l, formId: 'b', period: const SavedPeriod(PeriodKind.thisMonth), now: now), isEmpty);
  });
}
