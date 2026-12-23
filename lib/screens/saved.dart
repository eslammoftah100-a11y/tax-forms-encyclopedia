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
  const SavedRow(this.f, {super.key, this.hit = ''});
  final SavedForm f;
  final String hit;
  @override
  Widget build(BuildContext context) => RowTile(
    icon: Icons.task_outlined,
    hit: hit,
    title: f.title,
    name: f.taxpayer,
    sub: [if (hit.trim().isNotEmpty && f.regNo.isNotEmpty) f.regNo, if (savedPeriod(f.values) case final p when p.isNotEmpty) 'الفترة $p', dmy(f.updatedAt)].join('، '),
    onTap: () => push(context, SavedScreen(f.id)),
  );
}

/// المحفوظات: تبويب «الكل» ثم تبويب لكل نوع محفوظ، والتنقل بينها بالضغط أو بالسحب يميناً ويساراً.
class SavedTab extends StatefulWidget {
  const SavedTab({super.key, required this.query});
  final TextEditingController query;
  @override
  State<SavedTab> createState() => _SavedTabState();
}

class _SavedTabState extends State<SavedTab> with TickerProviderStateMixin {
  TextEditingController get _q => widget.query;
  TabController? _tabs;
  List<CatalogItem> _kinds = const [];

  @override
  void dispose() {
    _tabs?.dispose();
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
                  _SavedList(l, q.text),
                  for (final c in _kinds)
                    _SavedList([
                      for (final f in l)
                        if (f.formId == c.def!.id) f,
                    ], q.text),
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
  const _SavedList(this.l, this.hit);
  final List<SavedForm> l;
  final String hit;
  @override
  Widget build(BuildContext context) => l.isEmpty
      ? ListView(padding: EdgeInsets.zero, children: const [EmptyNote(Icons.search_off_rounded, 'لا توجد نتائج', 'جرّب جزءاً آخر من الاسم أو الرقم.')])
      : Mid(
          ListView.builder(
            padding: const EdgeInsets.only(bottom: 20),
            itemCount: l.length,
            itemBuilder: (_, i) => SavedRow(l[i], hit: hit),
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
    Future<void> delete() async {
      if (!await confirm(context, 'حذف النموذج؟', 'سيُنقل «${f.title}»${f.taxpayer.isEmpty ? '' : ' الخاص بـ«${f.taxpayer}»'} إلى سلة المهملات، ويمكنك استرجاعه خلال 30 يوماً.', 'حذف', danger: true))
        return;
      if (!context.mounted) return;
      final nav = Navigator.of(context);
      toast(context, 'تم نقل النموذج إلى سلة المهملات');
      nav.pop();
      await s.deleteForm(f.id);
    }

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
          child: MainBtn('عرض ومشاركة وطباعة', icon: Icons.ios_share_rounded, onTap: () => showPreview(context, def, f.values, f.title)),
        ),
      ]),
      body: Column(
        children: [
          PageHead(
            f.title,
            sub: f.taxpayer,
            actions: [
              OptionsBtn([(Icons.delete_outline_rounded, 'حذف من المحفوظات', true, delete)]),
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
                      child: FormThumb(def: def, values: f.values, width: 270, onTap: () => showPreview(context, def, f.values, f.title)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: Text([if (savedPeriod(f.values) case final p when p.isNotEmpty) 'الفترة $p', 'آخر حفظ ${dmy(f.updatedAt)}'].join('، '), style: tx(13, c: kMut)),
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
