/// منطق ملء نموذج: الملء التلقائي، الترتيب، الحدود، والقيم التي تُحفظ. بلا واجهة، ليُختبر وحده.
library;

import '../data/models.dart';
import '../forms/eta/appeal.dart' show kAppealTaxOf;
import '../forms/forms.dart';

const kBodySection = 'بيانات الجهة';

/// خانات يملؤها كل نوع جهة: مفتاح الخانة في النموذج ← مفتاح بيان الجهة.
const _bodyKeys = <BodyKind, Map<String, String>>{
  BodyKind.office: {'office': 'name', 'office_name': 'name', 'office_region': 'region', 'office_address': 'address', 'office_phone': 'phone'},
  BodyKind.innerCommittee: {'inner_name': 'name', 'inner_seat': 'seat', 'inner_phone': 'phone'},
  BodyKind.appealCommittee: {'appeal_name': 'name', 'appeal_seat': 'seat', 'appeal_phone': 'phone', 'committee': 'name'},
  BodyKind.disputeCommittee: {'disp_circle': 'name', 'disp_address': 'address', 'disp_phone': 'phone', 'disp_fax': 'fax'},
  BodyKind.agent: {'signerName': 'name', 'signerRole': 'role', 'poaNo': 'poaNo', 'poa': 'poaNo', 'nationalId': 'nationalId'},
};

/// ترتيب الأقسام بعد الممول والنزاع: أرقام الطعن وتواريخه مع النزاع، ثم الإخطار، ثم الموضوع، ثم الجهات، ثم مقدّم الطلب.
const _order = ['الطعن', 'بيانات الإخطار'];
const _late = [kBodySection, 'لجنة الطعن'];

/// أقسام شاشة الملء. الخانة المشروطة تظهر حسب الاختيار.
List<(String, List<FInput>)> screenSections(FormDef def, [FValues? values]) {
  final all = formInputSections(def);
  int rank(int i, String g) {
    if (kSignerGroups.contains(g)) return 4000 + i;
    if (_late.contains(g)) return 3000 + _late.indexOf(g);
    if (_order.contains(g)) return 1000 + _order.indexOf(g);
    if (i < 3 && const ['بيانات الممول', 'بيانات جهة العمل', 'النموذج المطعون عليه', 'النزاع', 'الفترة', 'التواريخ'].contains(g)) return i;
    return 2000 + i;
  }

  final l = [for (final (i, (g, items)) in all.indexed) (rank(i, g), g, items)]..sort((a, b) => a.$1.compareTo(b.$1));
  return [
    for (final (_, g, items) in l)
      if ([
            for (final i in items)
              if (values == null || fwhen(i.when, values)) i,
          ]
          case final v when v.isNotEmpty)
        (g, v),
  ];
}

bool isTypedKind(FKind k) => const {FKind.text, FKind.long, FKind.number, FKind.amount, FKind.regNo, FKind.dayMonth, FKind.year}.contains(k);

class FormSession {
  FormSession(this.def, {FValues? values}) : values = {...?values}, limits = formInputLimits(def);
  final FormDef def;
  final FValues values;
  final Map<String, int> limits;

  /// سبب الخطأ في خانة مكتوبة، أو null. الخانة الفارغة ليست خطأ: تُطبع نقطاً كالأصل.
  String? problem(FInput i) {
    final t = fv(values, i.key).trim();
    if (t.isEmpty || !isTypedKind(i.kind)) return null;
    if (i.kind == FKind.dayMonth) {
      final m = RegExp(r'^(\d{1,2})/(\d{1,2})$').firstMatch(t), d = int.tryParse(m?[1] ?? '') ?? 0, mo = int.tryParse(m?[2] ?? '') ?? 0;
      return d < 1 || d > 31 || mo < 1 || mo > 12 ? 'اكتب اليوم ثم الشهر، مثل 1/7' : null;
    }
    final n = inputRule(i).fixedMax;
    if (n == null || t.length == n) return null;
    if (n == 9) return 'رقم التسجيل 9 أرقام، والمكتوب ${t.length}';
    if (n == 14) return 'الرقم القومي 14 رقماً، والمكتوب ${t.length}';
    return i.kind == FKind.year ? 'السنة 4 أرقام، مثل 2020' : null;
  }

  List<(String, List<FInput>)> get sections => screenSections(def, values);

  /// أنواع الجهات التي لها خانات في هذا النموذج.
  List<BodyKind> get bodyKinds {
    final keys = {for (final i in def.inputs) i.key};
    return [
      for (final e in _bodyKeys.entries)
        if (e.value.keys.any((k) => keys.contains(k) && (e.key != BodyKind.office || k != 'office'))) e.key,
    ];
  }

  BodyKind? kindOfKey(String key) => _bodyKeys.entries.where((e) => e.value.containsKey(key)).firstOrNull?.key;

  String _fit(String key, String v) => limits[key] == null ? v : clipText(v, limits[key]!);
  void _set(String key, String v) => values[key] = _fit(key, v);

