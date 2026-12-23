/// نوافذ التحديث من داخل التطبيق، بسلوك تطبيق السايح نفسه: النافذة لا تُغلق باللمس خارجها ولا بالسحب،
/// وبعد «تحديث الآن» يستمر التنزيل ولو خرج المستخدم منها أو من التطبيق. ومؤشر واحد فقط في كل وقت:
/// النافذة، أو الشريط أسفل الشاشة بعد «متابعة التحديث في الخلفية».
library;

import 'package:material_ui/material_ui.dart';

import '../services/update_service.dart';
import 'look.dart';
import 'widgets.dart';

Future<void> _withSheet(Future<void> f) async {
  final c = UpdateController.I..setSheetOpen(true);
  try {
    await f;
  } finally {
    c.setSheetOpen(false);
  }
}

Future<void> showUpdateSheet(BuildContext context, UpdateInfo i) => _withSheet(sheet<void>(context, 'يوجد تحديث جديد', (_) => UpdateBody(info: i), sub: 'الإصدار ${i.version}', dismissible: false));

/// بعد اكتمال التنزيل، عند الرجوع للتطبيق أو فتحه.
Future<void> showUpdateReadySheet(BuildContext context) {
  final i = UpdateController.I.info!;
  return _withSheet(sheet<void>(context, 'التحديث جاهز للتثبيت', (_) => UpdateBody(info: i), sub: 'الإصدار ${i.version}', dismissible: false));
}

Future<void> installUpdate(BuildContext context) async {
  final ok = await UpdateController.I.install();
  if (!ok && context.mounted) toast(context, 'لم يُفتح التثبيت. حاول مرة أخرى، ولو تكرر تواصل مع الدعم الفني.');
}

Widget _bar(double? v, double h) => ClipRRect(
  borderRadius: BorderRadius.circular(9),
  child: LinearProgressIndicator(value: v, minHeight: h, color: kGreen, backgroundColor: const Color(0xFFD5EFDD)),
);

/// شريط أخضر فوق شريط الأقسام أثناء التنزيل في الخلفية، ثم «التحديث جاهز للتثبيت».
class UpdateStrip extends StatelessWidget {
  const UpdateStrip({super.key});
  @override
  Widget build(BuildContext context) {
    final c = UpdateController.I;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        if (c.sheetOpen || !(c.downloading || c.ready)) return const SizedBox.shrink();
        return Material(
          color: const Color(0xFFE7F7EC),
          child: InkWell(
            onTap: () => c.ready ? installUpdate(context) : showUpdateSheet(context, c.info!),
            child: Mid(
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 9, 18, 9),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Icon(c.ready ? Icons.check_circle_rounded : Icons.downloading_rounded, size: 19, color: kGreenInk),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            c.ready ? 'التحديث جاهز للتثبيت' : 'جاري تنزيل التحديث ${c.info?.version ?? ''} في الخلفية',
                            style: tx(12.6, w: w6, c: kGreenInk),
                          ),
                        ),
                        Text(
                          c.ready ? 'تثبيت' : '${c.percent}%',
                          style: tx(13, w: w7, c: kGreenInk),
                        ),
                      ],
                    ),
                    if (c.downloading) ...[const SizedBox(height: 6), _bar(c.frac, 4)],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class UpdateBody extends StatelessWidget {
  const UpdateBody({super.key, required this.info});
  final UpdateInfo info;

  static String _mb(int b) => (b / 1048576).toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final c = UpdateController.I;
    void close() => Navigator.of(context).pop();
    Widget note(String t) => Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: kWash, borderRadius: BorderRadius.circular(10)),
      child: Text(t, style: tx(12.6, h: 1.7)),
    );
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final stage = c.info?.build == info.build ? c.stage : UpdStage.idle;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (info.notes.isNotEmpty && stage != UpdStage.ready) ...[
              Text('الجديد في هذا الإصدار', style: tx(13.2, w: w6)),
              const SizedBox(height: 6),
              for (final n in info.notes.take(10)) CheckLine(n),
              const SizedBox(height: 14),
            ],
            if (stage == UpdStage.downloading) ...[
              _bar(c.frac, 8),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                children: [
                  Text('جاري تنزيل التحديث…', style: tx(13, w: w6)),
                  Text(c.frac == null ? '${_mb(c.got)} م.ب' : '${c.percent}%، ${_mb(c.got)} من ${_mb(c.total)} م.ب', style: tx(12.4, c: kMut)),
                ],
              ),
              const SizedBox(height: 12),
              note('التنزيل مستمر حتى لو خرجت من التطبيق، ولو أُغلق يكمل من حيث توقف. «متابعة التحديث في الخلفية» تنقل المؤشر إلى شريط أخضر أسفل الشاشة.'),
              const SizedBox(height: 14),
              MainBtn('متابعة التحديث في الخلفية', outline: true, onTap: close),
            ],
            if (stage == UpdStage.ready) ...[
              note('اضغط «تثبيت الآن»، ثم «تثبيت» في رسالة أندرويد. محفوظاتك وجهاتك تبقى كما هي.'),
              const SizedBox(height: 8),
              Text('في أول مرة فقط قد يطلب الموبايل الإذن: اضغط «الإعدادات»، وفعّل «السماح من هذا المصدر»، ثم ارجع واضغط «تثبيت».', style: tx(12, c: kMut, h: 1.7)),
              const SizedBox(height: 14),
              _Two('تثبيت الآن', () => installUpdate(context), close),
            ],
            if (stage == UpdStage.failed) ...[
              Text(
                c.err,
                style: tx(13, w: w5, c: kRed, h: 1.6),
              ),
              const SizedBox(height: 12),
            ],
            if (stage == UpdStage.idle || stage == UpdStage.failed) _Two(stage == UpdStage.failed ? 'استكمال التحديث' : 'تحديث الآن', () => c.start(info), close),
          ],
        );
      },
    );
  }
}

class _Two extends StatelessWidget {
  const _Two(this.yes, this.onYes, this.onLater);
  final String yes;
  final VoidCallback onYes, onLater;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: MainBtn(yes, icon: Icons.download_rounded, onTap: onYes),
      ),
      const SizedBox(width: 12),
      Expanded(child: MainBtn('لاحقاً', outline: true, onTap: onLater)),
    ],
  );
}

/// سطر بعلامة ✓ خضراء.
class CheckLine extends StatelessWidget {
  const CheckLine(this.text, {super.key, this.size = 13, this.color = kInk, this.tick = kGreen});
  final String text;
  final double size;
  final Color color, tick;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3.5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Icon(Icons.check_rounded, size: 17, color: tick),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: tx(size, c: color, h: 1.65)),
        ),
      ],
    ),
  );
}
