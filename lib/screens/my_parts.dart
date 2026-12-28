import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../catalog.dart';
import '../data/store.dart';
import '../logic/my_parts.dart';
import '../ui/look.dart';
import '../ui/widgets.dart';

/// نجمة «مفضلتي» بجوار النموذج.
class FavStar extends StatelessWidget {
  const FavStar(this.c, {super.key});
  final CatalogItem c;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppStore>(), on = s.favs.contains(c.def!.id);
    return IconButton(
      visualDensity: VisualDensity.compact,
      tooltip: on ? 'إزالة من مفضلتي' : 'إضافة إلى مفضلتي',
      icon: Icon(on ? Icons.star_rounded : Icons.star_outline_rounded, color: on ? const Color(0xFFE3A008) : kMut, size: 25),
      onPressed: () => act(context, () => s.toggleFav(c.def!.id), done: on ? 'تم الحذف من مفضلتي' : 'تم الإضافة إلى مفضلتي', failed: 'لم يُحفظ التغيير'),
    );
  }
}

/// أعلى المجموعات: دعوة للاختيار، أو التبديل بين «أقسامي» و«الكل» وزر التعديل.
class MyPartsBar extends StatelessWidget {
  const MyPartsBar({super.key, required this.chosen, required this.all, required this.onAll, required this.onEdit});
  final bool chosen, all;
  final ValueChanged<bool> onAll;
  final VoidCallback onEdit;

  Widget _tab(String label, bool on, VoidCallback tap) => Semantics(
    button: true,
    selected: on,
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: tap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        decoration: BoxDecoration(color: on ? kBlue : Colors.transparent, borderRadius: BorderRadius.circular(20)),
        child: Text(label, style: tx(13, w: w6, c: on ? onFill(kBlue) : kBlue)),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (!chosen) {
      return RowTile(icon: Icons.dashboard_customize_outlined, title: 'أقسامي', sub: 'اختر أقسام عملك فتظهر وحدها هنا', onTap: onEdit);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 12, 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(color: kSoft, borderRadius: BorderRadius.circular(24)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [_tab('أقسامي', !all, () => onAll(false)), _tab('الكل', all, () => onAll(true))]),
          ),
          const Spacer(),
          TextButton.icon(
            onPressed: onEdit,
            icon: Icon(Icons.tune_rounded, size: 18, color: kBlue),
            label: Text('تعديل', style: tx(13, w: w6, c: kBlue)),
          ),
        ],
      ),
    );
  }
}

/// اختيار الأقسام: المجموعة كلها، أو موضوعات منها.
class MyPartsScreen extends StatefulWidget {
  const MyPartsScreen({super.key});
  @override
  State<MyPartsScreen> createState() => _MyPartsScreenState();
}

class _MyPartsScreenState extends State<MyPartsScreen> {
  late final Set<String> _start = context.read<AppStore>().myParts;
  late Set<String> _on = {..._start};

  bool get _dirty => _on.length != _start.length || !_on.containsAll(_start);

  /// null = بعض موضوعاتها.
  bool? _group(FormGroup g) => _on.contains(g.name) ? true : (topicsOf(g).any((t) => _on.contains(topicKey(g, t))) ? null : false);

  void _setGroup(FormGroup g, bool v) => setState(() {
    _on.removeWhere((k) => k == g.name || k.startsWith('${g.name}/'));
    if (v) _on.add(g.name);
  });

  void _setTopic(FormGroup g, String t, bool v) => setState(() {
    if (_on.remove(g.name)) _on.addAll([for (final x in topicsOf(g)) topicKey(g, x)]);
    v ? _on.add(topicKey(g, t)) : _on.remove(topicKey(g, t));
    _on = normalizeParts(_on);
  });

  Future<void> _save() async {
    final ok = await act(context, () => context.read<AppStore>().setMyParts(normalizeParts(_on)), done: _on.isEmpty ? 'تم عرض كل النماذج' : 'تم حفظ أقسامك', failed: 'لم يُحفظ الاختيار');
    if (ok && mounted) Navigator.of(context).pop();
  }

  Widget _box(String title, bool? value, ValueChanged<bool> set, {bool sub = false, String note = ''}) => CheckboxListTile(
    tristate: true,
    value: value,
    onChanged: (_) => set(value != true),
    controlAffinity: ListTileControlAffinity.leading,
    activeColor: kBlue,
    dense: sub,
    contentPadding: EdgeInsetsDirectional.only(start: sub ? 44 : 12, end: 16),
    title: Text(title, style: tx(sub ? 13.5 : 15, w: sub ? FontWeight.w400 : w6)),
    subtitle: note.isEmpty ? null : Text(note, style: tx(12, c: kMut)),
  );

  @override
  Widget build(BuildContext context) => LeaveGuard(
    dirty: () => _dirty,
    title: 'أقسامي',
    save: _save,
    child: Scaffold(
      backgroundColor: kCard,
      bottomNavigationBar: BottomBar([
        Expanded(flex: 3, child: MainBtn('حفظ', icon: Icons.check_rounded, onTap: _save)),
        const SizedBox(width: 10),
        Expanded(flex: 2, child: MainBtn('إلغاء الكل', outline: true, onTap: () => setState(() => _on = {}))),
      ]),
      body: Column(
        children: [
          const PageHead('أقسامي', sub: 'علّم على أقسام عملك فتظهر وحدها'),
          Expanded(
            child: Mid(
              ListView(
                padding: const EdgeInsets.only(bottom: 20),
                children: [
                  for (final g in FormGroup.values) ...[
                    _box(g.title, _group(g), (v) => _setGroup(g, v)),
                    if (topicsOf(g).length > 1)
                      for (final t in topicsOf(g)) _box(t, _on.contains(g.name) || _on.contains(topicKey(g, t)), (v) => _setTopic(g, t, v), sub: true),
                    Divider(height: 1, color: kLine),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
