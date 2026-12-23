import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/store.dart';
import '../services/update_service.dart';
import '../ui/look.dart';
import '../ui/swipe.dart';
import '../ui/update_sheet.dart';
import '../ui/widgets.dart';
import 'bodies.dart';
import 'home.dart';
import 'more.dart';
import 'saved.dart';

/// الأقسام الأربعة: الموسوعة، المحفوظات، جهاتي، المزيد. التنقل بالضغط على الأيقونة أو بسحب الشاشة
/// يميناً ويساراً (طلبه 2026-12-24 00:25، لهذا التطبيق وحده): الصفحة والتظليل الأخضر يتبعان الإصبع.
class Shell extends StatefulWidget {
  const Shell({super.key, this.tab = 0, this.filter});
  final int tab;
  final SavedFilter? filter; // للاختبار والصور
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
  late final PageController _pages = PageController(initialPage: widget.tab, keepPage: false);
  late final _savedF = widget.filter ?? SavedFilter();
  bool _moving = false; // انتقال بالضغط أو بالرجوع، لا بالإصبع
  int _move = 0;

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
    _pages.dispose();
    _homeQ.dispose();
    _savedQ.dispose();
    _savedF.dispose();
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
    _remember();
    _show(i);
  }

  void _remember() => _history
    ..remove(_tab)
    ..add(_tab);

  /// ينتقل إلى القسم [i] بالحركة نفسها التي للسحب.
  void _show(int i) {
    _savedF.close();
    setState(() => _tab = i);
    if (!_pages.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) return _pages.jumpToPage(i);
    final n = ++_move;
    _moving = true;
    _pages.animateToPage(i, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic).whenComplete(() {
      if (n != _move) return; // بدأ انتقال أحدث
      _moving = false;
      _settled();
    });
  }

  /// استقرت الصفحة بالسحب: القسم الظاهر هو المختار، والسابق يُحفظ لزر الرجوع.
  void _settled() {
    if (!mounted || _moving || !_pages.hasClients) return;
    final i = _pages.page!.round();
    if (i == _tab) return;
    FocusScope.of(context).unfocus();
    HapticFeedback.selectionClick();
    _remember();
    _savedF.close();
    setState(() => _tab = i);
  }

  /// خطوة واحدة كل مرة: مسح البحث أو الفلتر، ثم القسم السابق، ثم الموسوعة، ثم سؤال الخروج.
  Future<void> _back() async {
    if (_tab == 0 && _homeQ.text.isNotEmpty) return _homeQ.clear();
    if (_tab == 1 && _savedF.back(_savedQ)) return;
    if (_history.isNotEmpty) return _show(_history.removeLast());
    if (_tab != 0) return _show(0);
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
      body: PageView(
        controller: _pages,
        onPageChanged: (_) => _settled(),
        children: [
          KeepAlivePage(HomeTab(query: _homeQ, openSaved: () => _go(1))),
          KeepAlivePage(SavedTab(query: _savedQ, filter: _savedF)),
          const KeepAlivePage(BodiesTab()),
          const KeepAlivePage(MoreTab()),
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
                  child: AnimatedBuilder(animation: _pages, builder: (context, _) => _bar(_pages.hasClients && _pages.position.haveDimensions ? _pages.page! : _tab.toDouble())),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  /// شريط الأقسام: مستطيل أخضر مظلل ينزلق مع الإصبع من أيقونة لأيقونة، ولون كل أيقونة بقدر قربه منها.
  Widget _bar(double at) => Stack(
    children: [
      Positioned.fill(
        child: Align(
          alignment: AlignmentDirectional(-1 + 2 * at / (_tabs.length - 1), -1),
          child: FractionallySizedBox(
            widthFactor: 1 / _tabs.length,
            child: Center(
              heightFactor: 1,
              child: Container(
                key: const ValueKey('tab-mark'),
                width: 58,
                height: 31,
                margin: const EdgeInsets.only(top: 6),
                decoration: BoxDecoration(
                  color: kGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(15.5),
                  border: Border.all(color: kGreen, width: 1.5),
                ),
              ),
            ),
          ),
        ),
      ),
      Row(
        children: [
          for (final (i, (ic, l)) in _tabs.indexed)
            Expanded(
              child: Semantics(
                selected: i == _tab,
                button: true,
                child: InkWell(
                  onTap: () => _go(i),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(ic, size: 23, color: _tint(i, at)),
                        const SizedBox(height: 6),
                        Text(
                          l,
                          style: tx(11.5, w: i == at.round() ? w6 : FontWeight.w400, c: _tint(i, at)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ],
  );

  Color _tint(int i, double at) => Color.lerp(kGreenInk, kMut, (i - at).abs().clamp(0.0, 1.0))!;
}
