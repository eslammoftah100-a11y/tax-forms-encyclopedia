/// عناصر الواجهة المشتركة.
library;

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../forms/forms.dart';
import '../logic/search.dart';
import '../services/speech.dart';
import 'look.dart';

Future<T?> push<T>(BuildContext c, Widget w) => Navigator.of(c).push<T>(MaterialPageRoute(builder: (_) => w));

/// رسالة قصيرة. ما يبدأ بـ«تم» تسبقه علامة ✓.
void toast(BuildContext c, String t) => _toast(ScaffoldMessenger.of(c), t);

/// قاعدته 2026-12-24 00:39: كل إجراء بعده «تم…»، ولو تعذر فالسبب، ولا تُقال «تم» قبل اكتماله.
/// الرسالة تظهر ولو أُغلقت الشاشة قبل اكتمال الإجراء.
Future<bool> act(BuildContext c, Future<void> Function() job, {required String done, required String failed}) async {
  final m = ScaffoldMessenger.of(c);
  try {
    await job();
  } catch (_) {
    _toast(m, '$failed. تأكد من وجود مساحة على الجهاز وحاول مرة أخرى.');
    return false;
  }
  _toast(m, done);
  return true;
}

void _toast(ScaffoldMessengerState m, String t) {
  if (!m.mounted) return;
  m
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 3),
        content: Row(
          children: [
            if (t.startsWith('تم '))
              Padding(
                padding: EdgeInsetsDirectional.only(end: 9),
                child: Icon(Icons.check_circle_rounded, color: Look.cur.night ? const Color(0xFF00862B) : const Color(0xFF3CCB66), size: 21),
              ),
            Expanded(child: Text(t)),
          ],
        ),
      ),
    );
}

String countOf(int n) => n == 0 ? 'لا نماذج' : (n == 1 ? 'نموذج واحد' : (n == 2 ? 'نموذجان' : (n <= 10 ? '$n نماذج' : '$n نموذجاً')));

String dmy(DateTime d) => '${d.day}/${d.month}/${d.year}';

/// يوسّط المحتوى ويحدّ عرضه على الشاشات الواسعة.
class Mid extends StatelessWidget {
  const Mid(this.child, {super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: kMaxWidth),
      child: child,
    ),
  );
}

