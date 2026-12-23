import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../catalog.dart';
import '../data/store.dart';
import '../logic/search.dart';
import '../ui/look.dart';
import '../ui/widgets.dart';
import 'form_page.dart';
import 'saved.dart';

List<CatalogItem> itemsOf(FormGroup g) => [
  for (final c in catalog)
    if (c.group == g) c,
];

/// «2 طعن» ← «نموذج 2 طعن». ما لا رقم له يُكتب كما هو.
String noLabel(CatalogItem c) => RegExp(r'^\d').hasMatch(c.no) ? 'نموذج ${c.no}' : c.no;

class HomeTab extends StatefulWidget {
  const HomeTab({super.key, required this.openSaved, this.active = true});
  final bool active;
  final VoidCallback openSaved;
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final _q = TextEditingController();
  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recent = context.watch<AppStore>().forms.take(3).toList();
    final ready = catalog.where((c) => c.ready).length;
    return Column(
      children: [
        PageHead(kAppName, sub: '$ready نموذجاً جاهزاً من ${catalog.length}، في خمس مجموعات', back: false, tm: true),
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
              // الرجوع أثناء البحث يمسح البحث أولاً: خطوة واحدة
              if (q.text.trim().isNotEmpty) return PopScope(canPop: !widget.active, onPopInvokedWithResult: (did, _) => did || !widget.active ? null : _q.clear(), child: _Results(q.text));
              return Mid(
                ListView(
                  padding: const EdgeInsets.only(bottom: 20),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 11, 20, 9),
                      child: Row(
                        children: [
                          const Icon(Icons.verified_outlined, size: 18, color: kGreenInk),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text('جميع النماذج تُطبع بنفس شكل النموذج الرسمي المعتمد.', style: tx(12, c: kGreenInk)),
                          ),
                        ],
                      ),
                    ),
                    for (final (i, g) in FormGroup.values.indexed) _GroupRow(i, g),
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

/// سطر مجموعة بلسانها على الحافة. الأخضر للمجموعة التي اكتملت نماذجها.
class _GroupRow extends StatelessWidget {
  const _GroupRow(this.i, this.g);
  final int i;
  final FormGroup g;
  @override
  Widget build(BuildContext context) {
    final items = itemsOf(g), ready = items.where((c) => c.ready).length, full = ready == items.length;
    return InkWell(
      onTap: () => push(context, GroupScreen(g)),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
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
                  color: full ? kGreen : kBlue,
                  borderRadius: const BorderRadiusDirectional.horizontal(end: Radius.circular(12)),
                ),
                child: Text(
                  '${i + 1}',
                  style: tx(21, w: w7, c: Colors.white, h: 1),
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
                            Text(ready == 0 ? 'في نسخة قادمة' : (full ? 'كل نماذجها جاهزة' : 'جاهز منها $ready'), style: tx(12.2, c: full ? kGreenInk : kMut)),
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
  const CatalogRow(this.c, {super.key});
  final CatalogItem c;
  @override
  Widget build(BuildContext context) => RowTile(
    icon: c.ready ? Icons.description_outlined : Icons.schedule_rounded,
    title: c.title,
    sub: c.ready ? noLabel(c) : '${noLabel(c)}، غير متاح بعد',
    dim: !c.ready,
    onTap: c.ready ? () => push(context, FormPage(c)) : () => toast(context, 'هذا النموذج سيُضاف في نسخة قادمة'),
    trailing: c.ready ? null : const SizedBox.shrink(),
  );
}

class _Results extends StatelessWidget {
  const _Results(this.q);
  final String q;
  @override
  Widget build(BuildContext context) {
    final hits = [
      for (final c in catalog)
        if (matches('${c.no} ${c.title} ${c.group.title} ${noLabel(c)}', q)) c,
    ]..sort((a, b) => (a.ready ? 0 : 1) - (b.ready ? 0 : 1));
    if (hits.isEmpty) return ListView(padding: EdgeInsets.zero, children: const [EmptyNote(Icons.search_off_rounded, 'لا يوجد نموذج بهذا الاسم', 'جرّب رقم النموذج، مثل «2 طعن»، أو كلمة من عنوانه.')]);
    return Mid(ListView(padding: const EdgeInsets.only(bottom: 20), children: [for (final c in hits) CatalogRow(c)]));
  }
}

class GroupScreen extends StatelessWidget {
  const GroupScreen(this.g, {super.key});
  final FormGroup g;
  @override
  Widget build(BuildContext context) {
    final items = itemsOf(g),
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
                  for (final c in ready) CatalogRow(c),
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
