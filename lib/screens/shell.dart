import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/store.dart';
import '../services/update_service.dart';
import '../ui/look.dart';
import '../ui/update_sheet.dart';
import '../ui/widgets.dart';
import 'bodies.dart';
import 'home.dart';
import 'more.dart';
import 'saved.dart';

/// الأقسام الأربعة: الموسوعة، المحفوظات، جهاتي، المزيد.
class Shell extends StatefulWidget {
  const Shell({super.key, this.tab = 0});
  final int tab;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  late int _tab = widget.tab;
  static const _tabs = [(Icons.menu_book_rounded, 'الموسوعة'), (Icons.folder_copy_outlined, 'المحفوظات'), (Icons.account_balance_outlined, 'جهاتي'), (Icons.tune_rounded, 'المزيد')];

  static const _app = MethodChannel('taxforms/app');

  /// الأقسام بترتيب فتحها: زر الرجوع يرجع للقسم السابق مباشرة.
  final _history = <int>[];
  final _homeQ = TextEditingController(), _savedQ = TextEditingController();
  bool _readyShown = false;

  @override
  void initState() {
    super.initState();
    UpdateController.I.addListener(_onUpdate);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.read<AppStore>().damaged.isNotEmpty) toast(context, 'تعذرت قراءة بعض البيانات المحفوظة، واحتفظنا بنسخة منها على الجهاز');
      _autoCheck();
    });
  }

  @override
  void dispose() {
    UpdateController.I.removeListener(_onUpdate);
    _homeQ.dispose();
    _savedQ.dispose();
    super.dispose();
  }

  // ---------- التحديث ----------

  /// عند فتح التطبيق: يبحث مرة واحدة، ويُظهر «يوجد تحديث جديد» إن وُجد. بلا إنترنت لا يظهر شيء.
  Future<void> _autoCheck() async {
    if (UpdateService.autoChecked || !Platform.isAndroid && UpdateService.url == kUpdateUrl) return;
    UpdateService.autoChecked = true;
    final c = UpdateController.I;
    // نسخة منزّلة من قبل: «جاهز للتثبيت» مباشرة، وتنزيل لم يكتمل يُستكمل من حيث توقف
    await c.restore();
    if (c.ready || c.downloading) return;
    try {
      final info = await UpdateService.check();
      if (info != null && mounted && !c.downloading && !c.ready) await showUpdateSheet(context, info);
    } catch (_) {
      // بلا إنترنت: التطبيق يعمل كما هو
    }
  }

  /// اكتمل التنزيل والتطبيق في الخلفية: أول ما يرجع تظهر «التحديث جاهز للتثبيت».
  void _onUpdate() {
    final c = UpdateController.I;
    if (!c.ready || !c.promptReady || _readyShown || !mounted) return;
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) return;
    _readyShown = true;
    c.promptReady = false;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) await showUpdateReadySheet(context);
      _readyShown = false;
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  // ---------- التنقل ----------

  void _go(int i) {
    FocusScope.of(context).unfocus();
    if (i == _tab) return;
    _history
      ..remove(_tab)
      ..add(_tab);
    setState(() => _tab = i);
  }

  /// خطوة واحدة كل مرة: مسح البحث، ثم القسم السابق، ثم الموسوعة، ثم سؤال الخروج.
  Future<void> _back() async {
    final q = switch (_tab) {
      0 => _homeQ,
      1 => _savedQ,
      _ => null,
    };
    if (q != null && q.text.isNotEmpty) return q.clear();
    if (_history.isNotEmpty) return setState(() => _tab = _history.removeLast());
    if (_tab != 0) return setState(() => _tab = 0);
    final dl = UpdateController.I.downloading;
    final ok = await confirm(context, 'الخروج من التطبيق؟', dl ? 'تنزيل التحديث يستمر في الخلفية، وعند اكتماله تجد «التحديث جاهز للتثبيت».' : 'محفوظاتك باقية على جهازك.', 'خروج');
    if (!ok) return;
    if (dl) {
      // التطبيق ينتقل للخلفية بدل أن يُغلق، فيكمل التنزيل
      try {
        await _app.invokeMethod<void>('moveToBack');
        return;
      } catch (_) {}
    }
    await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (did, _) => did ? null : _back(),
    child: Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          HomeTab(query: _homeQ, openSaved: () => _go(1)),
          SavedTab(query: _savedQ),
          const BodiesTab(),
          const MoreTab(),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const UpdateStrip(),
          DecoratedBox(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: kLine)),
            ),
            child: SafeArea(
              top: false,
              child: Mid(
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.12,
                  child: Row(
                    children: [
                      for (final (i, (ic, l)) in _tabs.indexed)
                        Expanded(
                          child: Semantics(
                            selected: i == _tab,
                            button: true,
                            child: InkWell(
                              onTap: () => _go(i),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 9),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(ic, size: 23, color: i == _tab ? kBlue : kMut),
                                    const SizedBox(height: 3),
                                    Text(
                                      l,
                                      style: tx(11.5, w: i == _tab ? w6 : FontWeight.w400, c: i == _tab ? kBlue : kMut),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