  /// بيانات جهة. [onlyEmpty] للملء التلقائي عند فتح نموذج جديد.
  void applyBody(Body b, {bool onlyEmpty = false}) {
    for (final (k, v) in _fromBody(b)) {
      if (!onlyEmpty || fv(values, k).isEmpty) _set(k, v);
    }
  }

  /// هل في خانات الجهة شيء مكتوب يختلف عن بياناتها؟
  bool wouldReplace(Body b) => _fromBody(b).any((e) => fv(values, e.$1).trim().isNotEmpty && fv(values, e.$1) != _fit(e.$1, e.$2));

  Iterable<(String, String)> _fromBody(Body b) sync* {
    final map = _bodyKeys[b.kind]!;
    for (final i in def.inputs) {
      final v = b.data[map[i.key] ?? ''] ?? '';
      // «المأمورية» في بيانات الممول هي مأمورية ملفه: لا تستبدلها جهة المستخدم إن كانت مكتوبة
      if (v.isEmpty || (i.key == 'office' && fv(values, 'office').isNotEmpty)) continue;
      yield (i.key, v);
    }
  }

  /// يوم الأسبوع ينزل من التاريخ في خانة «يوم» المقابلة له، ما لم يكتبه المستخدم بنفسه.
  static const _dayOf = {'sessionDate': 'sessionDay', 'firstDate': 'firstDay', 'committeeMeeting': 'committeeDay', 'visitDate': 'visitDay', 'newDate': 'newDay', 'docDate': 'reportDay'};
  static const weekdays = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];

  /// يرجع مفتاح خانة اليوم إن تغيرت.
  String? setDate(String key, DateTime? d) {
    d == null ? values.remove(key) : values[key] = '${d.day}/${d.month}/${d.year}';
    final day = _dayOf[key];
    if (day == null || !def.inputs.any((i) => i.key == day)) return null;
    final cur = fv(values, day);
    if (cur.isNotEmpty && !weekdays.contains(cur)) return null;
    d == null ? values.remove(day) : values[day] = weekdays[d.weekday - 1];
    return day;
  }

  /// اختيار من قائمة، أو مسحه بـ null. في صحيفة الطعن: اختيار النموذج المطعون عليه يعلّم نوع ضريبته المعروف،
  /// والمستخدم يغيره بيده بعدها. ونموذج لا يُعرف نوعه يزيل ما عُلّم تلقائياً للنموذج السابق وحده، لا ما اختاره المستخدم.
  void choose(String key, String? v) {
    final old = fv(values, key);
    v == null ? values.remove(key) : values[key] = v;
    if (key != 'formType' || def.id != kAppealFormId || (old == (v ?? '') && fv(values, 'taxType').isNotEmpty)) return;
    if (kAppealTaxOf[v] case final tax?) {
      values['taxType'] = tax;
    } else if (kAppealTaxOf[old] case final auto? when fv(values, 'taxType') == auto) {
      values.remove('taxType');
    }
  }

  /// ما يُحفظ ويُطبع: بلا فراغات ولا خانات الاختيار غير المختار.
  FValues get clean {
    final hidden = {
      for (final i in def.inputs)
        if (!fwhen(i.when, values)) i.key,
    };
    return {
      for (final e in values.entries)
        if (!hidden.contains(e.key))
          if (e.value is List)
            if ((e.value as List).isNotEmpty) e.key: e.value else ...{}
          else if ('${e.value ?? ''}'.trim().isNotEmpty)
            e.key: '${e.value}'.trim(),
    };
  }

  int filledIn(List<FInput> items) => items.where((i) => fv(values, i.key).isNotEmpty).length;
}

/// يقطع النص عند حد الخانة، على آخر كلمة كاملة إن أمكن.
String clipText(String t, int lim) {
  if (t.length <= lim) return t;
  final c = t.substring(0, lim), sp = c.lastIndexOf(' ');
  return sp > lim * 0.6 ? c.substring(0, sp) : c;
}

/// اسم النموذج في المحفوظات. صحيفة الطعن تُسمى بالنموذج المطعون عليه: «صحيفة طعن على نموذج 19 ض».
String savedTitle(FormDef def, FValues v) {
  if (def.id != 'eta-1-appeal-petition') return def.title;
  final t = fv(v, 'formType').replaceFirst(RegExp(r'^نموذج\s+'), '');
  return t.isEmpty ? 'صحيفة طعن' : 'صحيفة طعن على نموذج $t';
}

/// فترة النموذج بالسنوات: «2020 / 2023»، أو السنة وحدها. فارغة إن لم تُكتب.
String savedPeriod(FValues v) {
  String year(String k) => RegExp(r'\d{4}').firstMatch(fv(v, k))?.group(0) ?? '';
  for (final (a, b) in const [('yearFrom', 'yearTo'), ('periodFrom', 'periodTo')]) {
    final l = {year(a), year(b)}..remove('');
    if (l.isNotEmpty) return l.join(' / ');
  }
  return '';
}

/// اسم ملف النموذج المحفوظ أو المُشارَك.
String formFileName(String title, FValues v) {
  final tp = fv(v, 'taxpayer');
  return (tp.isEmpty ? title : '$title - $tp').replaceAll(RegExp(r'[\\/:*?"<>|\n]'), '_');
}
