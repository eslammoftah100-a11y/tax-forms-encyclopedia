import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../forms/eta/dispute_committee.dart' show kAddableChoices;
import '../forms/arabic_words.dart' show amountText;
import '../forms/forms.dart';
import '../logic/session.dart';
import '../logic/trial.dart';
import '../ui/look.dart';
import '../ui/widgets.dart';
import 'bodies.dart';
import 'preview.dart';
import 'saved.dart';

/// اسم القسم على لسانه الجانبي.
String tabName(String g) => switch (g) {
  'النموذج المطعون عليه' => 'المطعون عليه',
  'الجهة المنظور أمامها النزاع' => 'جهة النزاع',
  'المشروعات الصغيرة' => 'المشروع الصغير',
  _ => g.replaceFirst('بيانات ', ''),
};

/// ملء نموذج: ألسنة الأقسام على الحافة، وخانات القسم المفتوح بجانبها.
class FillScreen extends StatefulWidget {
  const FillScreen({super.key, required this.def, this.edit});
  final FormDef def;
  final SavedForm? edit;
  @override
  State<FillScreen> createState() => _FillScreenState();
}

class _FillScreenState extends State<FillScreen> {
  late final FormSession _s;
  final _c = <String, TextEditingController>{};
  final _pc = PageController();
  final _fn = <String, FocusNode>{};
  final _errs = <String, String>{};
  int _sec = 0;
  late String _saved; // آخر حالة محفوظة، لمعرفة هل يوجد ما لم يُحفظ

  @override
  void initState() {
    super.initState();
    _s = FormSession(widget.def, values: widget.edit?.values);
    if (widget.edit == null) {
      final store = context.read<AppStore>();
      for (final k in _s.bodyKinds) {
        if (store.autoBody(k) case final b?) _s.applyBody(b, onlyEmpty: true);
      }
    }
    for (final i in widget.def.inputs) {
      if (!isTypedKind(i.kind)) continue;
      final c = _c[i.key] = TextEditingController(text: fv(_s.values, i.key));
      _fn[i.key] = FocusNode();
      c.addListener(() {
        // ما يُلصق أو يُملى بالصوت يُقطع عند حد الخانة على آخر كلمة كاملة
        final lim = _s.limits[i.key];
        if (lim != null && c.text.length > lim) {
          final t = clipText(c.text, lim);
          c.value = TextEditingValue(
            text: t,
            selection: TextSelection.collapsed(offset: t.length),
          );
          return;
        }
        if (_s.values[i.key] == c.text) return;
        _s.values[i.key] = c.text;
        if (_errs.remove(i.key) != null) setState(() {});
      });
    }
    _saved = _print();
  }

