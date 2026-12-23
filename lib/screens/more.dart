import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/store.dart';
import '../forms/forms.dart';
import '../logic/trial.dart';
import '../ui/look.dart';
import '../ui/widgets.dart';
import 'about.dart';
import 'form_page.dart';

class MoreTab extends StatelessWidget {
  const MoreTab({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppStore>();
    return Column(
      children: [
        const PageHead('المزيد', back: false),
        Expanded(
          child: Mid(
            ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                  child: Text('شكل التطبيق', style: tx(14.5, w: w6)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                  child: Row(
                    children: [
                      Expanded(
                        child: _LookCard('الأبيض', Look.white, on: !s.blueLook, onTap: () => s.setSetting('look', null)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _LookCard('الأزرق', Look.deep, on: s.blueLook, onTap: () => s.setSetting('look', 'blue')),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: kLine),
                RowTile(
                  icon: Icons.gavel_rounded,
                  title: 'قانون إنهاء المنازعات',
                  sub: 'رقم ${s.lawNo} لسنة ${s.lawYear}، ويُطبع في طلب إنهاء المنازعة',
                  onTap: () => push(context, const LawScreen()),
                ),
                RowTile(
                  icon: Icons.playlist_add_rounded,
                  title: 'نماذج الربط المطعون عليها',
                  sub: s.extraFormTypes.isEmpty ? 'أضف نموذجاً لقائمة صحيفة الطعن' : 'أضفت: ${s.extraFormTypes.join('، ')}',
                  onTap: () => push(context, const FormTypesScreen()),
                ),
                if (kTrial) const _TrialRows(),
                RowTile(icon: Icons.favorite_border_rounded, title: 'عن الموسوعة', sub: 'الإهداء، والدعم الفني والتواصل', onTap: () => push(context, const AboutScreen())),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: Text('كل ما تكتبه وتحفظه يبقى على جهازك فقط، والتطبيق يعمل بلا إنترنت. حذف التطبيق يحذف المحفوظات معه.', style: tx(12.5, c: kMut, h: 1.7)),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: RightsLine(color: kMut),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// أدوات نسخ التجربة: نموذج مملوء من كل نوع، ثم حذفها كلها دون لمس غيرها.
class _TrialRows extends StatelessWidget {
  const _TrialRows();
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppStore>(), n = s.forms.where(isTrialForm).length;
    return Column(
      children: [
        RowTile(
          icon: Icons.science_outlined,
          title: 'تجربة: أضف نموذجاً مملوءاً من كل نوع',
          sub: 'بيانات وهمية بأقصى طول لكل خانة، وتجدها في المحفوظات',
          onTap: () async {
            final l = trialForms((d) => defOf(s, d), DateTime.now());
            await s.saveForms(l);
            if (context.mounted) toast(context, 'أُضيف ${countOf(l.length)} إلى المحفوظات');
          },
        ),
        if (n > 0)
          RowTile(
            icon: Icons.delete_outline_rounded,
            iconColor: kRed,
            title: 'احذف نماذج التجربة',
            sub: '${countOf(n)}، ولا يُحذف ما كتبته بنفسك',
            onTap: () async {
              if (!await confirm(context, 'حذف نماذج التجربة؟', 'تُحذف النماذج المملوءة ببيانات وهمية وحدها، وتبقى نماذجك.', 'حذف', danger: true)) return;
              await s.deleteFormsWhere(isTrialForm);
            },
          ),
      ],
    );
  }
}

/// صورة مصغرة لكل شكل يختار منها المستخدم.
class _LookCard extends StatelessWidget {
  const _LookCard(this.name, this.look, {required this.on, required this.onTap});
  final String name;
  final Look look;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: on,
    button: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        children: [
          Container(
            height: 118,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: look.page,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: on ? kGreen : kLine, width: on ? 2.4 : 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 40,
                  color: look.head,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    width: 62,
                    height: 7,
                    decoration: BoxDecoration(color: look.headTitle, borderRadius: BorderRadius.circular(4)),
                  ),
                ),
                for (var i = 0; i < 3; i++)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 18,
                          height: 17,
                          decoration: BoxDecoration(
                            color: i == 2 ? kGreen : kBlue,
                            borderRadius: const BorderRadiusDirectional.horizontal(end: Radius.circular(5)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 54.0 - i * 9,
                          height: 5,
                          decoration: BoxDecoration(color: kDots, borderRadius: BorderRadius.circular(3)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 7),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (on)
                const Padding(
                  padding: EdgeInsetsDirectional.only(end: 5),
                  child: Icon(Icons.check_circle_rounded, size: 17, color: kGreen),
                ),
              Text(name, style: tx(13.5, w: on ? w6 : FontWeight.w400)),
            ],
          ),
        ],
      ),
    ),
  );
}

class LawScreen extends StatefulWidget {
  const LawScreen({super.key});
  @override
  State<LawScreen> createState() => _LawScreenState();
}

class _LawScreenState extends State<LawScreen> {
  late final _s = context.read<AppStore>();
  late final _no = TextEditingController(text: _s.lawNo), _year = TextEditingController(text: _s.lawYear);
  @override
  void dispose() {
    _no.dispose();
    _year.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_no.text.isEmpty || _year.text.length != 4) return toast(context, 'اكتب رقم القانون، وسنته من 4 أرقام');
    final nav = Navigator.of(context);
    await _s.setSetting('lawNo', _no.text);
    await _s.setSetting('lawYear', _year.text);
    if (mounted) nav.pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    bottomNavigationBar: BottomBar([Expanded(child: MainBtn('حفظ', onTap: _save))]),
    body: Column(
      children: [
        const PageHead('قانون إنهاء المنازعات', sub: 'يُطبع في عنوان طلب إنهاء المنازعة'),
        Expanded(
          child: Mid(
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              children: [
                LineField(label: 'رقم القانون', controller: _no, limit: 4, rule: const FInputRule(digits: true)),
                LineField(label: 'سنة القانون', controller: _year, limit: 4, rule: const FInputRule(digits: true), next: false),
                Text('لو صدر قانون تجديد جديد، غيّر رقمه وسنته هنا فيُطبع بهما الطلب مباشرة.', style: tx(12.8, c: kMut, h: 1.6)),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class FormTypesScreen extends StatelessWidget {
  const FormTypesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppStore>(), extra = s.extraFormTypes;
    return Scaffold(
      bottomNavigationBar: BottomBar([
        Expanded(
          child: MainBtn(
            'إضافة نموذج',
            icon: Icons.add_rounded,
            onTap: () async {
              final t = await askText(context, 'نموذج ربط جديد', label: 'رقم النموذج واسمه');
              if (t != null && !extra.contains(t) && !kAppealFormTypes.contains(t)) await s.setSetting('formTypes', [...extra, t]);
            },
          ),
        ),
      ]),
      body: Column(
        children: [
          const PageHead('نماذج الربط المطعون عليها', sub: 'قائمة «على النموذج رقم» في صحيفة الطعن'),
          Expanded(
            child: Mid(
              ListView(
                padding: EdgeInsets.zero,
                children: [
                  for (final t in kAppealFormTypes) RowTile(icon: Icons.description_outlined, title: t),
                  for (final t in extra)
                    RowTile(
                      icon: Icons.description_outlined,
                      title: t,
                      sub: 'أضفته أنت',
                      trailing: IconButton(
                        icon: const Icon(Icons.close_rounded, color: kMut, size: 20),
                        tooltip: 'إزالة',
                        onPressed: () => s.setSetting('formTypes', [
                          for (final x in extra)
                            if (x != t) x,
                        ]),
                      ),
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