/// رأس الشاشات الداخلية: رجوع، عنوان، وسطر تحته، وشعار المصلحة صغيراً أعلى اليسار.
class PageHead extends StatelessWidget {
  const PageHead(this.title, {super.key, this.sub = '', this.actions = const [], this.showEmblem = true, this.back = true, this.tm = false});
  final String title, sub;
  final List<Widget> actions;
  final bool showEmblem, back, tm;
  @override
  Widget build(BuildContext context) {
    final l = Look.of(context);
    return HeadBack(
      child: SafeArea(
        bottom: false,
        child: Mid(
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(back ? 6 : 20, 10, 16, 12),
            child: Row(
              children: [
                if (back)
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: Icon(Icons.arrow_back_rounded, color: l.headInk),
                    tooltip: 'رجوع',
                  ),
                if (back) const SizedBox(width: 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (tm)
                        NameTm(title, tx(20, w: w7, c: l.headTitle, h: 1.35))
                      else
                        Text(
                          title,
                          style: tx(back ? 16 : 20, w: w7, c: back ? l.headInk : l.headTitle, h: 1.35),
                        ),
                      if (sub.isNotEmpty) Text(sub, style: tx(12, c: l.headMut)),
                    ],
                  ),
                ),
                ...actions,
                if (showEmblem) Padding(padding: const EdgeInsetsDirectional.only(start: 10), child: Emblem(back ? 38 : 46)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// زر أساسي. ضغطة ثانية قبل انتهاء الأولى لا تفعل شيئاً، فلا يتكرر الحفظ.
class MainBtn extends StatefulWidget {
  const MainBtn(this.label, {super.key, required this.onTap, this.icon, this.outline = false, this.color});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool outline;
  final Color? color;
  @override
  State<MainBtn> createState() => _MainBtnState();
}

class _MainBtnState extends State<MainBtn> {
  bool _busy = false;

  Future<void> _run() async {
    if (_busy) return;
    _busy = true;
    try {
      final r = (widget.onTap as dynamic)();
      if (r is Future) await r;
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final MainBtn(:label, :onTap, :icon, :outline) = widget;
    final color = widget.color ?? kBlue, back = outline ? kCard : (onTap == null ? kDots : color);
    final fg = outline ? color : onFill(back);
    return SizedBox(
      height: 50,
      child: Material(
        color: back,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: outline ? BorderSide(color: color, width: 1.4) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap == null ? null : _run,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[Icon(icon, size: 20, color: fg), const SizedBox(width: 8)],
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: tx(15, w: w6, c: fg),
                      maxLines: 1,
                    ),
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

/// شريط الأزرار الثابت أسفل الشاشة.
class BottomBar extends StatelessWidget {
  const BottomBar(this.children, {super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: kCard,
      border: Border(top: BorderSide(color: kLine)),
    ),
    child: SafeArea(
      top: false,
      child: Mid(
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(children: children),
        ),
      ),
    ),
  );
}

/// سطر نقط كسطور النماذج، ويصير خطاً أزرق عند الكتابة.
class DotLine extends CustomPainter {
  const DotLine(this.color, {this.solid = false});
  final Color color;
  final bool solid;
  @override
  void paint(Canvas k, Size s) {
    final p = Paint()..color = color;
    if (solid) {
      k.drawRect(Rect.fromLTWH(0, 0.6, s.width, 1.8), p);
      return;
    }
    for (var x = 1.0; x < s.width; x += 4.6) {
      k.drawCircle(Offset(x, 1.5), 0.95, p);
    }
  }

  @override
  bool shouldRepaint(DotLine o) => o.color != color || o.solid != solid;
}

/// أرقام فقط: يحوّل الأرقام العربية إلى المقابلة لها ويحذف غيرها، والمؤشر يبقى مكانه.
class DigitsFormatter extends TextInputFormatter {
  DigitsFormatter({this.decimal = false, this.extra = ''});
  final bool decimal;
  final String extra;
  String _clean(String t) {
    final b = StringBuffer();
    var dot = false;
    for (final r in t.runes) {
      var c = String.fromCharCode(r);
      if (r >= 0x660 && r <= 0x669) c = '${r - 0x660}';
      if (r >= 0x6F0 && r <= 0x6F9) c = '${r - 0x6F0}';
      if (c == '٫') c = '.';
      if (RegExp('[0-9]').hasMatch(c) || extra.contains(c)) {
        b.write(c);
      } else if (decimal && c == '.' && !dot) {
        dot = true;
        b.write(c);
      }
    }
    return '$b';
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) {
    final t = _clean(n.text);
    if (t == n.text) return n;
    final at = n.selection.isValid ? _clean(n.text.substring(0, n.selection.end.clamp(0, n.text.length))).length : t.length;
    return TextEditingValue(
      text: t,
      selection: TextSelection.collapsed(offset: at.clamp(0, t.length)),
    );
  }
}

/// خانة كتابة بعنوان وعداد حروف، على سطر نقط كالنموذج.
class LineField extends StatefulWidget {
  const LineField({
    super.key,
    required this.label,
    required this.controller,
    this.limit,
    this.rule = const FInputRule(),
    this.long = false,
    this.hint = '',
    this.error,
    this.focusNode,
    this.next = true,
    this.mic = true,
    this.echo,
  });
  final String label, hint;
  final TextEditingController controller;
  final int? limit;
  final FInputRule rule;
  final bool long, next;
  final String Function(String)? echo; // سطر يُحسب من المكتوب (المبلغ بالحروف)، ويظهر بعد مغادرة الخانة فقط
  final bool mic; // زر الكتابة بالصوت في خانات الكلام، وليس الأرقام
  final String? error;
  final FocusNode? focusNode;
  @override
  State<LineField> createState() => _LineFieldState();
}

class _LineFieldState extends State<LineField> {
  late final FocusNode _f = widget.focusNode ?? FocusNode();
  @override
  void initState() {
    super.initState();
    _f.addListener(_re);
  }

  void _re() => setState(() {});

  @override
  void dispose() {
    // بعد الإطار: التنبيه أثناء التفكيك ممنوع
    final me = this;
    scheduleMicrotask(() => Speech.instance.stop(me));
    _f.removeListener(_re);
    if (widget.focusNode == null) _f.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final on = _f.hasFocus, r = widget.rule, lim = widget.limit;
    final short = lim != null && lim < 4000;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.label,
                  style: tx(12.5, c: on ? kBlue : kMut, w: on ? w6 : FontWeight.w400),
                ),
              ),
              if (short)
                ValueListenableBuilder(
                  valueListenable: widget.controller,
                  builder: (_, v, _) => Text(
                    '${v.text.length} / $lim',
                    style: tx(11, c: v.text.length >= lim ? kGreenInk : kMut, w: v.text.length >= lim ? w6 : FontWeight.w400),
                    textDirection: TextDirection.rtl,
                  ),
                ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                // قبل الكتابة لا تمسك الخانة حركة الإصبع، فيقلب السحب القسم حتى لو بدأ من فوقها
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: on ? null : _f.requestFocus,
                  child: IgnorePointer(
                    ignoring: !on,
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _f,
                      style: tx(16, w: w5),
                      minLines: widget.long ? 3 : 1,
                      maxLines: widget.long || !r.digits ? null : 1, // الكلام الطويل يظهر كاملاً ولو على سطرين
                      maxLength: short ? lim : null,
                      keyboardType: r.digits
                          ? (r.decimal || r.extra.isNotEmpty ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.number)
                          : (widget.long ? TextInputType.multiline : TextInputType.text),
                      textInputAction: widget.long ? TextInputAction.newline : (widget.next ? TextInputAction.next : TextInputAction.done),
                      inputFormatters: [if (r.digits) DigitsFormatter(decimal: r.decimal, extra: r.extra) else if (!widget.long) FilteringTextInputFormatter.singleLineFormatter],
                      textAlign: TextAlign.right,
                      textDirection: r.digits ? TextDirection.ltr : TextDirection.rtl,
                      // بيانات الممولين لا تتعلمها لوحة المفاتيح ولا تقترحها في نموذج آخر
                      enableIMEPersonalizedLearning: false,
                      autofillHints: null,
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        counterText: '',
                        contentPadding: const EdgeInsets.symmetric(vertical: 7),
                        hintText: widget.hint.isEmpty ? null : widget.hint,
                        hintStyle: tx(13, c: kMut),
                        hintTextDirection: TextDirection.rtl,
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.mic && !r.digits) MicButton(owner: this, controller: widget.controller),
            ],
          ),
          SizedBox(
            height: 3,
            child: CustomPaint(painter: DotLine(widget.error != null ? kRed : (on ? kBlue : kDots), solid: on || widget.error != null)),
          ),
          if (widget.echo != null && !on)
            ValueListenableBuilder(
              valueListenable: widget.controller,
              builder: (_, v, _) {
                final t = widget.echo!(v.text);
                return t.isEmpty
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          t,
                          style: tx(12.8, w: w5, c: kGreenInk, h: 1.6),
                        ),
                      );
              },
            ),
          if (widget.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(widget.error!, style: tx(12, c: kRed)),
            ),
        ],
      ),
    );
  }
}

