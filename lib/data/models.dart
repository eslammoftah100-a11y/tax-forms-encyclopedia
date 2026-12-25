/// سجلات التطبيق. كلها محفوظة على الجهاز فقط.
library;

/// نوع الجهة المسجلة، وخاناتها (المفتاح، العنوان).
enum BodyKind {
  office('مأمورية', [('name', 'اسم المأمورية'), ('region', 'المنطقة الضريبية'), ('address', 'العنوان'), ('phone', 'التليفون')]),
  innerCommittee('لجنة داخلية', [('name', 'اسم اللجنة الداخلية'), ('seat', 'مقر اللجنة'), ('phone', 'التليفون')]),
  appealCommittee('لجنة طعن', [('name', 'اسم لجنة الطعن'), ('seat', 'مقر اللجنة'), ('phone', 'التليفون')]),
  disputeCommittee('لجنة إنهاء المنازعات الضريبية', [('name', 'الدائرة'), ('address', 'العنوان'), ('phone', 'التليفون'), ('fax', 'فاكس اللجنة')]),
  agent('مكتب محاسبة أو وكيل', [('name', 'الاسم'), ('role', 'الصفة'), ('poaNo', 'رقم التوكيل'), ('nationalId', 'الرقم القومي')]);

  const BodyKind(this.title, this.fields);
  final String title;
  final List<(String, String)> fields;
}

String _s(Object? v) => v == null ? '' : '$v'.trim();
DateTime _d(Object? v) => DateTime.tryParse('$v') ?? DateTime(2026);

/// جهة يسجلها المستخدم مرة واحدة فتنزل بياناتها في النماذج.
class Body {
  Body({required this.id, required this.kind, required this.data, this.auto = true});
  final String id;
  final BodyKind kind;
  final Map<String, String> data;
  final bool auto; // تنزل تلقائياً في كل نموذج جديد
  String get name => data['name'] ?? '';

  Map<String, dynamic> toMap() => {'id': id, 'kind': kind.name, 'data': data, 'auto': auto};
  static Body? fromMap(Map<String, dynamic> m) {
    final k = BodyKind.values.where((k) => k.name == m['kind']).firstOrNull;
    if (k == null) return null;
    return Body(id: _s(m['id']), kind: k, data: {for (final e in (m['data'] as Map? ?? {}).entries) '${e.key}': _s(e.value)}, auto: m['auto'] != false);
  }
}

/// نموذج محفوظ: القيم فقط. ملفا PDF وWord يُبنيان منها عند المشاركة، فلا تبقى نسخة قديمة بعد التعديل.
/// اختيارات صُحح إملاؤها بعد نسخة 1.0 التجريبية: المحفوظ بالنص القديم يبقى مختاراً.
Map<String, dynamic> _fixed(Map<String, dynamic> v) {
  final r = v['referralReason'];
  if (r is String) v['referralReason'] = r.replaceFirst('يمثلكم قانونا ', 'يمثلكم قانوناً ');
  final t = v['taxTypes'];
  String tax(String x) => x.replaceFirst('على ارباح ', 'على أرباح ');
  if (t is String) v['taxTypes'] = tax(t);
  if (t is List) v['taxTypes'] = [for (final x in t) x is String ? tax(x) : x];
  return v;
}

/// صحيفة الطعن (1.7): الأقسام الأربعة القديمة صارت خانة واحدة حرة «أوجه الخلاف / أسباب الطعن».
/// طعن محفوظ قبلها: نصوص أقسامه تُجمع في الخانة الجديدة بترتيبها وتحت عناوينها كما كانت تُطبع، ولا يُحذف منها حرف.
const kAppealFormId = 'eta-1-appeal-petition';
const _appealParts = [
  ('subject', 'الموضوع :'),
  ('formal', 'أولاً : الناحية الشكلية :'),
  ('grounds', 'ثانياً : الناحية الموضوعية : أوجه الخلاف / أسباب الطعن :'),
  ('requests', 'ثالثاً : الطلبات :'),
];

Map<String, dynamic> migrateAppeal(Map<String, dynamic> v) {
  final parts = [
    for (final (k, title) in _appealParts)
      if (v[k] is String && (v[k] as String).trim().isNotEmpty) (k, title, v[k] as String),
  ];
  for (final (k, _) in _appealParts) {
    v.remove(k);
  }
  if (parts.isEmpty) return v;
  // أسباب الطعن وحدها تُنقل كما هي: عنوانها مطبوع في القالب
  final text = parts.length == 1 && parts.single.$1 == 'grounds' ? parts.single.$3 : [for (final (_, title, t) in parts) '$title\n$t'].join('\n\n');
  final now = _s(v['reasons']);
  v['reasons'] = now.isEmpty ? text : '$now\n\n$text';
  return v;
}

/// نموذج أو جهة في سلة المهملات: تُسترجع كما كانت، أو تُحذف نهائياً بعد [kTrashDays] يوماً.
class TrashItem {
  TrashItem({required this.isForm, required this.data, required this.at});
  final bool isForm;
  final Map<String, dynamic> data;
  final DateTime at;
  String get id => _s(data['id']);
  String get title => isForm ? SavedForm.fromMap(data).label : _s((data['data'] as Map?)?['name']);
  String get sub => isForm ? _s((data['values'] as Map?)?['taxpayer']) : 'جهة';
  int daysLeft(DateTime now) => (kTrashDays - now.difference(at).inDays).clamp(0, kTrashDays);
  Map<String, dynamic> toMap() => {'form': isForm, 'data': data, 'at': at.toIso8601String()};
  factory TrashItem.fromMap(Map<String, dynamic> m) => TrashItem(isForm: m['form'] != false, data: Map<String, dynamic>.from(m['data'] as Map? ?? {}), at: _d(m['at']));
}

const kTrashDays = 30;

/// بداية معرّف المثال المملوء الذي ينزل مع كل نموذج جديد.
const kExamplePre = 'example-';

class SavedForm {
  SavedForm({required this.id, required this.formId, required this.title, required this.values, required this.createdAt, required this.updatedAt});
  final String id, formId, title;
  final Map<String, dynamic> values;
  final DateTime createdAt, updatedAt;
  String get taxpayer => _s(values['taxpayer']);
  String get regNo => _s(values['regNo']);

  /// مثال لم يعدله المستخدم. بعد أول تعديل يصير نموذجاً عادياً له.
  bool get isExample => id.startsWith(kExamplePre) && updatedAt == createdAt;
  String get label => isExample ? 'مثال: $title' : title;

  Map<String, dynamic> toMap() => {'id': id, 'formId': formId, 'title': title, 'values': values, 'createdAt': createdAt.toIso8601String(), 'updatedAt': updatedAt.toIso8601String()};
  factory SavedForm.fromMap(Map<String, dynamic> m) => SavedForm(
    id: _s(m['id']),
    formId: _s(m['formId']),
    title: _s(m['title']),
    values: _s(m['formId']) == kAppealFormId ? migrateAppeal(_fixed(Map<String, dynamic>.from(m['values'] as Map? ?? {}))) : _fixed(Map<String, dynamic>.from(m['values'] as Map? ?? {})),
    createdAt: _d(m['createdAt']),
    updatedAt: _d(m['updatedAt']),
  );
}
