import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../catalog.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../logic/saved_query.dart';
import '../logic/search.dart';
import '../logic/session.dart';
import '../ui/look.dart';
import '../ui/widgets.dart';
import 'form_page.dart';
import 'preview.dart';

/// سطر نموذج محفوظ: اسمه، وتحته ما يميزه عن غيره: الممول والفترة وتاريخ آخر حفظ.
/// حذف نموذج محفوظ: رسالة تأكيد باسمه أولاً (طلبه 2026-12-24 00:38)، ثم إلى سلة المهملات. [then] قبل الحذف نفسه.
Future<void> deleteSaved(BuildContext context, SavedForm f, {VoidCallback? then}) async {
  final who = f.taxpayer.isEmpty ? '' : ' الخاص بـ«${f.taxpayer}»';
  if (!await confirm(context, 'حذف النموذج؟', 'سيُنقل «${f.label}»$who، المحفوظ في ${dmy(f.updatedAt)}، إلى سلة المهملات، ويمكنك استرجاعه خلال $kTrashDays يوماً.', 'حذف', danger: true)) return;
  if (!context.mounted) return;
  final s = context.read<AppStore>();
  final done = act(context, () => s.deleteForm(f.id), done: 'تم نقل النموذج إلى سلة المهملات', failed: 'لم يُحذف النموذج');
  then?.call();
  await done;
}

class SavedRow extends StatelessWidget {
  const SavedRow(this.f, {super.key, this.hit = '', this.canDelete = false});
  final SavedForm f;
  final bool canDelete;
  final String hit;
  @override
  Widget build(BuildContext context) => RowTile(
    icon: Icons.task_outlined,
    hit: hit,
    title: f.label,
    name: f.taxpayer,
    sub: [if (hit.trim().isNotEmpty && f.regNo.isNotEmpty) f.regNo, if (savedPeriod(f.values) case final p when p.isNotEmpty) 'الفترة $p', dmy(f.updatedAt)].join('، '),
    trailing: canDelete ? DeleteBtn('حذف النموذج', onTap: () => deleteSaved(context, f)) : null,
    onTap: () => push(context, SavedScreen(f.id)),
  );
}

enum FilterList { kind, period, sort }

/// فلاتر المحفوظات: النموذج ([kind] فارغ = «الكل») والفترة والترتيب، والقائمة المنسدلة المفتوحة منها.
class SavedFilter extends ChangeNotifier {
  SavedFilter({DateTime Function()? clock}) : now = clock ?? DateTime.now;
  final DateTime Function() now;
  CatalogItem? kind;
  SavedPeriod period = SavedPeriod.all;
  SavedSort sort = SavedSort.newest;
  FilterList? open;
  final kindQuery = TextEditingController();

  bool get active => kind != null || !period.isAll || sort != SavedSort.newest;

  void toggle(FilterList l) {
    open = open == l ? null : l;
    kindQuery.clear();
    notifyListeners();
  }

  void set(VoidCallback change) {
    change();
    open = null;
    kindQuery.clear();
    notifyListeners();
  }

  void reset() => set(() {
    kind = null;
    period = SavedPeriod.all;
    sort = SavedSort.newest;
  });

  void close() {
    if (open != null) toggle(open!);
  }

  /// خطوة رجوع واحدة: بحث القائمة، ثم القائمة، ثم البحث، ثم «الكل». false = لا شيء من ذلك.
  bool back(TextEditingController query) {
    if (open != null) {
      kindQuery.text.isNotEmpty ? kindQuery.clear() : close();
    } else if (query.text.isNotEmpty) {
      query.clear();
    } else if (active) {
      reset();
    } else {
      return false;
    }
    return true;
  }

  @override
  void dispose() {
    kindQuery.dispose();
    super.dispose();
  }
}

