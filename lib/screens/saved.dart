import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../ui/look.dart';
import '../ui/widgets.dart';
import 'form_page.dart';
import 'preview.dart';

class SavedRow extends StatelessWidget {
  const SavedRow(this.f, {super.key});
  final SavedForm f;
  @override
  Widget build(BuildContext context) =>
      RowTile(icon: Icons.task_outlined, title: f.title, sub: [if (f.taxpayer.isNotEmpty) f.taxpayer, dmy(f.updatedAt)].join('، '), onTap: () => push(context, SavedScreen(f.id)));
}

class SavedTab extends StatefulWidget {
  const SavedTab({super.key});
  @override
  State<SavedTab> createState() => _SavedTabState();
}

class _SavedTabState extends State<SavedTab> {
  final _q = TextEditingController();
  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppStore>();
    return Column(
      children: [
        PageHead('المحفوظات', sub: s.forms.isEmpty ? 'النماذج التي تحفظها على جهازك' : '${countOf(s.forms.length)} على جهازك فقط', back: false),
        if (s.forms.isNotEmpty)
          HeadBack(
            child: Mid(
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                child: SearchBox(controller: _q, hint: 'ابحث بالاسم أو رقم التسجيل'),
              ),
            ),
          ),
        Expanded(
          child: ValueListenableBuilder(
            valueListenable: _q,
            builder: (context, q, _) {
              if (s.forms.isEmpty)
                return ListView(
                  padding: EdgeInsets.zero,
                  children: const [EmptyNote(Icons.folder_open_rounded, 'لا توجد نماذج محفوظة', 'بعد ملء أي نموذج اضغط «حفظ على الجهاز»، وستجده هنا لتعدله أو تطبعه مرة أخرى.')],
                );
              final l = s.findForms(q.text);
              if (l.isEmpty) return ListView(padding: EdgeInsets.zero, children: const [EmptyNote(Icons.search_off_rounded, 'لا توجد نتائج', 'جرّب جزءاً آخر من الاسم أو الرقم.')]);
              return Mid(ListView.builder(padding: const EdgeInsets.only(bottom: 20), itemCount: l.length, itemBuilder: (_, i) => SavedRow(l[i])));
            },
          ),
        ),
      ],
    );
  }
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