/// زر الكتابة بالصوت: يضيف الكلام بعد المكتوب. أثناء الاستماع أحمر وحوله موجة تكبر مع الصوت.
class MicButton extends StatelessWidget {
  const MicButton({super.key, required this.owner, required this.controller});
  final Object owner;
  final TextEditingController controller;

  Future<void> _tap(BuildContext context) async {
    final base = controller.text, gap = base.isEmpty || base.endsWith(' ') || base.endsWith('\n') ? '' : ' ';
    final err = await Speech.instance.toggle(owner, (t) {
      if (t.isEmpty || !context.mounted) return;
      controller.text = '$base$gap$t';
      controller.selection = TextSelection.collapsed(offset: controller.text.length);
    });
    if (err != null && context.mounted) toast(context, err);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Speech.instance,
    builder: (context, _) {
      final live = Speech.instance.isListening(owner);
      return Semantics(
        button: true,
        label: live ? 'إيقاف الاستماع' : 'الكتابة بالصوت',
        child: InkResponse(
          onTap: () => _tap(context),
          radius: 24,
          child: SizedBox(
            width: 42,
            height: 38,
            child: ValueListenableBuilder(
              valueListenable: Speech.instance.level,
              builder: (_, lv, _) => Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: live ? kRed : Colors.transparent,
                    shape: BoxShape.circle,
                    boxShadow: live ? [BoxShadow(color: kRed.withValues(alpha: 0.27), spreadRadius: 3 + 7 * lv)] : const [],
                  ),
                  child: Icon(Icons.mic_none_rounded, size: 21, color: live ? onFill(kRed) : kBlue),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// خانة اختيار (قائمة أو تاريخ).
class PickField extends StatelessWidget {
  const PickField({super.key, required this.label, required this.value, required this.hint, required this.onTap, this.icon = Icons.keyboard_arrow_down_rounded, this.onClear});
  final String label, value, hint;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: tx(12.5, c: kMut)),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value.isEmpty ? hint : value,
                    style: value.isEmpty ? tx(14, c: kMut) : tx(16, w: w5),
                  ),
                ),
                if (value.isNotEmpty && onClear != null)
                  IconButton(
                    onPressed: onClear,
                    icon: Icon(Icons.close_rounded, size: 19, color: kMut),
                    tooltip: 'مسح',
                    visualDensity: VisualDensity.compact,
                  ),
                Icon(icon, color: kBlue, size: 22),
              ],
            ),
          ),
          SizedBox(height: 3, child: CustomPaint(painter: DotLine(kDots))),
        ],
      ),
    ),
  );
}