/// المحفوظات: «الكل» كما هي، وفوقها ثلاث قوائم منسدلة تعمل معاً: النموذج والفترة والترتيب
/// (طلباه 2026-12-24 00:27 و00:29، بدلاً من التنقل بين الأنواع بالسحب).
class SavedTab extends StatelessWidget {
  const SavedTab({super.key, required this.query, required this.filter});
  final TextEditingController query;
  final SavedFilter filter;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppStore>();
    if (s.forms.isEmpty) {
      return Column(
        children: [
          const PageHead('المحفوظات', sub: 'النماذج التي تحفظها على جهازك', back: false),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: const [EmptyNote(Icons.folder_open_rounded, 'لا توجد نماذج محفوظة', 'بعد ملء أي نموذج اضغط «حفظ على الجهاز»، وستجده هنا لتعدله أو تطبعه مرة أخرى.')],
            ),
          ),
        ],
      );
    }
    return ListenableBuilder(
      listenable: filter,
      builder: (context, _) {
        final open = filter.open, kinds = open == FilterList.kind;
        return Column(
          children: [
            PageHead('المحفوظات', sub: '${countOf(s.forms.length)} على جهازك فقط', back: false),
            HeadBack(
              child: Mid(
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Column(
                    children: [
                      SearchBox(key: ValueKey(kinds), controller: kinds ? filter.kindQuery : query, hint: kinds ? 'ابحث برقم النموذج أو اسمه' : 'ابحث بالاسم أو رقم التسجيل'),
                      const SizedBox(height: 9),
                      _FilterRow(filter),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position: a.drive(Tween(begin: const Offset(0, -0.03), end: Offset.zero)),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(open),
                  child: switch (open) {
                    FilterList.kind => _KindList(filter, s.forms),
                    FilterList.period => _PeriodList(filter, s.forms),
                    FilterList.sort => _SortList(filter),
                    null => _Found(s, query, filter),
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// القوائم الثلاث في سطر واحد. مع الخط الكبير على شاشة ضيقة تنزل لسطر ثانٍ بدل أن تُقص.
class _FilterRow extends StatelessWidget {
  const _FilterRow(this.f);
  final SavedFilter f;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(10) / 10, wrap = box.maxWidth / scale < 262;
      final l = [
        _chip(context, FilterList.kind, 'النموذج', f.kind?.no ?? 'كل النماذج', f.kind != null, wrap),
        _chip(context, FilterList.period, 'الفترة', f.period.label, !f.period.isAll, wrap),
        _chip(context, FilterList.sort, 'الترتيب', f.sort.label, f.sort != SavedSort.newest, wrap),
      ];
      if (wrap) {
        return SizedBox(
          width: double.infinity,
          child: Wrap(spacing: 7, runSpacing: 7, children: l),
        );
      }
      return Row(
        children: [
          for (final (i, w) in l.indexed) ...[if (i > 0) const SizedBox(width: 7), Expanded(child: w)],
        ],
      );
    },
  );

  Widget _chip(BuildContext context, FilterList id, String name, String value, bool on, bool wrap) {
    final open = f.open == id, mark = on || open;
    final text = Text(
      value,
      style: tx(12.6, w: mark ? w6 : FontWeight.w400, c: on ? kGreenInk : kInk),
      maxLines: 1,
      softWrap: false,
    );
    return Semantics(
      button: true,
      expanded: open,
      label: name,
      child: Material(
        color: on ? kSoft : Look.of(context).search,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(11),
          side: BorderSide(color: mark ? kGreen : kLine, width: mark ? 1.5 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            FocusScope.of(context).unfocus();
            f.toggle(id);
          },
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(10, 9, 4, 9),
            child: Row(
              mainAxisSize: wrap ? MainAxisSize.min : MainAxisSize.max,
              children: [
                if (wrap)
                  text
                else
                  Expanded(
                    child: FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: text),
                  ),
                AnimatedRotation(
                  turns: open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: on ? kGreenInk : kMut),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// النتيجة: القائمة، وفوقها عند أي اختيار العدد وما اختير كاملاً وزر واحد يرجع كل شيء إلى «الكل».
class _Found extends StatelessWidget {
  const _Found(this.s, this.query, this.f);
  final AppStore s;
  final TextEditingController query;
  final SavedFilter f;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: query,
    builder: (context, q, _) {
      final now = f.now(), detail = f.period.detail(now), c = f.kind;
      final l = querySaved(s.findForms(q.text), formId: c?.def?.id, period: f.period, sort: f.sort, now: now);
      return Column(
        children: [
          if (f.active)
            Container(
              color: kWash,
              child: Mid(
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 2, 8, 7),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              countOf(l.length),
                              style: tx(14, w: w6, c: kGreenInk),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              query.clear();
                              f.reset();
                            },
                            style: TextButton.styleFrom(minimumSize: const Size(64, 40), padding: const EdgeInsets.symmetric(horizontal: 12)),
                            child: Text(
                              'عرض الكل',
                              style: tx(13, w: w6, c: kBlue),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 12, bottom: 2),
                        child: Text(
                          [
                            if (c != null) '${titleOf(context.read<AppStore>(), c)} (${c.no})',
                            if (!f.period.isAll) detail.isEmpty ? f.period.label : '${f.period.label} ($detail)',
                            if (f.sort != SavedSort.newest) f.sort.label,
                          ].join('، '),
                          style: tx(12.3, c: kMut, h: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(child: _SavedList(l, q.text, filtered: f.active)),
        ],
      );
    },
  );
}

/// قائمة النموذج: «كل النماذج»، ثم ما له محفوظات بعدده (في الفترة المختارة)، ثم الباقي في المجموعات.
class _KindList extends StatelessWidget {
  const _KindList(this.filter, this.forms);
  final SavedFilter filter;
  final List<SavedForm> forms;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: filter.kindQuery,
    builder: (context, v, _) {
      final s = context.read<AppStore>(), q = v.text.trim(), now = filter.now(), n = <String, int>{};
      final inPeriod = querySaved(forms, period: filter.period, now: now);
      for (final f in inPeriod) {
        n[f.formId] = (n[f.formId] ?? 0) + 1;
      }
      int count(CatalogItem c) => n[c.def!.id] ?? 0;
      final all = [
        for (final c in catalog)
          if (c.ready && (q.isEmpty || matches('${c.no} ${titleOf(s, c)} ${c.group.title} ${c.topic} ${noLabel(c)}', q))) c,
      ];
      final used = all.where((c) => count(c) > 0).toList();
      Widget row(CatalogItem? c, int n) =>
          _PickRow(c == null ? 'كل النماذج' : titleOf(s, c), sub: c == null ? '' : noLabel(c), hit: q, count: n, bold: c == null, on: filter.kind == c, onTap: () => filter.set(() => filter.kind = c));
      return _PickList([
        if (q.isEmpty) row(null, inPeriod.length),
        if (used.isNotEmpty) _KindHead(filter.period.isAll ? 'لها محفوظات عندك' : 'لها محفوظات في الفترة المختارة'),
        for (final c in used) row(c, count(c)),
        for (final g in FormGroup.values)
          if (all.where((c) => c.group == g && count(c) == 0).toList() case final l when l.isNotEmpty) ...[_KindHead(g.title), for (final c in l) row(c, 0)],
        if (all.isEmpty) const EmptyNote(Icons.search_off_rounded, 'لا يوجد نموذج بهذا الاسم', 'جرّب رقم النموذج، مثل «2 طعن»، أو كلمة من عنوانه.'),
      ]);
    },
  );
}

/// قائمة الفترة: فترات جاهزة، ثم شهر معين بالسنة والشهر.
class _PeriodList extends StatefulWidget {
  const _PeriodList(this.filter, this.forms);
  final SavedFilter filter;
  final List<SavedForm> forms;
  @override
  State<_PeriodList> createState() => _PeriodListState();
}

class _PeriodListState extends State<_PeriodList> {
  SavedFilter get f => widget.filter;
  late final DateTime _now = f.now();
  late int _year = f.period.kind == PeriodKind.month ? f.period.year : _now.year;

  /// أقدم سنة تُعرض: سنة أقدم محفوظ، وخمس سنوات للخلف على الأقل.
  late final int _from = [_now.year - 5, for (final x in widget.forms) x.updatedAt.year].reduce((a, b) => a < b ? a : b);

  int _count(SavedPeriod p) => querySaved(widget.forms, formId: f.kind?.def?.id, period: p, now: _now).length;
  void _pick(SavedPeriod p) => f.set(() => f.period = p);

  @override
  Widget build(BuildContext context) => _PickList([
    for (final k in PeriodKind.values)
      if (SavedPeriod(k) case final p when k != PeriodKind.month) _PickRow(p.label, sub: p.detail(_now), count: _count(p), bold: p.isAll, on: f.period == p, onTap: () => _pick(p)),
    const _KindHead('شهر معين'),
    Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(onPressed: _year > _from ? () => setState(() => _year--) : null, icon: const Icon(Icons.chevron_left_rounded), color: kBlue, tooltip: 'السنة السابقة'),
          SizedBox(
            width: 92,
            child: Text(
              '$_year',
              textAlign: TextAlign.center,
              style: tx(18, w: w7, c: kBlue),
            ),
          ),
          IconButton(onPressed: _year < _now.year ? () => setState(() => _year++) : null, icon: const Icon(Icons.chevron_right_rounded), color: kBlue, tooltip: 'السنة التالية'),
        ],
      ),
    ),
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          for (var r = 0; r < 4; r++)
            Row(
              children: [
                for (var m = r * 3 + 1; m <= r * 3 + 3; m++)
                  Expanded(
                    child: Padding(padding: const EdgeInsets.all(4), child: _month(m)),
                  ),
              ],
            ),
        ],
      ),
    ),
  ]);

  Widget _month(int m) {
    final p = SavedPeriod.month(_year, m), on = f.period == p, n = _count(p);
    final future = DateTime(_year, m).isAfter(_now);
    return Semantics(
      selected: on,
      button: true,
      child: Material(
        color: on ? kSoft : kWash,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: on ? kGreen : kLine, width: on ? 1.5 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: future ? null : () => _pick(p),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // ارتفاع سطرين دائماً، فتتساوى الشهور والشهر بلا محفوظات اسمه في المنتصف
                ExcludeSemantics(child: Text(' \n ', style: tx(12.6))),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OneLine(kMonths[m - 1], tx(13.5, w: n > 0 ? w6 : FontWeight.w400, c: future ? kDots : (on ? kGreenInk : kInk))),
                    if (n > 0) OneLine(countOf(n), tx(11, c: kGreenInk)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SortList extends StatelessWidget {
  const _SortList(this.f);
  final SavedFilter f;
  @override
  Widget build(BuildContext context) =>
      _PickList([for (final x in SavedSort.values) _PickRow(x.label, sub: x == SavedSort.name ? 'حسب اسم النموذج' : 'حسب تاريخ الحفظ', on: f.sort == x, onTap: () => f.set(() => f.sort = x))]);
}

/// جسم القائمة المنسدلة.
class _PickList extends StatelessWidget {
  const _PickList(this.rows);
  final List<Widget> rows;
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: kCard,
    child: Mid(ListView.builder(padding: const EdgeInsets.only(bottom: 20), itemCount: rows.length, itemBuilder: (_, i) => rows[i])),
  );
}

class _PickRow extends StatelessWidget {
  const _PickRow(this.title, {this.sub = '', this.hit = '', this.count = 0, this.bold = false, required this.on, required this.onTap});
  final String title, sub, hit;
  final int count;
  final bool bold, on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: on,
    button: true,
    child: InkWell(
      onTap: () {
        FocusScope.of(context).unfocus();
        onTap();
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 50),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: on ? kGreen.withValues(alpha: 0.10) : null,
          border: Border(bottom: BorderSide(color: kLine)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HitText(title, hit, tx(14, w: on || bold ? w6 : FontWeight.w400, h: 1.45)),
                  if (sub.isNotEmpty) HitText(sub, hit, tx(12, c: kMut)),
                ],
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 10),
              Container(
                constraints: const BoxConstraints(minWidth: 30),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                decoration: BoxDecoration(color: kBlue, borderRadius: BorderRadius.circular(20)),
                child: Text(
                  '$count',
                  textAlign: TextAlign.center,
                  style: tx(12.5, w: w6, c: onFill(kBlue)),
                ),
              ),
            ],
            if (on)
              Padding(
                padding: EdgeInsetsDirectional.only(start: 10),
                child: Icon(Icons.check_rounded, size: 21, color: kGreenInk),
              ),
          ],
        ),
      ),
    ),
  );
}

class _KindHead extends StatelessWidget {
  const _KindHead(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: kWash,
    padding: const EdgeInsets.fromLTRB(20, 9, 20, 7),
    child: Text(
      title,
      style: tx(12.8, w: w6, c: kBlue),
    ),
  );
}

class _SavedList extends StatelessWidget {
  const _SavedList(this.l, this.hit, {this.filtered = false});
  final bool filtered;
  final List<SavedForm> l;
  final String hit;
  @override
  Widget build(BuildContext context) => l.isEmpty
      ? ListView(
          padding: EdgeInsets.zero,
          children: [
            filtered && hit.trim().isEmpty
                ? const EmptyNote(Icons.folder_open_rounded, 'لا توجد نماذج محفوظة بهذا الاختيار', 'غيّر النموذج أو الفترة، أو اضغط «عرض الكل».')
                : const EmptyNote(Icons.search_off_rounded, 'لا توجد نتائج', 'جرّب جزءاً آخر من الاسم أو الرقم.'),
          ],
        )
      : Mid(
          ListView.builder(
            padding: const EdgeInsets.only(bottom: 20),
            itemCount: l.length,
            itemBuilder: (_, i) => SavedRow(l[i], key: ValueKey(l[i].id), hit: hit, canDelete: true),
          ),
        );
}

/// نموذج محفوظ: صورته، ثم التعديل والإخراج والحذف.
class SavedScreen extends StatelessWidget {
  const SavedScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppStore>();
    final f = s.forms.where((x) => x.id == id).firstOrNull;
    final item = f == null ? null : itemById(f.formId);
    if (f == null || item == null) {
      return const Scaffold(body: Column(children: [PageHead('المحفوظات'), EmptyNote(Icons.description_outlined, 'هذا النموذج لم يعد محفوظاً', 'ارجع إلى المحفوظات لاختيار غيره.')]));
    }
    final def = defOf(s, item.def!);

    return Scaffold(
      bottomNavigationBar: BottomBar([
        Expanded(
          child: MainBtn(
            'تعديل',
            icon: Icons.edit_outlined,
            outline: true,
            onTap: () => startFill(context, def, edit: f),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: MainBtn('عرض ومشاركة وطباعة', icon: Icons.ios_share_rounded, onTap: () => showPreview(context, def, f.values, f.label)),
        ),
      ]),
      body: Column(
        children: [
          PageHead(
            f.label,
            sub: f.taxpayer,
            actions: [
              DeleteBtn(
                'حذف النموذج',
                color: Look.of(context).headInk,
                onTap: () => deleteSaved(context, f, then: Navigator.of(context).pop),
              ),
            ],
          ),
          Expanded(
            child: Mid(
              ListView(
                padding: const EdgeInsets.only(bottom: 20),
                children: [
                  Container(
                    color: kWash,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Center(
                      child: FormThumb(def: def, values: f.values, width: 270, onTap: () => showPreview(context, def, f.values, f.label)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: Text([if (savedPeriod(f.values) case final p when p.isNotEmpty) 'الفترة $p', f.isExample ? 'مثال ببيانات وهمية، عدّله أو احذفه' : 'آخر حفظ ${dmy(f.updatedAt)}'].join('، '), style: tx(13, c: kMut)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
