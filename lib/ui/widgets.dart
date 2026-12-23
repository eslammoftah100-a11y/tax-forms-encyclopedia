/// عناصر الواجهة المشتركة.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../forms/forms.dart';
import 'look.dart';

Future<T?> push<T>(BuildContext c, Widget w) => Navigator.of(c).push<T>(MaterialPageRoute(builder: (_) => w));

void toast(BuildContext c, String t) {
  final m = ScaffoldMessenger.of(c);
  m
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(t), duration: const Duration(seconds: 3)));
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
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      if (sub.isNotEmpty)
                        Text(
                          sub,
                          style: tx(12, c: l.headMut),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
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

class MainBtn extends StatelessWidget {
  const MainBtn(this.label, {super.key, required this.onTap, this.icon, this.outline = false, this.color = kBlue});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool outline;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final fg = outline ? color : Colors.white;
    return SizedBox(
      height: 50,
      child: Material(
        color: outline ? Colors.white : (onTap == null ? kDots : color),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: outline ? BorderSide(color: color, width: 1.4) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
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
    decoration: const BoxDecoration(
      color: Colors.white,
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
  });
  final String label, hint;
  final TextEditingController controller;
  final int? limit;
  final FInputRule rule;
  final bool long, next;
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
          TextField(
            controller: widget.controller,
            focusNode: _f,
            style: tx(16, w: w5),
            minLines: widget.long ? 3 : 1,
            maxLines: widget.long ? null : 1,
            maxLength: short ? lim : null,
            keyboardType: r.digits
                ? (r.decimal || r.extra.isNotEmpty ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.number)
                : (widget.long ? TextInputType.multiline : TextInputType.text),
            textInputAction: widget.long ? TextInputAction.newline : (widget.next ? TextInputAction.next : TextInputAction.done),
            inputFormatters: [if (r.digits) DigitsFormatter(decimal: r.decimal, extra: r.extra)],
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
              hintStyle: tx(13, c: kDots),
              hintTextDirection: TextDirection.rtl,
            ),
          ),
          SizedBox(
            height: 3,
            child: CustomPaint(painter: DotLine(widget.error != null ? kRed : (on ? kBlue : kDots), solid: on || widget.error != null)),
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
                    icon: const Icon(Icons.close_rounded, size: 19, color: kMut),
                    tooltip: 'مسح',
                    visualDensity: VisualDensity.compact,
                  ),
                Icon(icon, color: kBlue, size: 22),
              ],
            ),
          ),
          const SizedBox(height: 3, child: CustomPaint(painter: DotLine(kDots))),
        ],
      ),
    ),
  );
}

/// ورقة سفلية بعنوان.
Future<T?> sheet<T>(BuildContext c, String title, Widget Function(BuildContext) body) => showModalBottomSheet<T>(
  context: c,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.white,
  constraints: const BoxConstraints(maxWidth: kMaxWidth),
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
  builder: (c) => Padding(
    padding: EdgeInsets.fromLTRB(20, 18, 20, 16 + MediaQuery.viewInsetsOf(c).bottom),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: tx(16, w: w7, c: kBlue),
        ),
        const SizedBox(height: 8),
        Flexible(child: SingleChildScrollView(child: body(c))),
      ],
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: kBlue, strokeWidth: 3),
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
  const RowTile({super.key, required this.icon, required this.title, this.sub = '', this.name = '', this.onTap, this.trailing, this.iconColor = kBlue, this.dim = false, this.maxLines = 2});
  final IconData icon;
  final String title, sub;
  final String name; // سطر واحد بين العنوان و[sub]، يُختصر إن طال
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color iconColor;
  final bool dim;
  final int maxLines;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: kLine)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      child: Row(
        children: [
          Icon(icon, color: dim ? kDots : iconColor, size: 25),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: tx(14.2, w: w5, c: dim ? kMut : kInk),
                  maxLines: maxLines,
                  overflow: TextOverflow.ellipsis,
                ),
                if (name.isNotEmpty)
                  Text(
                    name,
                    style: tx(12.4, c: kInk),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                if (sub.isNotEmpty)
                  Text(
                    sub,
                    style: tx(12, c: kMut),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!] else if (onTap != null) const Icon(Icons.chevron_right_rounded, color: kDots, size: 22),
        ],
      ),
    ),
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
        const Icon(Icons.search_rounded, color: kBlue, size: 22),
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
                  icon: const Icon(Icons.close_rounded, size: 20, color: kMut),
                  tooltip: 'مسح البحث',
                ),
        ),
      ],
    ),
  );
}
