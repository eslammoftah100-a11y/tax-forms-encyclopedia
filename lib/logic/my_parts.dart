/// «أقسامي»: اختيار المستخدم مجموعات كاملة أو موضوعات منها. المفاتيح بالمجموعة والموضوع لا بالنموذج،
/// فالنموذج الجديد في قسم مختار ينضم تلقائياً.
library;

import '../catalog.dart';

String topicKey(FormGroup g, String topic) => '${g.name}/$topic';

bool inMyParts(CatalogItem c, Set<String> parts) => parts.contains(c.group.name) || c.topic.isNotEmpty && parts.contains(topicKey(c.group, c.topic));

/// موضوعات المجموعة بترتيب ظهورها.
List<String> topicsOf(FormGroup g) => {
  for (final c in catalog)
    if (c.group == g && c.topic.isNotEmpty) c.topic,
}.toList();

/// ما يُحفظ: المجموعة التي اختيرت كل موضوعاتها تُحفظ بمفتاحها، فيدخلها أي موضوع جديد.
Set<String> normalizeParts(Set<String> parts) {
  final out = <String>{};
  for (final g in FormGroup.values) {
    final topics = topicsOf(g), on = [for (final t in topics) if (parts.contains(topicKey(g, t))) t];
    if (parts.contains(g.name) || topics.isNotEmpty && on.length == topics.length) {
      out.add(g.name);
    } else {
      out.addAll([for (final t in on) topicKey(g, t)]);
    }
  }
  return out;
}
