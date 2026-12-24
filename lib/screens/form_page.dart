import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../catalog.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../forms/forms.dart';
import '../services/output.dart';
import '../ui/look.dart';
import '../ui/widgets.dart';
import 'fill.dart';
import 'law.dart';
import 'preview.dart';
import 'saved.dart';

/// تعريف النموذج للملء والطباعة. قانون إنهاء المنازعات رقمه وسنته مما حفظه المستخدم من صفحة الطلب.
FormDef defOf(AppStore s, FormDef d) => d.id == kDisputeId ? disputeForm(lawNo: s.lawNo, lawYear: s.lawYear) : d;

/// اسم النموذج في القوائم والعناوين: طلب إنهاء المنازعة برقم القانون الحالي.
String titleOf(AppStore s, CatalogItem c) => c.def?.id == kDisputeId ? 'طلب إنهاء منازعة ضريبية (القانون ${s.lawNo} لسنة ${s.lawYear})' : c.title;

CatalogItem? itemById(String id) => catalog.where((c) => c.def?.id == id).firstOrNull;

/// صفحة النموذج: صورته الفارغة، ثم الملء أو الطباعة فارغاً.
class FormPage extends StatelessWidget {
  const FormPage(this.item, {super.key});
  final CatalogItem item;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppStore>();
    final def = defOf(s, item.def!);
    final saved = [
      for (final f in s.forms)
        if (f.formId == def.id) f,
    ];
    return Scaffold(
      bottomNavigationBar: BottomBar([
        Expanded(
          child: MainBtn('املأ النموذج', icon: Icons.edit_outlined, onTap: () => startFill(context, def)),
        ),
      ]),
      body: Column(
        children: [
          PageHead(titleOf(s, item), sub: noLabel(item)),
          Expanded(
            child: Mid(
              ListView(
                padding: const EdgeInsets.only(bottom: 20),
                children: [
                  Container(
                    color: kWash,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Center(
                      child: FormThumb(def: def, values: const {}, width: 230, onTap: () => showPreview(context, def, const {}, def.title, blank: true)),
                    ),
                  ),
                  RowTile(icon: Icons.print_outlined, title: 'النموذج فارغاً', sub: 'عرض أو مشاركة أو طباعة بلا كتابة', onTap: () => showPreview(context, def, const {}, def.title, blank: true)),
                  if (def.id == kDisputeId) const LawRow(),
                  if (saved.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
                      child: Text('محفوظاتك من هذا النموذج', style: tx(14.5, w: w6)),
                    ),
                    for (final f in saved) SavedRow(f),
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

Future<void> startFill(BuildContext context, FormDef def, {SavedForm? edit}) => push(context, FillScreen(def: def, edit: edit));

/// صورة مصغرة للنموذج، تُرسم مرة عند ظهورها.
class FormThumb extends StatefulWidget {
  const FormThumb({super.key, required this.def, required this.values, required this.width, this.onTap});
  final FormDef def;
  final FValues values;
  final double width;
  final VoidCallback? onTap;
  @override
  State<FormThumb> createState() => _FormThumbState();
}

class _FormThumbState extends State<FormThumb> {
  ui.Image? _img;
  int _job = 0;

  @override
  void initState() {
    super.initState();
    _draw();
  }

  @override
  void didUpdateWidget(FormThumb o) {
    super.didUpdateWidget(o);
    if (!identical(o.values, widget.values) || o.def.formNo != widget.def.formNo) _draw();
  }

  Future<void> _draw() async {
    final job = ++_job;
    try {
      final imgs = await renderForm(widget.def, widget.values, await formStyle(), k: 1.4);
      for (final i in imgs.skip(1)) {
        i.dispose();
      }
      if (!mounted || job != _job) return imgs.first.dispose();
      final old = _img;
      setState(() => _img = imgs.first);
      old?.dispose();
    } catch (_) {
      // تبقى الورقة بيضاء، والمعاينة الكاملة تعرض السبب
    }
  }

  @override
  void dispose() {
    _img?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'صورة النموذج',
    button: true,
    child: GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: widget.width,
        height: widget.width * 1.4142,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: kLine),
          boxShadow: const [BoxShadow(color: Color(0x1A0C1F3D), blurRadius: 14, offset: Offset(0, 5))],
        ),
        child: _img == null ? null : RawImage(image: _img, fit: BoxFit.contain, filterQuality: FilterQuality.medium),
      ),
    ),
  );
}
