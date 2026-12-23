/// سجلات التطبيق. كلها محفوظة على الجهاز فقط.
library;

/// نوع الجهة المسجلة، وخاناتها (المفتاح، العنوان).
enum BodyKind {
  office('مأمورية', [('name', 'اسم المأمورية'), ('region', 'المنطقة الضريبية'), ('address', 'العنوان'), ('phone', 'التليفون')]),
  innerCommittee('لجنة داخلية', [('name', 'اسم اللجنة الداخلية'), ('seat', 'مقر اللجنة'), ('phone', 'التليفون')]),
  appealCommittee('لجنة طعن', [('name', 'اسم لجنة الطعن'), ('seat', 'مقر اللجنة'), ('phone', 'التليفون')]),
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
  return v;
}

class SavedForm {
  SavedForm({required this.id, required this.formId, required this.title, required this.values, required this.createdAt, required this.updatedAt});
  final String id, formId, title;
  final Map<String, dynamic> values;
  final DateTime createdAt, updatedAt;
  String get taxpayer => _s(values['taxpayer']);
  String get regNo => _s(values['regNo']);

  Map<String, dynamic> toMap() => {'id': id, 'formId': formId, 'title': title, 'values': values, 'createdAt': createdAt.toIso8601String(), 'updatedAt': updatedAt.toIso8601String()};
  factory SavedForm.fromMap(Map<String, dynamic> m) => SavedForm(
    id: _s(m['id']),
    formId: _s(m['formId']),
    title: _s(m['title']),
    values: _fixed(Map<String, dynamic>.from(m['values'] as Map? ?? {})),
    createdAt: _d(m['createdAt']),
    updatedAt: _d(m['updatedAt']),
  );
}
