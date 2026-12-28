import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../forms/eta/dispute_committee.dart';
import '../forms/forms.dart';
import '../logic/session.dart';
import '../services/output.dart';
import '../ui/look.dart';
import '../ui/widgets.dart';

/// إخطار إنهاء المنازعة (نموذج 5) يُرسل لثلاث جهات: قبل الحفظ أو الإرسال يُعرض المختار، ويُنبَّه لما تُرك منها.
Future<bool> confirmRecipients(BuildContext context, FormDef def, FValues values, String action) async {
  if (def.id != kDispute5Id) return true;
  final on = dispute5Recipients(values), off = [for (final r in kRecipients) if (!on.contains(r)) r];
  final text = [
    on.isEmpty ? 'لم تختر أي جهة، فستخرج نسخة واحدة.' : 'الجهات المختارة (نسخة لكل جهة):\n${on.map((r) => '• $r').join('\n')}',
    off.isEmpty ? 'الجهات الثلاث مختارة.' : 'تنبيه: لم تختر:\n${off.map((r) => '• $r').join('\n')}',
  ].join('\n\n');
  return confirm(context, 'الجهات المخاطَبة', text, action);
}

/// معاينة نموذج: صفحاته المرسومة تظهر مباشرة، وPDF وWord يُبنيان عند طلبهما فقط.
Future<void> showPreview(BuildContext context, FormDef def, FValues values, String title, {bool blank = false}) async {
  try {
    final pages = await busy(context, 'جارٍ تجهيز النموذج…', () async => renderFormChecked(def, values, await formStyle()));
    if (pages == null) return;
    if (!context.mounted) return pages.dispose();
    await push(context, PreviewScreen(def: def, values: values, pages: pages, name: blank ? '$title - فارغ' : formFileName(title, values)));
  } catch (e) {
    if (context.mounted) toast(context, e is FormRenderException ? '$e' : 'تعذر تجهيز النموذج. حاول مرة أخرى.');
  }
}

class PreviewScreen extends StatefulWidget {
  const PreviewScreen({super.key, required this.def, required this.values, required this.pages, required this.name});
  final FormDef def;
  final FValues values;
  final FormPages pages;
  final String name;
  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  int _i = 0;
  Future<Uint8List>? _pdf;
  Future<Uint8List> _pdfBytes() => _pdf ??= formPdfFromPages(widget.pages, widget.name);

  /// يبني الملف مع مؤشر انتظار، ثم يسلّمه ([then]) بعد اختفاء المؤشر.
  Future<void> _do(String msg, Future<Uint8List> Function() build, Future<bool> Function(Uint8List) then, String done) async {
    if (!await confirmRecipients(context, widget.def, widget.values, 'متابعة') || !mounted) return;
    try {
      final b = await busy(context, msg, build);
      if (b != null && await then(b) && mounted) toast(context, done);
    } catch (_) {
      _pdf = null;
      if (mounted) toast(context, 'لم يكتمل تجهيز الملف أو تسليمه. تأكد من وجود مساحة على الجهاز وحاول مرة أخرى.');
    }
  }

  Future<Uint8List> _docx() => formWord(widget.def, widget.values);

  void _word() => _office('Word', 'docx', 'في تطبيق Word أو ما يفتحه على جهازك', _docx);

  void _excel() => _office('Excel', 'xlsx', 'في تطبيق Excel أو ما يفتحه على جهازك', () => formExcel(widget.def, widget.values));

  void _office(String kind, String ext, String openSub, Future<Uint8List> Function() build) => sheet<void>(
    context,
    'ملف $kind',
    (c) => Column(
      children: [
        RowTile(
          icon: Icons.open_in_new_rounded,
          title: 'فتح للتعديل',
          sub: openSub,
          onTap: () {
            Navigator.pop(c);
            _do('جارٍ تجهيز $kind…', build, (b) async {
              final ok = await openBytes('${widget.name}.$ext', b);
              if (!ok && mounted) toast(context, 'لا يوجد على الجهاز تطبيق يفتح ملفات $kind. شاركه بدلاً من ذلك.');
              return ok;
            }, 'تم فتح ملف $kind');
          },
        ),
        RowTile(
          icon: Icons.ios_share_rounded,
          title: 'مشاركة',
          sub: 'واتساب أو البريد أو حفظ في الملفات',
          onTap: () {
            Navigator.pop(c);
            _do('جارٍ تجهيز $kind…', build, (b) => shareBytes('${widget.name}.$ext', b), 'تم تسليم ملف $kind للتطبيق الذي اخترته');
          },
        ),
      ],
    ),
  );

  @override
  void dispose() {
    widget.pages.dispose();
    super.dispose();
  }

  Widget _share() => MainBtn('مشاركة PDF', icon: Icons.ios_share_rounded, onTap: () => _do('جارٍ تجهيز PDF…', _pdfBytes, (b) => shareBytes('${widget.name}.pdf', b), 'تم تسليم ملف PDF للتطبيق الذي اخترته'));

  Widget _print() => MainBtn('طباعة', outline: true, onTap: () => _do('جارٍ تجهيز الطباعة…', _pdfBytes, (b) => printPdf(widget.name, b), 'تم إرسال النموذج للطباعة'));

  @override
  Widget build(BuildContext context) {
    final imgs = widget.pages.images;
    return Scaffold(
      backgroundColor: Look.of(context).mat,
      bottomNavigationBar: BottomBar(
        widget.def.sheet == null
            ? [
                Expanded(flex: 3, child: _share()),
                const SizedBox(width: 10),
                Expanded(flex: 2, child: MainBtn('Word', outline: true, onTap: _word)),
                const SizedBox(width: 10),
                Expanded(flex: 2, child: _print()),
              ]
            // البيانات الجدولية لها Excel أيضاً، فتتوزع الأزرار على سطرين
            : [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(flex: 3, child: _share()),
                          const SizedBox(width: 10),
                          Expanded(flex: 2, child: _print()),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: MainBtn('Word', outline: true, onTap: _word)),
                          const SizedBox(width: 10),
                          Expanded(child: MainBtn('Excel', outline: true, onTap: _excel)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
      ),
      body: Column(
        children: [
          PageHead(widget.name, sub: imgs.length > 1 ? 'صفحة ${_i + 1} من ${imgs.length}' : widget.def.formNo, showEmblem: false),
          Expanded(
            child: PageView.builder(
              itemCount: imgs.length,
              onPageChanged: (i) => setState(() => _i = i),
              itemBuilder: (_, i) => InteractiveViewer(
                maxScale: 6,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: imgs[i].width / imgs[i].height,
                      child: RawImage(image: imgs[i], fit: BoxFit.contain, filterQuality: FilterQuality.medium),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