/// ورقة سفلية بعنوان.
Future<T?> sheet<T>(BuildContext c, String title, Widget Function(BuildContext) body, {String sub = '', bool dismissible = true}) => showModalBottomSheet<T>(
  context: c,
  isDismissible: dismissible,
  enableDrag: dismissible,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent, // السطح من الداخل، فيتبع الشكل ولو تغير والورقة مفتوحة
  elevation: 0,
  constraints: const BoxConstraints(maxWidth: kMaxWidth),
  builder: (c) => Material(
    color: kCard,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
    child: Padding(
      padding: EdgeInsets.fromLTRB(20, 18, 20, 16 + MediaQuery.viewInsetsOf(c).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: tx(16, w: w7, c: kBlue),
          ),
          if (sub.isNotEmpty) Text(sub, style: tx(12.5, c: kMut)),
          const SizedBox(height: 8),
          Flexible(child: SingleChildScrollView(child: body(c))),
        ],
      ),
    ),
  ),
);

/// اختيار واحد من قائمة. [add] سطر إضافة قيمة جديدة.
Future<String?> pickOne(BuildContext c, String title, List<String> options, {String selected = '', String? add}) async {
  final r = await sheet<String>(
    c,
    title,
    (c) => Column(
      children: [
        for (final o in options) _SheetRow(o, icon: o == selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, on: o == selected, onTap: () => Navigator.pop(c, o)),
        if (add != null) _SheetRow(add, icon: Icons.add_rounded, on: true, onTap: () => Navigator.pop(c, '\u0000')),
      ],
    ),
  );
  if (r != '\u0000' || !c.mounted) return r;
  return askText(c, add!);
}

