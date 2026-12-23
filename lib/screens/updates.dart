import 'package:material_ui/material_ui.dart';

import '../services/update_service.dart';
import '../ui/logo.dart';
import '../ui/look.dart';
import '../ui/update_sheet.dart';
import '../ui/widgets.dart';
import 'about.dart';
import 'guide.dart';

/// عن التطبيق والتحديثات: الإصدار، والبحث عن تحديث وتنزيله، و«ما الجديد».
class UpdatesScreen extends StatefulWidget {
  const UpdatesScreen({super.key});
  @override
  State<UpdatesScreen> createState() => _UpdatesScreenState();
}

class _UpdatesScreenState extends State<UpdatesScreen> {
  String _status = 'اضغط للبحث عن تحديث';
  bool _ok = true, _busy = false;
  UpdateInfo? _new;
  DateTime? _at;

  Future<void> _check() async {
    setState(() => _busy = true);
    try {
      _new = await UpdateService.check();
      _ok = _new == null;
      _status = _ok ? 'أنت تستخدم أحدث إصدار' : 'يوجد إصدار أحدث: ${_new!.version}';
    } catch (_) {
      _ok = false;
      _status = 'تعذر البحث. تأكد من الإنترنت وحاول مرة أخرى.';
    }
    _at = DateTime.now();
    if (!mounted) return;
    setState(() => _busy = false);
    if (_new != null && !UpdateController.I.ready && !UpdateController.I.downloading) await showUpdateSheet(context, _new!);
  }

  String get _time => '${_at!.hour % 12 == 0 ? 12 : _at!.hour % 12}:${'${_at!.minute}'.padLeft(2, '0')} ${_at!.hour < 12 ? 'ص' : 'م'}';

  Widget _action() {
    final c = UpdateController.I;
    if (c.ready) return MainBtn('التحديث ${c.info?.version ?? ''} جاهز للتثبيت', icon: Icons.install_mobile_rounded, color: kGreen, onTap: () => installUpdate(context));
    if (c.downloading) return MainBtn('متابعة التحديث ${c.info?.version ?? ''}', icon: Icons.downloading_rounded, outline: true, onTap: () => showUpdateSheet(context, c.info!));
    if (_busy) return const MainBtn('جاري البحث…', onTap: null);
    if (_new != null) return MainBtn('تحديث الآن', icon: Icons.download_rounded, onTap: () => showUpdateSheet(context, _new!));
    return MainBtn('البحث عن تحديث', icon: Icons.refresh_rounded, onTap: _check);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        const PageHead('عن التطبيق والتحديثات'),
        Expanded(
          child: Mid(
            ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                const SizedBox(height: 24),
                const Center(
                  child: SizedBox(
                    width: 92,
                    height: 92,
                    child: CustomPaint(
                      painter: VolumeLogo(page: kBlue, ink: Colors.white, tabs: Color(0xFF7FA3D4)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Center(
                    child: NameTm(kAppName, tx(18, w: w7, c: kBlue)),
                  ),
                ),
                Center(
                  child: Text('الإصدار $appVersion', style: tx(13.5, c: kMut)),
                ),
                Container(
                  margin: const EdgeInsets.fromLTRB(20, 20, 20, 22),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: kLine, width: 1.2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(color: _at == null ? kDots : (_ok ? kGreen : (_new == null ? kRed : kBlue)), shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(_status, style: tx(13.8, w: w5)),
                          ),
                        ],
                      ),
                      if (_at != null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 20),
                          child: Text('آخر بحث $_time', style: tx(12, c: kMut)),
                        ),
                      const SizedBox(height: 14),
                      ListenableBuilder(listenable: UpdateController.I, builder: (_, _) => _action()),
                      const SizedBox(height: 10),
                      Text('يبحث التطبيق عن التحديث وحده كلما فتحته، ولا يُرسل أي شيء عنك أو عن نماذجك.', style: tx(12, c: kMut, h: 1.7)),
                    ],
                  ),
                ),
                const Divider(height: 1, color: kLine),
                RowTile(icon: Icons.new_releases_outlined, title: 'ما الجديد', sub: 'كل الإصدارات من الأحدث', onTap: () => push(context, const ReleasesScreen())),
                const Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 0), child: SupportBox()),
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: RightsLine(color: kMut),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
