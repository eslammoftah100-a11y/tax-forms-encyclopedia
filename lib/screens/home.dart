import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../catalog.dart';
import '../data/store.dart';
import '../logic/search.dart';
import '../ui/look.dart';
import '../ui/widgets.dart';
import '../logic/my_parts.dart';
import 'form_page.dart';
import 'my_parts.dart';
import 'refund_checklist.dart';
import 'saved.dart';

List<CatalogItem> itemsOf(FormGroup g) => [
  for (final c in catalog)
    if (c.group == g) c,
];

class HomeTab extends StatefulWidget {
  const HomeTab({super.key, required this.openSaved, required this.query});
  final TextEditingController query; // عند الشاشة الأم: الرجوع يمسح البحث أولاً
  final VoidCallback openSaved;
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  TextEditingController get _q => widget.query;
  bool _all = false; // زر «الكل»: عرض مؤقت لكل الأقسام

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final recent = store.forms.where((f) => !f.isExample).take(3).toList();
    final parts = store.myParts, favs = store.favs;
    final mine = parts.isNotEmpty && !_all;
    final favItems = [
      for (final c in catalog)
        if (c.ready && favs.contains(c.def!.id)) c,
    ];
    return Column(
      children: [
        PageHead(kAppName, sub: catalogLine, back: false, tm: true),
        HeadBack(
          child: Mid(
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
              child: SearchBox(controller: _q, hint: 'ابحث برقم النموذج أو اسمه'),
            ),
          ),
        ),
        Expanded(
          child: ValueListenableBuilder(
            valueListenable: _q,
            builder: (context, q, _) {
              if (q.text.trim().isNotEmpty) return _Results(q.text);
              return Mid(
                ListView(
                  padding: const EdgeInsets.only(bottom: 20),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 11, 20, 9),
                      child: Row(
                        children: [
                          Icon(Icons.verified_outlined, size: 18, color: kGreenInk),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text('جميع النماذج تُطبع بنفس شكل النموذج الرسمي المعتمد.', style: tx(12, c: kGreenInk)),
                          ),
                        ],
                      ),
                    ),
                    if (favItems.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
                        child: Text('مفضلتي', style: tx(14.5, w: w6)),
                      ),
                      for (final c in favItems) CatalogRow(c),
                      const SizedBox(height: 12),
                    ],
                    MyPartsBar(
                      chosen: parts.isNotEmpty,
                      all: _all,
                      onAll: (v) => setState(() => _all = v),
                      onEdit: () => push(context, const MyPartsScreen()),
                    ),
                    for (final (i, g) in FormGroup.values.indexed)
                      if (!mine || itemsOf(g).any((c) => inMyParts(c, parts))) _GroupRow(i, g, mine: mine),
                    if (recent.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 12, 2),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text('آخر ما حفظته', style: tx(14.5, w: w6)),
                            ),
                            TextButton(
                              onPressed: widget.openSaved,
                              child: Text(
                                'الكل',
                                style: tx(13, w: w6, c: kBlue),
                              ),
                            ),
                          ],
                        ),
                      ),
                      for (final f in recent) SavedRow(f),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// سطر مجموعة بلسانها على الحافة. حين تكتمل كل النماذج يبقى اللسان الثالث وحده بالأخضر، كالتصميم المعتمد.
