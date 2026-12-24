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

  Future<void> _set(BuildContext context, AppStore s, String key, String? v, String done) async {
    if (s.settings[key] == v) return;
    await act(context, () => s.setSetting(key, v), done: done, failed: 'لم يتغير المظهر');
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
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('اللون', style: tx(13, c: kMut)),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          for (final c in LookColor.values) ...[
                            if (c.index > 0) const SizedBox(width: 10),
                            Expanded(
                              child: _LookCard(c.label, c.at(Look.cur.night), on: c == LookColor.of(s.lookId), onTap: () => _set(context, s, 'look', c.id, 'تم اختيار اللون ال${c.label}')),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 15),
                      Text('الوضع', style: tx(13, c: kMut)),
                      const SizedBox(height: 7),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final m in LookMode.values) ...[
                              if (m.index > 0) const SizedBox(width: 10),
                              Expanded(
                                child: _ModeCard(
                                  m,
                                  on: m == LookMode.of(s.modeId),
                                  onTap: () => _set(context, s, 'mode', m.id, m == LookMode.auto ? 'تم اختيار وضع الموبايل' : 'تم اختيار الوضع ال${m.label}'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: kLine),
                RowTile(icon: Icons.format_size_rounded, title: 'حجم الخط', value: AppStore.fontNames[s.fontStep], onTap: () => push(context, const FontScreen())),
                const _Title('النماذج'),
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
                  child: Justified(
                    'كل ما تكتبه وتحفظه يبقى على جهازك فقط. الإنترنت للبحث عن تحديث وتنزيله، والتطبيق يعمل كاملاً بدونه. حذف التطبيق يحذف المحفوظات معه، فاحتفظ بنسخة احتياطية.',
                    tx(12.5, c: kMut, h: 1.7),
                  ),
                ),
                Padding(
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

/// عينة صغيرة من كل لون، كما يظهر في الوضع الحالي، وتحتها اسمه.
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
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Container(
            height: 84,
            clipBehavior: Clip.antiAlias,
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: on ? kGreen : kLine, width: on ? 2.4 : 1.2),
            ),
            decoration: BoxDecoration(color: look.page, borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 29,
                  color: look.head,
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    width: 34,
                    height: 6,
                    decoration: BoxDecoration(color: look.headTitle, borderRadius: BorderRadius.circular(4)),
                  ),
                ),
                for (var i = 0; i < 3; i++)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Row(
                      children: [
                        Container(
                          width: 13,
                          height: 11,
                          decoration: BoxDecoration(
                            color: i == 1 ? look.spark : look.main,
                            borderRadius: const BorderRadiusDirectional.horizontal(end: Radius.circular(4)),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 32.0 - i * 5,
                          height: 4,
                          decoration: BoxDecoration(color: look.dots, borderRadius: BorderRadius.circular(3)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          _Picked(name, on: on),
        ],
      ),
    ),
  );
}

/// الاسم، وعلامة ✓ قبله للمختار. في سطر واحد دائماً.
class _Picked extends StatelessWidget {
  const _Picked(this.name, {required this.on});
  final String name;
  final bool on;
  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (on)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 4),
            child: Icon(Icons.check_circle_rounded, size: 16, color: kGreen),
          ),
        Text(name, style: tx(13, w: on ? w6 : FontWeight.w400)),
      ],
    ),
  );
}

class _ModeCard extends StatelessWidget {
  const _ModeCard(this.mode, {required this.on, required this.onTap});
  final LookMode mode;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: on,
    button: true,
    child: Material(
      color: on ? kSoft : kWash,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: on ? kGreen : kLine, width: on ? 1.8 : 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Column(
            children: [
              Icon(mode.icon, size: 22, color: on ? kGreenInk : kMut),
              const SizedBox(height: 5),
              _Picked(mode.label, on: on),
            ],
          ),
        ),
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
