import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../ui/look.dart';
import '../ui/widgets.dart';

/// سلة المهملات: ما حُذف من المحفوظات والجهات، يُسترجع كما كان خلال 30 يوماً.
class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key});

  Future<void> _open(BuildContext context, AppStore s, TrashItem x) async {
    final r = await sheet<String>(
      context,
      x.title.isEmpty ? 'محذوف' : x.title,
      sub: x.sub,
      (c) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 6),
          MainBtn('استرجاع', icon: Icons.restore_rounded, onTap: () => Navigator.pop(c, 'back')),
          const SizedBox(height: 10),
          MainBtn('حذف نهائي', outline: true, color: kRed, icon: Icons.delete_forever_outlined, onTap: () => Navigator.pop(c, 'purge')),
        ],
      ),
    );
    if (r == null || !context.mounted) return;
    if (r == 'back') {
      await act(context, () => s.restoreTrash(x), done: x.isForm ? 'تم استرجاع النموذج إلى المحفوظات' : 'تم استرجاع الجهة إلى جهاتي', failed: x.isForm ? 'لم يُسترجع النموذج' : 'لم تُسترجع الجهة');
    } else if (await confirm(context, 'حذف نهائي؟', 'سيُحذف «${x.title}»${x.sub.isEmpty ? '' : ' (${x.sub})'} نهائياً، ولا يمكن استرجاعه بعد ذلك.', 'حذف نهائي', danger: true)) {
      if (context.mounted) await act(context, () => s.purgeTrash(x), done: 'تم الحذف نهائياً', failed: 'لم يتم الحذف');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppStore>(), l = s.trash, now = DateTime.now();
    return Scaffold(
      bottomNavigationBar: l.isEmpty
          ? null
          : BottomBar([
              Expanded(
                child: MainBtn(
                  'إفراغ سلة المهملات',
                  icon: Icons.delete_forever_outlined,
                  outline: true,
                  color: kRed,
                  onTap: () async {
                    if (!await confirm(context, 'إفراغ سلة المهملات؟', 'سيُحذف نهائياً كل ما في السلة (${l.length})، ولا يمكن استرجاعه بعد ذلك.', 'تأكيد', danger: true)) return;
                    if (context.mounted) await act(context, s.purgeTrash, done: 'تم إفراغ سلة المهملات', failed: 'لم يتم الإفراغ');
                  },
                ),
              ),
            ]),
      body: Column(
        children: [
          const PageHead('سلة المهملات', sub: 'يُحذف كل منها نهائياً بعد $kTrashDays يوماً'),
          Expanded(
            child: Mid(
              ListView(
                padding: const EdgeInsets.only(bottom: 20),
                children: [
                  if (l.isEmpty) const EmptyNote(Icons.delete_outline_rounded, 'السلة فارغة', 'ما تحذفه من المحفوظات أو من جهاتي ينتظر هنا قبل حذفه نهائياً.'),
                  for (final x in l)
                    RowTile(
                      icon: x.isForm ? Icons.description_outlined : Icons.account_balance_outlined,
                      title: x.title,
                      name: x.sub,
                      sub: 'حُذف ${dmy(x.at)}، والباقي ${_days(x.daysLeft(now))}',
                      onTap: () => _open(context, s, x),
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

String _days(int n) => n == 1 ? 'يوم واحد' : (n == 2 ? 'يومان' : (n <= 10 ? '$n أيام' : '$n يوماً'));
