import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/store.dart';
import '../forms/forms.dart';
import '../logic/trial.dart';
import '../ui/look.dart';
import '../ui/widgets.dart';
import 'about.dart';
import 'backup.dart';
import 'form_page.dart';
import 'guide.dart';
import 'intro.dart';
import 'trash.dart';
import 'updates.dart';

class MoreTab extends StatelessWidget {
  const MoreTab({super.key});

  Future<void> _look(BuildContext context, AppStore s, String? v) async {
    if (s.blueLook == (v == 'blue')) return;
    await act(context, () => s.setSetting('look', v), done: v == null ? 'تم اختيار الشكل الأبيض' : 'تم اختيار الشكل الأزرق', failed: 'لم يتغير الشكل');
  }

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
                const _Title('المظهر', top: 14),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                  child: Row(
                    children: [
                      Expanded(
                        child: _LookCard('الأبيض', Look.white, on: !s.blueLook, onTap: () => _look(context, s, null)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _LookCard('الأزرق', Look.deep, on: s.blueLook, onTap: () => _look(context, s, 'blue')),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: kLine),
                RowTile(icon: Icons.format_size_rounded, title: 'حجم الخط', value: AppStore.fontNames[s.fontStep], onTap: () => push(context, const FontScreen())),
                const _Title('النماذج'),
                RowTile(icon: Icons.gavel_rounded, title: 'قانون إنهاء المنازعات', value: '${s.lawNo} لسنة ${s.lawYear}', onTap: () => push(context, const LawScreen())),
                RowTile(
                  icon: Icons.playlist_add_rounded,
                  title: 'نماذج الربط المطعون عليها',
                  value: s.extraFormTypes.isEmpty ? '' : 'أضفت ${s.extraFormTypes.length}',
                  onTap: () => push(context, const FormTypesScreen()),
                ),
                if (kTrial) const _TrialRows(),
                const _Title('محفوظاتك'),
                RowTile(icon: Icons.save_alt_rounded, title: 'النسخة الاحتياطية', onTap: () => push(context, const BackupScreen())),
                RowTile(icon: Icons.delete_outline_rounded, title: 'سلة المهملات', value: s.trash.isEmpty ? 'فارغة' : '${s.trash.length}', onTap: () => push(context, const TrashScreen())),
                const _Title('المساعدة والتعريف'),
                RowTile(icon: Icons.menu_book_rounded, title: 'دليل المستخدم', onTap: () => push(context, const GuideScreen())),
                RowTile(
                  icon: Icons.swipe_rounded,
                  title: 'التعريف بالتطبيق',
                  onTap: () => push(context, Builder(builder: (c) => IntroScreen(onDone: () => Navigator.of(c).pop()))),
                ),
                RowTile(icon: Icons.new_releases_outlined, title: 'ما الجديد', onTap: () => push(context, const ReleasesScreen())),
                RowTile(icon: Icons.favorite_border_rounded, title: 'عن الموسوعة', value: 'الإهداء', onTap: () => push(context, const AboutScreen())),
                RowTile(icon: Icons.system_update_rounded, title: 'عن التطبيق والتحديثات', value: 'الإصدار $appVersion', onTap: () => push(context, const UpdatesScreen())),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: Text(
                    'كل ما تكتبه وتحفظه يبقى على جهازك فقط. الإنترنت للبحث عن تحديث وتنزيله، والتطبيق يعمل كاملاً بدونه. حذف التطبيق يحذف المحفوظات معه، فاحتفظ بنسخة احتياطية.',
                    style: tx(12.5, c: kMut, h: 1.7),
                  ),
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

class _Title extends StatelessWidget {
  const _Title(this.t, {this.top = 22});
  final String t;
  final double top;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(20, top, 20, 10),
    child: Text(
      t,
      style: tx(14.5, w: w6, c: kBlue),
    ),
  );
}

/// حجم الخط: أربع درجات لكل نصوص التطبيق. لا يغير شكل النماذج المطبوعة.
class FontScreen extends StatelessWidget {
  const FontScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppStore>();
    return Scaffold(
      body: Column(
        children: [
          PageHead('حجم الخط', sub: AppStore.fontNames[s.fontStep]),
          Expanded(
            child: Mid(
              ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                    child: Text('اختر الأنسب لعينك. يتغير كلام التطبيق فقط، وتبقى النماذج المطبوعة كما هي.', style: tx(13, c: kMut, h: 1.7)),
                  ),
                  for (final (i, n) in AppStore.fontNames.indexed)
                    RowTile(
                      icon: Icons.format_size_rounded,
                      title: n,
                      sub: i == 0 ? 'الحجم الأصلي' : 'أكبر بنحو ${((AppStore.fontScales[i] - 1) * 100).round()}%',
                      trailing: Icon(i == s.fontStep ? Icons.check_circle_rounded : Icons.circle_outlined, color: i == s.fontStep ? kGreen : kDots, size: 23),
                      onTap: i == s.fontStep ? null : () => act(context, () => s.setSetting('font', i), done: 'تم تغيير حجم الخط', failed: 'لم يتغير حجم الخط'),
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
            await act(context, () => s.saveForms(l), done: 'تم إضافة ${countOf(l.length)} إلى المحفوظات', failed: 'لم تُضف النماذج');
          },
        ),
        if (n > 0)
          RowTile(
            icon: Icons.delete_outline_rounded,
            iconColor: kRed,
            title: 'احذف نماذج التجربة',
            sub: '${countOf(n)}، ولا يُحذف ما كتبته بنفسك',
            onTap: () async {
              if (!await confirm(context, 'حذف نماذج التجربة؟', 'تُحذف النماذج المملوءة ببيانات وهمية وحدها، وتبقى نماذجك. لا تمر هذه على سلة المهملات.', 'حذف', danger: true)) return;
              if (context.mounted) await act(context, () => s.deleteFormsWhere(isTrialForm), done: 'تم حذف نماذج التجربة', failed: 'لم تُحذف نماذج التجربة');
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
    _fn.dispose();
    _fy.dispose();
    super.dispose();
  }

  final _fn = FocusNode(), _fy = FocusNode();
  String? _eNo, _eYear;

  Future<void> _save() async {
    setState(() {
      _eNo = _no.text.isEmpty ? 'اكتب رقم القانون' : null;
      _eYear = _year.text.length != 4 ? 'السنة 4 أرقام، مثل 2026' : null;
    });
    if (_eNo != null) return _fn.requestFocus();
    if (_eYear != null) return _fy.requestFocus();
    final nav = Navigator.of(context);
    if (await act(context, () => _s.setSettings({'lawNo': _no.text, 'lawYear': _year.text}), done: 'تم حفظ رقم القانون وسنته', failed: 'لم يُحفظ رقم القانون') && mounted) nav.pop();
  }

  @override
  Widget build(BuildContext context) => LeaveGuard(
    dirty: () => _no.text != _s.lawNo || _year.text != _s.lawYear,
    title: 'تحفظ التعديل قبل الخروج؟',
    save: _save,
    child: Scaffold(
      bottomNavigationBar: BottomBar([Expanded(child: MainBtn('حفظ', onTap: _save))]),
      body: Column(
        children: [
          const PageHead('قانون إنهاء المنازعات', sub: 'يُطبع في عنوان طلب إنهاء المنازعة'),
          Expanded(
            child: Mid(
              ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                children: [
                  LineField(label: 'رقم القانون', controller: _no, focusNode: _fn, error: _eNo, limit: 4, rule: const FInputRule(digits: true)),
                  LineField(label: 'سنة القانون', controller: _year, focusNode: _fy, error: _eYear, limit: 4, rule: const FInputRule(digits: true), next: false),
                  Text('لو صدر قانون تجديد جديد، غيّر رقمه وسنته هنا فيُطبع بهما الطلب مباشرة.', style: tx(12.8, c: kMut, h: 1.6)),
                ],
              ),
            ),
          ),
        ],
      ),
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
              if (t == null || !context.mounted) return;
              if (extra.contains(t) || kAppealFormTypes.contains(t)) return toast(context, '«$t» موجود في القائمة');
              await act(context, () => s.setSetting('formTypes', [...extra, t]), done: 'تم إضافة النموذج إلى القائمة', failed: 'لم يُضف النموذج');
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
                      trailing: DeleteBtn(
                        'حذف من القائمة',
                        onTap: () async {
                          if (!await confirm(context, 'حذف من القائمة؟', 'سيُحذف «$t» من قائمة نماذج الربط. النماذج المحفوظة لا تتغير.', 'حذف', danger: true)) return;
                          final left = [
                            for (final x in extra)
                              if (x != t) x,
                          ];
                          if (context.mounted) await act(context, () => s.setSetting('formTypes', left), done: 'تم الحذف من القائمة', failed: 'لم يتم الحذف');
                        },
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
