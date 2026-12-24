import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/store.dart';
import '../forms/forms.dart';
import '../ui/look.dart';
import '../ui/widgets.dart';

/// نص علامة المعلومات كما اعتمده (2026-12-24 22:23)، والرقم والسنة من القيمة الحالية.
String lawInfo(AppStore s) =>
    'يُجدَّد العمل بقانون إنهاء المنازعات الضريبية بقانون يصدر كل فترة، ولذلك يختلف رقم القانون وسنته من تجديد إلى آخر. '
    'المكتوب في النموذج الآن هو القانون رقم ${s.lawNo} لسنة ${s.lawYear}. '
    'إذا صدر قانون تجديد أحدث، فاكتب رقمه وسنته من هنا، وسيظهران في النموذج.';

/// صف تعديل رقم القانون داخل صفحة طلب إنهاء المنازعة، وأعلى يساره علامة المعلومات (طلبه 2026-12-24 21:07 و21:10).
class LawRow extends StatelessWidget {
  const LawRow({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppStore>();
    return Stack(
      children: [
        RowTile(
          icon: Icons.gavel_rounded,
          title: 'اضغط هنا لتعديل رقم القانون',
          sub: 'المكتوب الآن: القانون رقم ${s.lawNo} لسنة ${s.lawYear}',
          trailing: const SizedBox(width: 30),
          onTap: () => push(context, const LawScreen()),
        ),
        PositionedDirectional(
          end: 6,
          top: 3,
          child: IconButton(
            tooltip: 'معلومات عن رقم القانون',
            icon: Icon(Icons.info_outline_rounded, color: kBlue, size: 24),
            onPressed: () => sheet<void>(
              context,
              'رقم قانون إنهاء المنازعات',
              (c) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(lawInfo(s), style: tx(14, c: kInk, h: 1.75)),
                  const SizedBox(height: 16),
                  MainBtn('فهمت', onTap: () => Navigator.pop(c)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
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
          const PageHead('تعديل رقم القانون', sub: 'طلب إنهاء منازعة ضريبية'),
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
