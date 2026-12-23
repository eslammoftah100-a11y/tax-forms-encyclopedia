import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../catalog.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../logic/session.dart';
import '../ui/look.dart';
import '../ui/widgets.dart';
import 'form_page.dart';
import 'preview.dart';

/// سطر نموذج محفوظ: اسمه، وتحته ما يميزه عن غيره: الممول والفترة وتاريخ آخر حفظ.
class SavedRow extends StatelessWidget {
  const SavedRow(this.f, {super.key});
  final SavedForm f;
  @override
  Widget build(BuildContext context) => RowTile(
    icon: Icons.task_outlined,
    title: f.title,
    name: f.taxpayer,
    sub: [if (savedPeriod(f.values) case final p when p.isNotEmpty) 'الفترة $p', dmy(f.updatedAt)].join('، '),
    onTap: () => push(context, SavedScreen(f.id)),
  );
}

/// المحفوظات: تبويب «الكل» ثم تبويب لكل نوع محفوظ، والتنقل بينها بالضغط أو بالسحب يميناً ويساراً.
class SavedTab extends StatefulWidget {
  const SavedTab({super.key});
  @override
  State<SavedTab> createState() => _SavedTabState();
}

class _SavedTabState extends State<SavedTab> with TickerProviderStateMixin {
  final _q = TextEditingController();
  TabController? _tabs;
  List<CatalogItem> _kinds = const [];

  @override
  void dispose() {
    _tabs?.dispose();
    _q.dispose();
    super.dispose();
  }

  /// أنواع النماذج المحفوظة بترتيب الموسوعة. يبقى التبويب المفتوح مفتوحاً إن بقي نوعه.
  void _syncTabs(AppStore s) {
    final ids = {for (final f in s.forms) f.formId};
    final kinds = [
      for (final c in catalog)
        if (ids.contains(c.def?.id)) c,
    ];
    if (_tabs != null && listEquals(kinds, _kinds)) return;
    final old = _tabs, at = old == null || old.index == 0 ? null : _kinds[old.index - 1];
    _kinds = kinds;
    _tabs = TabController(length: kinds.length + 1, vsync: this, initialIndex: at == null ? 0 : kinds.indexOf(at) + 1);
    if (old != null) WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppStore>(), look = Look.of(context);
    _syncTabs(s);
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
    return Column(
      children: [
        PageHead('المحفوظات', sub: '${countOf(s.forms.length)} على جهازك فقط', back: false),
        HeadBack(
          child: Mid(
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                  child: SearchBox(controller: _q, hint: 'ابحث بالاسم أو رقم التسجيل'),
                ),
                if (_kinds.length > 1)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TabBar(
                      controller: _tabs,
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      labelPadding: const EdgeInsets.symmetric(horizontal: 11),
                      dividerHeight: 0,
                      indicatorColor: kGreen,
                      indicatorWeight: 3,
                      labelColor: look.headInk,
                      unselectedLabelColor: look.headMut,
                      labelStyle: tx(13, w: w6),
                      unselectedLabelStyle: tx(13),
                      tabs: [
                        const Tab(text: 'الكل', height: 42),
                        for (final c in _kinds) Tab(text: c.no, height: 42),
                      ],
                    ),
                  )
                else
                  const SizedBox(height: 4),
              ],
            ),
          ),
        ),
        Expanded(
          child: ValueListenableBuilder(
            valueListenable: _q,
            builder: (context, q, _) {
              final l = s.findForms(q.text);
              return TabBarView(
                controller: _tabs,
                children: [
                  _SavedList(l),
                  for (final c in _kinds)
                    _SavedList([
                      for (final f in l)
                        if (f.formId == c.def!.id) f,
                    ]),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SavedList extends StatelessWidget {
  const _SavedList(this.l);
  final List<SavedForm> l;
  @override
  Widget build(BuildContext context) => l.isEmpty
      ? ListView(padding: EdgeInsets.zero, children: const [EmptyNote(Icons.search_off_rounded, 'لا توجد نتائج', 'جرّب جزءاً آخر من الاسم أو الرقم.')])
      : Mid(ListView.builder(padding: const EdgeInsets.only(bottom: 20), itemCount: l.length, itemBuilder: (_, i) => SavedRow(l[i])));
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
          child: MainBtn('عرض ومشاركة وطباعة', icon: Icons.ios_share_rounded, onTap: () => showPreview(context, def, f.values, f.title)),
        ),
      ]),
      body: Column(
        children: [
          PageHead(f.title, sub: f.taxpayer),
          Expanded(
            child: Mid(
              ListView(
                padding: const EdgeInsets.only(bottom: 20),
                children: [
                  Container(
                    color: kWash,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Center(
                      child: FormThumb(def: def, values: f.values, width: 230, onTap: () => showPreview(context, def, f.values, f.title)),
                    ),
                  ),
                  RowTile(
                    icon: Icons.edit_outlined,
                    title: 'تعديل البيانات',
                    sub: 'آخر حفظ ${dmy(f.updatedAt)}',
                    onTap: () => startFill(context, def, edit: f),
                  ),
                  RowTile(
                    icon: Icons.delete_outline_rounded,
                    iconColor: kRed,
                    title: 'حذف من المحفوظات',
                    onTap: () async {
                      if (!await confirm(context, 'حذف النموذج؟', 'سيُحذف «${f.title}»${f.taxpayer.isEmpty ? '' : ' الخاص بـ«${f.taxpayer}»'} من جهازك نهائياً.', 'حذف', danger: true)) return;
                      if (!context.mounted) return;
                      Navigator.of(context).pop();
                      await s.deleteForm(f.id);
                    },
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