class _GroupRow extends StatelessWidget {
  const _GroupRow(this.i, this.g, {this.mine = false});
  final bool mine; // «أقسامي»: العدد من المختار وحده
  final int i;
  final FormGroup g;
  @override
  Widget build(BuildContext context) {
    final parts = context.watch<AppStore>().myParts;
    final items = [
          for (final c in itemsOf(g))
            if (!mine || inMyParts(c, parts)) c,
        ],
        ready = items.where((c) => c.ready).length, done = ready == items.length, full = allReady ? i == 2 : done;
    return InkWell(
      onTap: () => push(context, GroupScreen(g, mine: mine)),
      child: Container(
        decoration: BoxDecoration(
          color: kCard,
          border: Border(bottom: BorderSide(color: kLine)),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: full ? 58 : 46,
                margin: const EdgeInsets.symmetric(vertical: 7),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: full ? kGreenFill : kBlue,
                  borderRadius: const BorderRadiusDirectional.horizontal(end: Radius.circular(12)),
                ),
                child: Text(
                  '${i + 1}',
                  style: tx(21, w: w7, c: onFill(full ? kGreenFill : kBlue), h: 1),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 20, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(g.title, style: tx(16.5, w: w6)),
                            const SizedBox(height: 1),
                            Text(allReady ? g.about : (ready == 0 ? 'في نسخة قادمة' : (done ? 'كل نماذجها جاهزة' : 'جاهز منها $ready')), style: tx(12.2, c: done && !allReady ? kGreenInk : kMut)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${items.length}',
                            style: tx(18, w: w6, c: kBlue, h: 1.1),
                          ),
                          Text(items.length > 10 ? 'نموذجاً' : (items.length == 2 ? 'نموذجان' : 'نماذج'), style: tx(10.5, c: kMut)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CatalogRow extends StatelessWidget {
  const CatalogRow(this.c, {super.key, this.hit = ''});
  final CatalogItem c;
  final String hit;
  @override
  Widget build(BuildContext context) => RowTile(
    icon: c.ready ? Icons.description_outlined : Icons.schedule_rounded,
    title: titleOf(context.watch<AppStore>(), c),
    sub: c.ready ? noLabel(c) : '${noLabel(c)}، غير متاح بعد',
    hit: hit,
    dim: !c.ready,
    onTap: c.ready ? () => push(context, FormPage(c)) : () => toast(context, 'هذا النموذج سيُضاف في نسخة قادمة'),
    trailing: c.ready
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FavStar(c),
              Icon(Icons.chevron_right_rounded, color: kDots, size: 22),
            ],
          )
        : const SizedBox.shrink(),
  );
}

class _Results extends StatelessWidget {
  const _Results(this.q);
  final String q;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppStore>();
    final hits = [
      for (final c in catalog)
        if (matches('${c.no} ${titleOf(s, c)} ${c.group.title} ${c.topic} ${noLabel(c)}', q)) c,
    ]..sort((a, b) => (a.ready ? 0 : 1) - (b.ready ? 0 : 1));
    if (hits.isEmpty) return ListView(padding: EdgeInsets.zero, children: const [EmptyNote(Icons.search_off_rounded, 'لا يوجد نموذج بهذا الاسم', 'جرّب رقم النموذج، مثل «2 طعن»، أو كلمة من عنوانه.')]);
    return Mid(
      ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [for (final c in hits) CatalogRow(c, hit: q)],
      ),
    );
  }
}

/// عنوان موضوع داخل المجموعة، وعلى يساره عدد نماذجه.
class _TopicHead extends StatelessWidget {
  const _TopicHead(this.title, this.count);
  final String title;
  final int count;
  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Container(
      decoration: BoxDecoration(
        color: kSoft,
        border: BorderDirectional(start: BorderSide(color: kGreen, width: 5)),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(15, 9, 20, 9),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: tx(14.5, w: w6, c: kGreenInk)),
          ),
          Text('$count', style: tx(13, w: w6, c: kGreenInk)),
        ],
      ),
    ),
  );
}

class GroupScreen extends StatefulWidget {
  const GroupScreen(this.g, {super.key, this.mine = false});
  final FormGroup g;
  final bool mine; // من «أقسامي»: المختار من القسم وحده
  @override
  State<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends State<GroupScreen> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final g = widget.g, parts = context.watch<AppStore>().myParts;
    final filtered = widget.mine && !_all && !parts.contains(g.name) && itemsOf(g).any((c) => inMyParts(c, parts));
    final items = [
          for (final c in itemsOf(g))
            if (!filtered || inMyParts(c, parts)) c,
        ],
        ready = [
          for (final c in items)
            if (c.ready) c,
        ],
        later = [
          for (final c in items)
            if (!c.ready) c,
        ];
    return Scaffold(
      body: Column(
        children: [
          PageHead(g.title, sub: g.about),
          Expanded(
            child: Mid(
              ListView(
                padding: const EdgeInsets.only(bottom: 20),
                children: [
                  if (g == FormGroup.refund)
                    RowTile(icon: Icons.checklist_rounded, title: 'بيان المستندات المؤيدة لطلب الرد', sub: 'اختر سبب الرد وأشّر على الموجود واطبعه', onTap: () => push(context, const RefundChecklistScreen())),
                  if (filtered) RowTile(icon: Icons.unfold_more_rounded, title: 'عرض كل نماذج القسم', sub: 'المعروض الآن ما اخترته في «أقسامي» فقط', onTap: () => setState(() => _all = true)),
                  for (final (i, c) in ready.indexed) ...[
                    if (c.topic.isNotEmpty && (i == 0 || ready[i - 1].topic != c.topic)) _TopicHead(c.topic, ready.where((x) => x.topic == c.topic).length),
                    CatalogRow(c),
                  ],
                  if (later.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                      child: Text(
                        'في نسخة قادمة',
                        style: tx(13.5, w: w6, c: kMut),
                      ),
                    ),
                    for (final c in later) CatalogRow(c),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