Future<List<String>?> pickMany(BuildContext c, String title, List<String> options, List<String> selected) {
  final cur = {...selected};
  return sheet<List<String>>(
    c,
    title,
    (c) => StatefulBuilder(
      builder: (c, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final o in options)
            _SheetRow(
              o,
              icon: cur.contains(o) ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
              on: cur.contains(o),
              onTap: () => set(() => cur.contains(o) ? cur.remove(o) : cur.add(o)),
            ),
          const SizedBox(height: 12),
          MainBtn(
            'تم',
            onTap: () => Navigator.pop(c, [
              for (final o in options)
                if (cur.contains(o)) o,
            ]),
          ),
        ],
      ),
    ),
  );
}

class _SheetRow extends StatelessWidget {
  const _SheetRow(this.t, {required this.icon, required this.on, required this.onTap});
  final String t;
  final IconData icon;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: on ? kBlue : kMut, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(t, style: tx(14.5, w: on ? w6 : FontWeight.w400)),
          ),
        ],
      ),
    ),
  );
}

Future<String?> askText(BuildContext c, String title, {String initial = '', String label = ''}) async {
  final t = TextEditingController(text: initial);
  final r = await sheet<String>(
    c,
    title,
    (c) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LineField(label: label.isEmpty ? title : label, controller: t, next: false),
        MainBtn('حفظ', onTap: () => Navigator.pop(c, t.text.trim())),
      ],
    ),
  );
  return r == null || r.isEmpty ? null : r;
}

/// سؤال تأكيد قبل خطوة لا رجوع فيها.
Future<bool> confirm(BuildContext c, String title, String text, String yes, {bool danger = false}) async =>
    await sheet<bool>(
      c,
      title,
      (c) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(text, style: tx(14, c: kInk, h: 1.6)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: MainBtn('إلغاء', outline: true, onTap: () => Navigator.pop(c, false))),
              const SizedBox(width: 12),
              Expanded(
                child: MainBtn(yes, color: danger ? kRed : kBlue, onTap: () => Navigator.pop(c, true)),
              ),
            ],
          ),
        ],
      ),
    ) ??
    false;

/// الخروج من شاشة فيها ما لم يُحفظ: 'save' أو 'drop'، أو null للبقاء فيها.
Future<String?> askLeave(BuildContext context, String title) => sheet<String>(
  context,
  title,
  (c) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('ما كتبته لم يُحفظ بعد.', style: tx(14)),
      const SizedBox(height: 16),
      MainBtn('حفظ وخروج', onTap: () => Navigator.pop(c, 'save')),
      const SizedBox(height: 10),
      MainBtn('خروج بلا حفظ', outline: true, color: kRed, onTap: () => Navigator.pop(c, 'drop')),
    ],
  ),
);

/// شاشة فيها ما يُكتب ثم يُحفظ: الرجوع منها يسأل أولاً لو تغيّر شيء.
class LeaveGuard extends StatelessWidget {
  const LeaveGuard({super.key, required this.dirty, required this.title, required this.save, required this.child});
  final bool Function() dirty;
  final String title;
  final Future<void> Function() save; // يحفظ ويغلق الشاشة
  final Widget child;
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (did, _) async {
      if (did) return;
      final r = dirty() ? await askLeave(context, title) : 'drop';
      if (r == null || !context.mounted) return;
      r == 'save' ? await save() : Navigator.of(context).pop();
    },
    child: child,
  );
}

