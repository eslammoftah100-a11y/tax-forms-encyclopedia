import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/store.dart';
import '../logic/refund_requirements.dart';
import '../logic/refund_sheet.dart';
import '../forms/forms.dart';
import '../services/output.dart';
import '../ui/look.dart';
import '../ui/widgets.dart';

/// اختيارات الصفحة المحفوظة على الجهاز.
const kRefundState = 'refundChecklist';

class RefundChecklistScreen extends StatefulWidget {
  const RefundChecklistScreen({super.key});
  @override
  State<RefundChecklistScreen> createState() => _State();
}

class _State extends State<RefundChecklistScreen> {
  int _reason = 0, _case = 0;
  Set<String> _flags = {}, _done = {};
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final m = context.read<AppStore>().settings[kRefundState];
    if (m is Map) {
      _reason = ((m['reason'] as num?)?.toInt() ?? 0).clamp(0, kRefundReasons.length - 1);
      _case = ((m['case'] as num?)?.toInt() ?? 0).clamp(0, kRefundReasons[_reason].cases.length - 1);
      _flags = {for (final x in (m['flags'] as List? ?? const [])) '$x'};
      _done = {for (final x in (m['done'] as List? ?? const [])) '$x'};
    }
  }

  RefundCase get _kind => kRefundReasons[_reason].cases[_case];

  void _set(VoidCallback f) {
    setState(f);
    context.read<AppStore>().setSetting(kRefundState, {'reason': _reason, 'case': _case, 'flags': [..._flags], 'done': [..._done]});
  }

  Future<void> _out(bool print) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final rows = [for (final t in refundNeeds(_kind, _flags)) (t, _done.contains(t))];
      final d = refundSheet(kRefundReasons[_reason].title, _kind.title, rows);
      final bytes = await formPdf(d, const {}, await formStyle());
      final ok = print ? await printPdf(d.title, bytes) : await shareBytes('${d.title}.pdf', bytes);
      if (mounted && ok) toast(context, print ? 'تم الإرسال للطباعة' : 'تم تجهيز الملف');
    } catch (_) {
      if (mounted) toast(context, 'لم يتم تجهيز الملف، حاول مرة أخرى');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// سطر يعرض المختار كاملاً ولو على سطرين، وبالضغط قائمة الاختيارات.
  Widget _pick(String label, List<String> items, int value, ValueChanged<int> onPick) => RowTile(
    icon: Icons.unfold_more_rounded,
    title: items[value],
    sub: label,
    onTap: () async {
      final i = await showModalBottomSheet<int>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (c) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final (i, t) in items.indexed)
                ListTile(title: Text(t, style: tx(14, w: i == value ? w7 : FontWeight.w400)), trailing: i == value ? Icon(Icons.check_rounded, color: kBlue) : null, onTap: () => Navigator.of(c).pop(i)),
            ],
          ),
        ),
      );
      if (i != null) onPick(i);
    },
  );

  @override
  Widget build(BuildContext context) {
    final needs = refundNeeds(_kind, _flags), got = needs.where(_done.contains).length;
    return Scaffold(
      body: Column(
        children: [
          const PageHead('بيان المستندات المؤيدة لطلب الرد', sub: 'ضريبة القيمة المضافة فقط'),
          Expanded(
            child: Mid(
              ListView(
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  _pick('سبب الرد', [for (final r in kRefundReasons) r.title], _reason, (i) => _set(() {
                    _reason = i;
                    _case = 0;
                  })),
                  _pick('الحالة', [for (final c in kRefundReasons[_reason].cases) c.title], _case, (i) => _set(() => _case = i)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Wrap(
                      spacing: 8,
                      children: [
                        for (final f in kRefundFlags)
                          if (_kind.items.any((n) => n.flag == f))
                            FilterChip(label: Text(f, style: tx(12.5)), selected: _flags.contains(f), onSelected: (on) => _set(() => on ? _flags.add(f) : _flags.remove(f))),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                    child: Row(
                      children: [
                        Expanded(child: Text('الموجود $got من ${needs.length}', style: tx(14, w: w6))),
                        TextButton(onPressed: got == 0 ? null : () => _set(() => _done.removeAll(needs)), child: Text('مسح التأشير', style: tx(13, c: kBlue))),
                      ],
                    ),
                  ),
                  for (final t in needs)
                    CheckboxListTile(
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _done.contains(t),
                      onChanged: (on) => _set(() => on == true ? _done.add(t) : _done.remove(t)),
                      title: Text(t, style: tx(13.5, h: 1.7)),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: Text('القوائم من دليل المستندات الداعمة لرد الضريبة على القيمة المضافة (الإصدار 1.3).', style: tx(12, c: kMut)),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: Row(
                children: [
                  Expanded(child: FilledButton.icon(onPressed: _busy ? null : () => _out(true), icon: const Icon(Icons.print_rounded), label: const Text('طباعة'))),
                  const SizedBox(width: 10),
                  Expanded(child: OutlinedButton.icon(onPressed: _busy ? null : () => _out(false), icon: const Icon(Icons.share_rounded), label: const Text('ملف PDF'))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
