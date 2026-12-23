import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../forms/forms.dart';
import '../ui/look.dart';
import '../ui/widgets.dart';

const _icons = {BodyKind.office: Icons.account_balance_outlined, BodyKind.innerCommittee: Icons.groups_outlined, BodyKind.appealCommittee: Icons.gavel_rounded, BodyKind.agent: Icons.badge_outlined};

/// بيانات المستخدم نفسه أو جهته، اختيارية: تُسجل مرة وتنزل في النماذج.
class BodiesTab extends StatelessWidget {
  const BodiesTab({super.key});

  Future<void> _add(BuildContext context) async {
    final r = await pickOne(context, 'نوع الجهة', [for (final k in BodyKind.values) k.title]);
    if (r != null && context.mounted) await push(context, BodyEdit(kind: BodyKind.values.firstWhere((k) => k.title == r)));
  }

  @override
  Widget build(BuildContext context) {
    final list = [...context.watch<AppStore>().bodies]..sort((a, b) => a.kind.index - b.kind.index);
    return Column(
      children: [
        const PageHead('جهاتي', sub: 'اختياري: تُسجلها مرة وتنزل في النماذج', back: false),
        Expanded(
          child: Mid(
            ListView(
              padding: const EdgeInsets.only(bottom: 20),
              children: [
                if (list.isEmpty)
                  EmptyNote(
                    Icons.account_balance_outlined,
                    'سجّل جهتك مرة واحدة',
                    'مأمورية أو لجنة أو مكتب محاسبة. بياناتها تنزل وحدها في كل نموذج جديد، ويمكنك العمل بدونها.',
                    button: MainBtn('إضافة جهة', icon: Icons.add_rounded, onTap: () => _add(context)),
                  )
                else ...[
                  for (final b in list)
                    RowTile(
                      icon: _icons[b.kind]!,
                      title: b.name,
                      sub: b.auto ? '${b.kind.title}، تنزل تلقائياً' : b.kind.title,
                      onTap: () => push(context, BodyEdit(kind: b.kind, edit: b)),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: MainBtn('إضافة جهة', icon: Icons.add_rounded, outline: true, onTap: () => _add(context)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class BodyEdit extends StatefulWidget {
  const BodyEdit({super.key, required this.kind, this.edit});
  final BodyKind kind;
  final Body? edit;
  @override
  State<BodyEdit> createState() => _BodyEditState();
}

class _BodyEditState extends State<BodyEdit> {
  late final _c = {for (final (k, _) in widget.kind.fields) k: TextEditingController(text: widget.edit?.data[k] ?? '')};
  late bool _auto = widget.edit?.auto ?? true;
  String? _err;
  final _name = FocusNode();

  @override
  void dispose() {
    _name.dispose();
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final data = {
      for (final e in _c.entries)
        if (e.value.text.trim().isNotEmpty) e.key: e.value.text.trim(),
    };
    if (!data.containsKey('name')) {
      setState(() => _err = 'اكتب الاسم أولاً');
      return _name.requestFocus();
    }
    final b = Body(id: widget.edit?.id ?? AppStore.newId(), kind: widget.kind, data: data, auto: _auto);
    final nav = Navigator.of(context);
    await context.read<AppStore>().saveBody(b);
    if (!mounted) return;
    toast(context, 'تم حفظ الجهة');
    nav.pop(b);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    bottomNavigationBar: BottomBar([Expanded(child: MainBtn('حفظ', onTap: _save))]),
    body: Column(
      children: [
        PageHead(widget.kind.title, sub: widget.edit == null ? 'جهة جديدة' : 'تعديل'),
        Expanded(
          child: ColoredBox(
            color: Colors.white,
            child: Mid(
              ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  for (final (n, (k, l)) in widget.kind.fields.indexed)
                    LineField(
                      label: l,
                      controller: _c[k]!,
                      error: k == 'name' ? _err : null,
                      focusNode: k == 'name' ? _name : null,
                      limit: switch (k) {
                        'nationalId' => 14,
                        'phone' => 11,
                        _ => null,
                      },
                      rule: k == 'nationalId' || k == 'phone' ? const FInputRule(digits: true) : const FInputRule(),
                      hint: k == 'role' ? 'مثل: وكيل عن الممول' : '',
                      next: n < widget.kind.fields.length - 1,
                    ),
                  SwitchListTile(
                    value: _auto,
                    onChanged: (v) => setState(() => _auto = v),
                    contentPadding: EdgeInsets.zero,
                    activeTrackColor: kGreen,
                    title: Text('تنزل تلقائياً في كل نموذج جديد', style: tx(14.2, w: w5)),
                    subtitle: Text('جهة واحدة من كل نوع', style: tx(12, c: kMut)),
                  ),
                  if (widget.edit != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        icon: const Icon(Icons.delete_outline_rounded, color: kRed, size: 20),
                        label: Text(
                          'حذف هذه الجهة',
                          style: tx(13.5, w: w6, c: kRed),
                        ),
                        onPressed: () async {
                          if (!await confirm(context, 'حذف الجهة؟', 'ستُنقل «${widget.edit!.name}» إلى سلة المهملات، ويمكنك استرجاعها خلال 30 يوماً. النماذج المحفوظة لا تتغير.', 'حذف', danger: true))
                            return;
                          if (!context.mounted) return;
                          final s = context.read<AppStore>();
                          toast(context, 'تم نقل الجهة إلى سلة المهملات');
                          Navigator.of(context).pop();
                          await s.deleteBody(widget.edit!.id);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