/// ينفذ مهمة مع مؤشر انتظار.
Future<T?> busy<T>(BuildContext context, String msg, Future<T> Function() job) async {
  final nav = Navigator.of(context, rootNavigator: true);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: Center(
        child: Material(
          color: kCard,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: kBlue, strokeWidth: 3),
                const SizedBox(height: 14),
                Text(msg, style: tx(13.5)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  try {
    return await job();
  } finally {
    nav.pop();
  }
}

/// حالة فارغة: ما الشاشة، وما الخطوة.
class EmptyNote extends StatelessWidget {
  const EmptyNote(this.icon, this.title, this.text, {super.key, this.button});
  final IconData icon;
  final String title, text;
  final Widget? button;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(32, 56, 32, 24),
    child: Column(
      children: [
        Icon(icon, size: 44, color: kDots),
        const SizedBox(height: 14),
        Text(
          title,
          style: tx(16, w: w6),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          text,
          style: tx(13.2, c: kMut, h: 1.6),
          textAlign: TextAlign.center,
        ),
        if (button != null) ...[const SizedBox(height: 18), button!],
      ],
    ),
  );
}

/// سطر في قائمة: أيقونة، عنوان، وسطر تحته.
class RowTile extends StatelessWidget {
  const RowTile({super.key, required this.icon, required this.title, this.sub = '', this.name = '', this.onTap, this.trailing, this.iconColor, this.dim = false, this.hit = '', this.value = ''});
  final IconData icon;
  final String title, sub;
  final String name; // بين العنوان و[sub]، كاملاً ولو على أكثر من سطر
  final String hit; // كلمات البحث، تُبرز في النص
  final String value; // قيمة قصيرة في آخر السطر
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? iconColor;
  final bool dim;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      decoration: BoxDecoration(
        color: kCard,
        border: Border(bottom: BorderSide(color: kLine)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      child: Row(
        children: [
          Icon(icon, color: dim ? kDots : iconColor ?? kBlue, size: 25),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HitText(title, hit, tx(14.2, w: w5, c: dim ? kMut : kInk)),
                if (name.isNotEmpty) HitText(name, hit, tx(12.4, c: kInk)),
                if (sub.isNotEmpty) HitText(sub, hit, tx(12, c: kMut)),
              ],
            ),
          ),
          if (value.isNotEmpty)
            Container(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.34),
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: Text(
                value,
                style: tx(12, c: kMut),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!] else if (onTap != null) Icon(Icons.chevron_right_rounded, color: kDots, size: 22),
        ],
      ),
    ),
  );
}

/// نص يُبرز فيه المطابق للبحث.
class HitText extends StatelessWidget {
  const HitText(this.text, this.query, this.style, {super.key});
  final String text, query;
  final TextStyle style;
  @override
  Widget build(BuildContext context) {
    final r = query.trim().isEmpty ? const <(int, int)>[] : hitRanges(text, query);
    if (r.isEmpty) return Text(text, style: style);
    var at = 0;
    return Text.rich(
      TextSpan(
        children: [
          for (final (a, b) in r) ...[
            TextSpan(text: text.substring(at, a)),
            TextSpan(
              text: text.substring(a, at = b),
              style: TextStyle(backgroundColor: kHit, color: kInk, fontWeight: w7),
            ),
          ],
          TextSpan(text: text.substring(at)),
        ],
      ),
      style: style,
    );
  }
}

/// زر الحذف: سلة في آخر سطر القائمة أو أعلى الشاشة، ولا يحذف قبل [confirm]. (لا حذف بالسحب: السحب ينقل بين الأقسام.)
class DeleteBtn extends StatelessWidget {
  const DeleteBtn(this.tip, {super.key, required this.onTap, this.color});
  final String tip;
  final VoidCallback onTap;
  final Color? color;
  @override
  Widget build(BuildContext context) => IconButton(
    icon: Icon(Icons.delete_outline_rounded, color: color ?? kMut, size: 23),
    tooltip: tip,
    onPressed: onTap,
  );
}

/// خانة بحث.
class SearchBox extends StatelessWidget {
  const SearchBox({super.key, required this.controller, required this.hint});
  final TextEditingController controller;
  final String hint;
  @override
  Widget build(BuildContext context) => Container(
    height: 50,
    padding: const EdgeInsetsDirectional.only(start: 14, end: 4),
    decoration: BoxDecoration(color: Look.of(context).search, borderRadius: BorderRadius.circular(12)),
    child: Row(
      children: [
        Icon(Icons.search_rounded, color: kBlue, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: controller,
            style: tx(15),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              hintText: hint,
              hintStyle: tx(14, c: kMut),
            ),
          ),
        ),
        ValueListenableBuilder(
          valueListenable: controller,
          builder: (_, v, _) => v.text.isEmpty
              ? const SizedBox(width: 8)
              : IconButton(
                  onPressed: controller.clear,
                  icon: Icon(Icons.close_rounded, size: 20, color: kMut),
                  tooltip: 'مسح البحث',
                ),
        ),
      ],
    ),
  );
}