  String _print() => '${(_s.clean.entries.map((e) => '${e.key}=${e.value}').toList()..sort())}';
  bool get _dirty => _print() != _saved;

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    for (final f in _fn.values) {
      f.dispose();
    }
    _pc.dispose();
    super.dispose();
  }

  void _sync() {
    for (final e in _c.entries) {
      final v = fv(_s.values, e.key);
      if (e.value.text != v) e.value.text = v;
    }
    setState(() {});
  }

  Future<void> _open(int i) async {
    FocusScope.of(context).unfocus();
    if ((i - _sec).abs() > 1) {
      _pc.jumpToPage(i); // القفز البعيد بلا مرور على ما بينهما
    } else {
      await _pc.animateToPage(i, duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
    }
  }

  /// يفحص المكتوب قبل الحفظ: السبب تحت خانته، والانتقال لأول خطأ.
  Future<bool> _valid() async {
    _errs.clear();
    (int, String)? first;
    for (final (n, (_, items)) in _s.sections.indexed) {
      for (final i in items) {
        if (_s.problem(i) case final p?) {
          _errs[i.key] = p;
          first ??= (n, i.key);
        }
      }
    }
    setState(() {});
    if (first == null) return true;
    if (first.$1 != _sec) await _open(first.$1);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) _fn[first.$2]?.requestFocus();
    return false;
  }

  // ---------- الاختيارات ----------

  Future<void> _choice(FInput i) async {
    FocusScope.of(context).unfocus();
    final store = context.read<AppStore>();
    // قوائم يضيف إليها المستخدم، ويبقى ما أضافه: النماذج المطعون عليها، وجهات مخاطبة إنهاء المنازعة
    final types = (i.key == 'formType' || kAddableChoices.contains(i.key)) && i.options.isNotEmpty;
    final list = i.key == 'formType' ? 'formTypes' : 'extra_${i.key}';
    final added = store.extraChoices(list);
    final opts = [
      ...i.options,
      if (types)
        for (final x in added)
          if (!i.options.contains(x)) x,
    ];
    final r = await pickOne(context, i.label, opts, selected: fv(_s.values, i.key), add: types ? (i.key == 'formType' ? 'إضافة نموذج آخر' : 'إضافة آخر') : null);
    if (r == null || !mounted) return;
    if (types && !opts.contains(r)) await act(context, () => store.setSetting(list, [...added, r]), done: 'تم إضافة النموذج إلى القائمة', failed: 'لم يُضف النموذج إلى القائمة');
    if (mounted) setState(() => _s.choose(i.key, r));
  }

  Future<void> _multi(FInput i) async {
    FocusScope.of(context).unfocus();
    final r = await pickMany(context, i.label, i.options, [for (final x in (_s.values[i.key] as List? ?? const [])) '$x']);
    if (r != null && mounted) setState(() => _s.values[i.key] = r);
  }

  void _setDate(String key, DateTime? d) {
    final day = _s.setDate(key, d);
    if (day != null) _c[day]?.text = fv(_s.values, day);
    setState(() {});
  }

  Future<void> _date(FInput i) async {
    FocusScope.of(context).unfocus();
    final p = fv(_s.values, i.key).split('/').map(int.tryParse).toList(), now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: p.length == 3 && !p.contains(null) ? DateTime(p[2]!, p[1]!, p[0]!) : now,
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year + 20, 12, 31),
      helpText: i.label,
    );
    if (d != null && mounted) _setDate(i.key, d);
  }

  // ---------- الجهات ----------

  Future<void> _body(BodyKind k) async {
    FocusScope.of(context).unfocus();
    final list = context.read<AppStore>().bodiesOf(k);
    Body? b;
    if (list.isEmpty) {
      b = await push<Body>(context, BodyEdit(kind: k));
    } else if (list.length == 1) {
      b = list.single;
    } else {
      final names = [for (final x in list) x.name];
      final r = await pickOne(context, k.title, names);
      b = r == null ? null : list[names.indexOf(r)];
    }
    if (b == null || !mounted) return;
    // ما كتبه المستخدم بنفسه لا يُستبدل قبل سؤاله
    if (_s.wouldReplace(b) && !await confirm(context, 'استبدال المكتوب؟', 'في الخانات بيانات كتبتها، وستحل محلها بيانات «${b.name}».', 'استبدال')) return;
    if (!mounted) return;
    _s.applyBody(b);
    _sync();
    toast(context, 'تم ملء بيانات «${b.name}»');
  }

  // ---------- الإخراج ----------

  void _preview() {
    FocusScope.of(context).unfocus();
    final v = _s.clean;
    showPreview(context, widget.def, v, savedTitle(widget.def, v));
  }

  // ---------- التجربة ----------

  int _variant = 0;
  String? _trialPrint;

  /// نسخ التجربة فقط: يملأ كل الخانات ببيانات وهمية بالحد الأقصى. كل ضغطة تبدّل الاختيارات.
  Future<void> _trial() async {
    FocusScope.of(context).unfocus();
    if (_s.clean.isNotEmpty && _print() != _trialPrint && !await confirm(context, 'استبدال المكتوب؟', 'كل ما في النموذج الآن تحل محله بيانات وهمية.', 'استبدال')) return;
    if (!mounted) return;
    _s.values
      ..clear()
      ..addAll(trialValues(widget.def, variant: _variant++));
    _sync();
    _trialPrint = _print();
    toast(context, 'تم ملء كل الأقسام ببيانات وهمية. اضغط «معاينة» لترى الشكل.');
  }

  Future<bool> _save({bool open = true}) async {
    FocusScope.of(context).unfocus();
    final v = _s.clean;
    if (v.isEmpty) {
      toast(context, 'النموذج فارغ. اكتب خانة واحدة على الأقل ليُحفظ.');
      return false;
    }
    if (!await _valid() || !mounted) return false;
    if (!await confirmRecipients(context, widget.def, v, 'حفظ') || !mounted) return false;
    final now = DateTime.now(), store = context.read<AppStore>();
    final f = SavedForm(id: widget.edit?.id ?? AppStore.newId(), formId: widget.def.id, title: savedTitle(widget.def, v), values: v, createdAt: widget.edit?.createdAt ?? now, updatedAt: now);
    try {
      await store.saveForm(f);
    } catch (_) {
      if (mounted) toast(context, 'لم يُحفظ النموذج. تأكد من وجود مساحة على الجهاز وحاول مرة أخرى.');
      return false;
    }
    _saved = _print();
    if (!mounted) return true;
    toast(context, widget.edit != null ? 'تم حفظ التعديل' : 'تم الحفظ على جهازك');
    if (open) {
      final nav = Navigator.of(context);
      if (widget.edit != null) {
        nav.pop();
      } else {
        nav.pushReplacement(MaterialPageRoute<void>(builder: (_) => SavedScreen(f.id)));
      }
    }
    return true;
  }

  Future<void> _leave() async {
    if (!_dirty) return Navigator.of(context).pop();
    final r = await askLeave(context, 'تحفظ النموذج قبل الخروج؟');
    if (r == null || !mounted) return;
    if (r == 'save' && !await _save(open: false)) return;
    _saved = _print();
    if (mounted) Navigator.of(context).pop();
  }

  // ---------- الواجهة ----------

  Widget _field(FInput i, bool last) {
    final v = fv(_s.values, i.key);
    switch (i.kind) {
      case FKind.choice:
        return PickField(key: ValueKey(i.key), label: i.label, value: v, hint: 'اختر', onTap: () => _choice(i), onClear: () => setState(() => _s.choose(i.key, null)));
      case FKind.multi:
        return PickField(key: ValueKey(i.key), label: i.label, value: v, hint: 'اختر واحداً أو أكثر', onTap: () => _multi(i), onClear: () => setState(() => _s.values.remove(i.key)));
      case FKind.date:
        return PickField(key: ValueKey(i.key), label: i.label, value: v, hint: 'اختر التاريخ', icon: Icons.calendar_today_outlined, onTap: () => _date(i), onClear: () => _setDate(i.key, null));
      default:
        return LineField(
          key: ValueKey(i.key),
          label: i.label,
          controller: _c[i.key]!,
          focusNode: _fn[i.key],
          error: _errs[i.key],
          echo: widget.def.amountWords.any((w) => w.amountKey == i.key) ? amountText : null,
          limit: _s.limits[i.key],
          rule: inputRule(i),
          long: i.kind == FKind.long,
          next: !last,
          hint: i.hint.isNotEmpty ? i.hint : (i.kind == FKind.dayMonth ? 'يوم/شهر، مثل 1/7' : (i.kind == FKind.year ? 'مثل 2020' : '')),
        );
    }
  }

  Widget _page(List<(String, List<FInput>)> secs, int at) {
    final (name, items) = secs[at];
    final kinds = {
      for (final i in items)
        if (i.key != 'office' && i.key != 'committee') ?_s.kindOfKey(i.key),
    };
    final next = at + 1 < secs.length ? secs[at + 1].$1 : null;
    return SingleChildScrollView(
      key: PageStorageKey(name),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 18, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            name,
            style: tx(18.5, w: w7, c: kBlue),
          ),
          const SizedBox(height: 12),
          if (kTrial) _TrialChip(onTap: _trial),
          for (final k in kinds) _BodyChip(kind: k, onTap: () => _body(k)),
          for (final (n, i) in items.indexed) _field(i, n == items.length - 1),
          if (next != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => _open(at + 1),
                style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4)),
                iconAlignment: IconAlignment.end,
                icon: Icon(Icons.arrow_forward_rounded, size: 19, color: kBlue),
                label: Text(
                  'التالي: ${tabName(next)}',
                  style: tx(14, w: w6, c: kBlue),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final secs = _s.sections;
    if (_sec >= secs.length) _sec = secs.length - 1;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (did, _) => did ? null : _leave(),
      child: Scaffold(
        bottomNavigationBar: BottomBar([
          Expanded(
            child: MainBtn('معاينة', icon: Icons.visibility_outlined, outline: true, onTap: _preview),
          ),
          const SizedBox(width: 12),
          Expanded(child: MainBtn('حفظ على الجهاز', onTap: _save)),
        ]),
        body: Column(
          children: [
            PageHead(widget.def.title, sub: widget.edit == null ? widget.def.formNo : 'تعديل نموذج محفوظ', showEmblem: false),
            Expanded(
              child: Mid(
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Rail(secs: secs, on: _sec, session: _s, onTap: _open),
                    Expanded(
                      child: ColoredBox(
                        color: kCard,
                        // الأقسام تُقلَّب بالسحب أيضاً: لليمين يذهب للتالي
                        child: PageView.builder(
                          controller: _pc,
                          itemCount: secs.length,
                          onPageChanged: (i) {
                            FocusScope.of(context).unfocus();
                            setState(() => _sec = i);
                          },
                          itemBuilder: (_, i) => _page(secs, i),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ألسنة الأقسام. تحت الرقم نقطة خضراء حين تُملأ خانات القسم كلها.
class _Rail extends StatefulWidget {
  const _Rail({required this.secs, required this.on, required this.session, required this.onTap});
  final List<(String, List<FInput>)> secs;
  final int on;
  final FormSession session;
  final ValueChanged<int> onTap;
  @override
  State<_Rail> createState() => _RailState();
}

class _RailState extends State<_Rail> {
  final _onKey = GlobalKey();
  @override
  Widget build(BuildContext context) {
    final _Rail(:secs, :on, :session, :onTap) = widget;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = _onKey.currentContext;
      if (c != null && c.mounted) Scrollable.ensureVisible(c, alignment: 0.5, duration: const Duration(milliseconds: 200));
    });
    final off = Look.of(context).rail, onBlue = onFill(kBlue);
    return SizedBox(
      width: 66,
      // اللسان ضيق: خطه لا يكبر إلا قليلاً حتى لا تنقسم الكلمة
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.08,
        child: ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 16),
          children: [
            for (final (i, (g, items)) in secs.indexed)
              Padding(
                key: i == on ? _onKey : null,
                padding: EdgeInsetsDirectional.only(bottom: 6, end: i == on ? 0 : 7),
                child: Semantics(
                  selected: i == on,
                  button: true,
                  child: Material(
                    color: i == on ? kBlue : off,
                    borderRadius: const BorderRadiusDirectional.horizontal(end: Radius.circular(12)).resolve(Directionality.of(context)),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => onTap(i),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 66),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 7),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '${i + 1}',
                                    style: tx(16.5, w: w7, c: i == on ? onBlue : kBlue, h: 1.2),
                                  ),
                                  if (session.filledIn(items) == items.length)
                                    Padding(
                                      padding: EdgeInsetsDirectional.only(start: 3),
                                      child: Icon(Icons.check_circle_rounded, size: 13, color: i == on ? onBlue : kGreen),
                                    ),
                                ],
                              ),
                              Text(
                                tabName(g),
                                style: tx(10.3, c: i == on ? onBlue : kMut, h: 1.3),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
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
}

/// يظهر في نسخ التجربة وحدها ([kTrial]).
class _TrialChip extends StatelessWidget {
  const _TrialChip({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        side: BorderSide(color: kDots),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      icon: Icon(Icons.science_outlined, size: 20, color: kMut),
      label: Text(
        'تجربة: املأ النموذج كله ببيانات وهمية',
        style: tx(12.6, w: w5, c: kMut),
      ),
    ),
  );
}

/// ملء خانات القسم من جهة سجلها المستخدم لنفسه، أو تسجيلها أول مرة.
class _BodyChip extends StatelessWidget {
  const _BodyChip({required this.kind, required this.onTap});
  final BodyKind kind;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final n = context.watch<AppStore>().bodiesOf(kind).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: kSoft,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(n == 0 ? Icons.add_rounded : Icons.playlist_add_check_rounded, size: 20, color: kGreenInk),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    n == 0 ? 'سجّل ${kind == BodyKind.agent ? 'بياناتك' : 'جهتك'} مرة واحدة لتنزل هنا (${kind.title})' : 'املأ من جهاتي: ${kind.title}',
                    style: tx(12.6, w: w5, c: kGreenInk),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
