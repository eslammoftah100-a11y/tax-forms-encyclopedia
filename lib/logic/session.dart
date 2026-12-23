/// منطق ملء نموذج: الملء التلقائي، الترتيب، الحدود، والقيم التي تُحفظ. بلا واجهة، ليُختبر وحده.
library;

import '../data/models.dart';
import '../forms/forms.dart';

const kBodySection = 'بيانات الجهة';

/// خانات يملؤها كل نوع جهة: مفتاح الخانة في النموذج ← مفتاح بيان الجهة.
const _bodyKeys = <BodyKind, Map<String, String>>{
  BodyKind.office: {'office': 'name', 'office_name': 'name', 'office_region': 'region', 'office_address': 'address', 'office_phone': 'phone'},
  BodyKind.innerCommittee: {'inner_name': 'name', 'inner_seat': 'seat', 'inner_phone': 'phone'},
  BodyKind.appealCommittee: {'appeal_name': 'name', 'appeal_seat': 'seat', 'appeal_phone': 'phone', 'committee': 'name'},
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
    if (i < 3 && const ['بيانات الممول', 'النموذج المطعون عليه', 'النزاع', 'الفترة', 'التواريخ'].contains(g)) return i;
    return 2000 + i;
  }

  final l = [for (final (i, (g, items)) in all.indexed) (rank(i, g), g, items)]..sort((a, b) => a.$1.compareTo(b.$1));
  return [
    for (final (_, g, items) in l)
      if ([for (final i in items) if (values == null || fwhen(i.when, values)) i] case final v when v.isNotEmpty) (g, v),
  ];
}

bool isTypedKind(FKind k) => const {FKind.text, FKind.long, FKind.number, FKind.amount, FKind.regNo, FKind.dayMonth, FKind.year}.contains(k);

class FormSession {
  FormSession(this.def, {FValues? values}) : values = {...?values}, limits = formInputLimits(def);
  final FormDef def;
  final FValues values;
  final Map<String, int> limits;
  final _auto = <String, String>{}; // آخر ما نزل تلقائياً من ممول، ليُستبدل كاملاً عند اختيار غيره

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

  void _set(String key, String v) {
    final lim = limits[key];
    values[key] = lim == null ? v : clipText(v, lim);
  }

  /// بيانات جهة. [onlyEmpty] للملء التلقائي عند فتح نموذج جديد.
  void applyBody(Body b, {bool onlyEmpty = false}) {
    final map = _bodyKeys[b.kind]!;
    for (final i in def.inputs) {
      final from = map[i.key];
      if (from == null) continue;
      final v = b.data[from] ?? '';
      if (v.isEmpty || (onlyEmpty && fv(values, i.key).isNotEmpty)) continue;
      // «المأمورية» في بيانات الممول هي مأمورية ملفه: لا تستبدلها جهة المستخدم إن كانت مكتوبة
      if (i.key == 'office' && fv(values, 'office').isNotEmpty) continue;
      _set(i.key, v);
    }
  }

  /// بيانات ممول مسجل. اختيار ممول آخر يزيل ما نزل من السابق، ولا يمس ما كتبه المستخدم بيده.
  void applyTaxpayer(Taxpayer t) {
    for (final i in def.inputs) {
      final v = switch (i.src) {
        FSrc.taxpayer => t.name,
        FSrc.regNo => t.regNo,
        FSrc.fileNo => t.fileNo,
        FSrc.entity => t.entity,
        FSrc.activity => t.activity,
        FSrc.address => t.address,
        FSrc.phone => t.phone,
        FSrc.email => t.email,
        FSrc.office => t.office,
        FSrc.commercialRegister => t.commercialRegister,
        _ => null,
      };
      if (v == null) continue;
      if (v.isNotEmpty) {
        _set(i.key, v);
        _auto[i.key] = fv(values, i.key);
      } else if (_auto.containsKey(i.key) && fv(values, i.key) == _auto[i.key]) {
        values.remove(i.key);
        _auto.remove(i.key);
      }
    }
  }

  /// ممول جديد من المكتوب في النموذج، لحفظه في «الممولون».
  Taxpayer taxpayerFrom(String id) {
    String by(FSrc s) => def.inputs.where((i) => i.src == s).map((i) => fv(values, i.key)).where((v) => v.isNotEmpty).firstOrNull ?? '';
    return Taxpayer(
      id: id,
      regNo: by(FSrc.regNo),
      name: by(FSrc.taxpayer),
      fileNo: by(FSrc.fileNo),
      entity: by(FSrc.entity),
      activity: by(FSrc.activity),
      address: by(FSrc.address),
      phone: by(FSrc.phone),
      email: by(FSrc.email),
      office: by(FSrc.office),
      commercialRegister: by(FSrc.commercialRegister),
    );
  }

  /// ما يُحفظ ويُطبع: بلا فراغات ولا خانات الاختيار غير المختار.
  FValues get clean {
    final hidden = {for (final i in def.inputs) if (!fwhen(i.when, values)) i.key};
    return {
      for (final e in values.entries)
        if (!hidden.contains(e.key))
          if (e.value is List)
            if ((e.value as List).isNotEmpty) e.key: e.value else ...{}
          else if ('${e.value ?? ''}'.trim().isNotEmpty) e.key: '${e.value}'.trim(),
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

/// اسم ملف النموذج المحفوظ أو المُشارَك.
String formFileName(String title, FValues v) {
  final tp = fv(v, 'taxpayer');
  return (tp.isEmpty ? title : '$title - $tp').replaceAll(RegExp(r'[\\/:*?"<>|\n]'), '_');
}