/// فقرة مضبوطة الطرفين: كل السطور تبدأ وتنتهي على خط واحد، والسطر الأخير القصير في المنتصف.
/// تُختار نهايات السطور بحيث تتوزع المسافات بالتساوي،
/// والسطر الذي يحتاج مسافات واسعة جداً (خط كبير على شاشة ضيقة) يبقى في المنتصف.
class Justified extends StatelessWidget {
  const Justified(this.text, this.style, {super.key});
  final String text;
  final TextStyle style;

  /// أقصى زيادة مقبولة في المسافة بين كلمتين، بالنسبة لحجم الخط.
  static const maxGap = 0.75;

  /// السطور، ومع كل سطر الزيادة في المسافة بين كلماته (0 = يبقى في المنتصف بمسافاته العادية).
  static List<(String, double)> lines(String text, double width, double Function(String) measure, double fontSize) {
    final words = text.split(' ');
    final space = measure('د د') - 2 * measure('د');
    final w = [for (final x in words) measure(x)];
    final n = words.length;
    final best = List<double>.filled(n + 1, double.infinity)..[n] = 0;
    final next = List<int>.filled(n + 1, n);
    for (var i = n - 1; i >= 0; i--) {
      var natural = -space;
      for (var j = i; j < n; j++) {
        natural += w[j] + space;
        if (natural > width && j > i) break;
        final gaps = j - i;
        final double cost;
        if (j == n - 1) {
          cost = gaps == 0 && n > 1 ? 1 : 0; // كلمة وحيدة في السطر الأخير: تُتجنب إن أمكن
        } else {
          final g = gaps == 0 ? 10.0 : (width - natural) / gaps / fontSize;
          cost = g * g + (g > maxGap ? 10 : 0);
        }
        if (cost + best[j + 1] < best[i]) {
          best[i] = cost + best[j + 1];
          next[i] = j + 1;
        }
      }
    }
    final out = <(String, double)>[];
    for (var i = 0; i < n; i = next[i]) {
      final e = next[i], line = words.sublist(i, e).join(' ');
      final extra = e == n || e - i < 2 ? 0.0 : (width - measure(line)) / (e - i - 1);
      out.add((line, extra > maxGap * fontSize || extra < 0 ? 0 : extra));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scaler = MediaQuery.textScalerOf(context), outer = DefaultTextStyle.of(context).style;
      // تصغير طفيف (حتى 8%) إن كان يجعل كل السطور تملأ العرض بمسافات مقبولة
      late List<(String, double)> all;
      late TextStyle fit;
      int? least;
      for (final f in const [1.0, 0.98, 0.96, 0.94, 0.92]) {
        final st = style.copyWith(fontSize: style.fontSize! * f), base = outer.merge(st);
        double measure(String s) {
          final p = TextPainter(text: TextSpan(text: s, style: base), textDirection: TextDirection.rtl, textScaler: scaler, maxLines: 1)..layout();
          final r = p.width;
          p.dispose();
          return r;
        }

        // نصف نقطة احتياطاً من التقريب حتى لا يلتف سطر ممتلئ
        final now = lines(text, box.maxWidth - 0.5, measure, scaler.scale(st.fontSize!));
        final loose = now.take(now.length - 1).where((l) => l.$2 == 0).length;
        if (least == null || loose < least) (all, fit, least) = (now, st, loose);
        if (loose == 0) break;
      }
      // كل سطر نص مستقل: محرك الرسم يحسب توسيط السطر الأخير خطأً حين تختلف المسافات داخل نص واحد
      return Semantics(
        label: text,
        excludeSemantics: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (line, extra) in all) Text(line, style: extra > 0 ? fit.copyWith(wordSpacing: extra) : fit, maxLines: 1, softWrap: false),
          ],
        ),
      );
    },
  );
}
