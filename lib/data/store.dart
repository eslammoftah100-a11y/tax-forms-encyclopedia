/// التخزين المحلي: ملف JSON لكل نوع داخل مجلد التطبيق على الجهاز. لا مزامنة، ولا يخرج منه شيء إلا نسخة احتياطية يحفظها المستخدم بنفسه.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../logic/search.dart';
import 'models.dart';

class AppStore extends ChangeNotifier {
  AppStore(this.dir);
  final Directory dir;

  final bodies = <Body>[];
  final forms = <SavedForm>[];
  final trash = <TrashItem>[];
  final settings = <String, dynamic>{};

  /// ملفات تعذرت قراءتها عند الفتح (تُحفظ نسخة منها بجوارها ولا تُمسح).
  final damaged = <String>[];

  static int _seq = 0;
  static String newId() => '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}${(_seq++ % 1296).toRadixString(36).padLeft(2, '0')}';

  // ---------- القراءة ----------

  Future<void> load() async {
    await dir.create(recursive: true);
    List<Map<String, dynamic>> rows(Object? j) => [for (final m in (j as List? ?? const [])) Map<String, dynamic>.from(m as Map)];
    await _read(
      'bodies',
      (j) => bodies
        ..clear()
        ..addAll(rows(j).map(Body.fromMap).nonNulls),
    );
    await _read(
      'forms',
      (j) => forms
        ..clear()
        ..addAll(rows(j).map(SavedForm.fromMap)),
    );
    await _read(
      'settings',
      (j) => settings
        ..clear()
        ..addAll(Map<String, dynamic>.from(j as Map)),
    );
    await _read(
      'trash',
      (j) => trash
        ..clear()
        ..addAll(rows(j).map(TrashItem.fromMap)),
    );
    _sort();
    notifyListeners();
    final now = DateTime.now(), n = trash.length;
    trash.removeWhere((x) => x.daysLeft(now) == 0);
    if (trash.length != n) await _saveTrash();
  }

  File _f(String n, [String ext = 'json']) => File('${dir.path}/$n.$ext');

  Future<void> _read(String n, void Function(Object?) use) async {
    var found = false;
    for (final f in [_f(n), _f(n, 'bak')]) {
      if (!await f.exists()) continue;
      found = true;
      try {
        use(jsonDecode(await f.readAsString()));
        return;
      } catch (_) {
        // جرّب النسخة السابقة
      }
    }
    if (found) {
      damaged.add(n);
      final f = _f(n);
      if (await f.exists()) await f.copy('${dir.path}/$n-damaged-${DateTime.now().millisecondsSinceEpoch}.json');
    }
  }

  // ---------- الكتابة ----------

  final _last = <String, Future<void>>{};

  /// كتابة آمنة: ملف مؤقت ثم استبدال، والنسخة السابقة تبقى .bak. الكتابات على الملف نفسه بالترتيب.
  Future<void> _write(String n, Object data) {
    final text = jsonEncode(data);
    Future<void> job() async {
      final f = _f(n), tmp = _f(n, 'tmp');
      await tmp.writeAsString(text, flush: true);
      if (await f.exists()) await f.copy(_f(n, 'bak').path);
      await tmp.rename(f.path);
    }

    final next = (_last[n] ?? Future<void>.value()).catchError((_) {}).then((_) => job());
    _last[n] = next;
    return next;
  }

  /// تغيير يتبعه حفظ: لو تعذرت الكتابة يعود ما في الذاكرة كما كان، فلا يظهر أنه تم وهو لم يُحفظ.
  Future<void> _tx(Future<void> Function() job) async {
    final b = [...bodies], f = [...forms], t = [...trash], s = {...settings};
    try {
      await job();
    } catch (_) {
      void back<T>(List<T> l, List<T> old) => l
        ..clear()
        ..addAll(old);
      back(bodies, b);
      back(forms, f);
      back(trash, t);
      settings
        ..clear()
        ..addAll(s);
      notifyListeners();
      rethrow;
    }
  }

  void _sort() => forms.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  Future<void> _saveBodies() => _write('bodies', [for (final x in bodies) x.toMap()]);
  Future<void> _saveForms() => _write('forms', [for (final x in forms) x.toMap()]);
  Future<void> _saveTrash() => _write('trash', [for (final x in trash) x.toMap()]);

  void _put<T>(List<T> l, T v, String Function(T) id) {
    final i = l.indexWhere((x) => id(x) == id(v));
    i < 0 ? l.add(v) : l[i] = v;
  }

  // ---------- الجهات ----------

  /// جهة واحدة من كل نوع تنزل تلقائياً: تفعيلها يوقف غيرها من نوعها.
  Future<void> saveBody(Body b) => _tx(() {
    if (b.auto) {
      for (final (i, x) in bodies.indexed) {
        if (x.kind == b.kind && x.id != b.id && x.auto) bodies[i] = Body(id: x.id, kind: x.kind, data: x.data, auto: false);
      }
    }
    _put(bodies, b, (x) => x.id);
    notifyListeners();
    return _saveBodies();
  });

  /// تُنقل إلى سلة المهملات.
  Future<void> deleteBody(String id) => _tx(() async {
    final b = bodies.where((x) => x.id == id).firstOrNull;
    if (b == null) return;
    bodies.remove(b);
    await _toTrash(TrashItem(isForm: false, data: b.toMap(), at: DateTime.now()));
    await _saveBodies();
  });

  Body? autoBody(BodyKind k) => bodies.where((b) => b.kind == k && b.auto).firstOrNull;
  List<Body> bodiesOf(BodyKind k) => [
    for (final b in bodies)
      if (b.kind == k) b,
  ];

  // ---------- النماذج المحفوظة ----------

  Future<void> saveForm(SavedForm f) => saveForms([f]);

  /// حفظ أكثر من نموذج بكتابة واحدة على الجهاز.
  Future<void> saveForms(List<SavedForm> l) => _tx(() {
    for (final f in l) {
      _put(forms, f, (x) => x.id);
    }
    _sort();
    notifyListeners();
    return _saveForms();
  });

  Future<void> deleteFormsWhere(bool Function(SavedForm) test) => _tx(() {
    forms.removeWhere(test);
    notifyListeners();
    return _saveForms();
  });

  /// يُنقل إلى سلة المهملات.
  Future<void> deleteForm(String id) => _tx(() async {
    final f = forms.where((x) => x.id == id).firstOrNull;
    if (f == null) return;
    forms.remove(f);
    await _toTrash(TrashItem(isForm: true, data: f.toMap(), at: DateTime.now()));
    await _saveForms();
  });

  /// بحث في المحفوظات بالاسم أو رقم التسجيل أو اسم النموذج.
  List<SavedForm> findForms(String q) => q.trim().isEmpty
      ? forms
      : [
          for (final f in forms)
            if (matches('${f.label} ${f.taxpayer} ${f.regNo}', q)) f,
        ];

  // ---------- سلة المهملات ----------

  /// السلة تُكتب قبل الحذف من مكانه، فلا يضيع شيء لو أُغلق التطبيق في المنتصف.
  Future<void> _toTrash(TrashItem x) {
    trash
      ..removeWhere((y) => y.id == x.id)
      ..insert(0, x);
    notifyListeners();
    return _saveTrash();
  }

  Future<void> restoreTrash(TrashItem x) => _tx(() async {
    if (x.isForm) {
      await saveForm(SavedForm.fromMap(x.data));
    } else if (Body.fromMap(x.data) case final b?) {
      await saveBody(b);
    }
    trash.remove(x);
    notifyListeners();
    await _saveTrash();
  });

  Future<void> purgeTrash([TrashItem? x]) => _tx(() {
    x == null ? trash.clear() : trash.remove(x);
    notifyListeners();
    return _saveTrash();
  });

  // ---------- النسخة الاحتياطية ----------

  static const _backupMark = 'tax-forms-encyclopedia';
  static const _kept = ['look', 'mode', 'font', 'lawNo', 'lawYear', 'formTypes', 'extra_judge', 'extra_sirTitle', 'extra_court1', 'myParts', 'favs'];

  /// ملف واحد فيه المحفوظات والجهات والإعدادات. المستخدم وحده يختار مكان حفظه.
  String backupText(DateTime at) => jsonEncode({
    'app': _backupMark,
    'format': 1,
    'at': at.toIso8601String(),
    'forms': [for (final x in forms) x.toMap()],
    'bodies': [for (final x in bodies) x.toMap()],
    'settings': {
      for (final k in _kept)
        if (settings.containsKey(k)) k: settings[k],
    },
  });

  /// يقرأ النسخة ويتحقق منها دون تغيير أي شيء. يرجع null لو الملف ليس نسخة من الموسوعة.
  static ({List<SavedForm> forms, List<Body> bodies, Map<String, dynamic> settings, DateTime? at})? readBackup(String text) {
    try {
      final m = jsonDecode(text) as Map<String, dynamic>;
      if (m['app'] != _backupMark) return null;
      List<Map<String, dynamic>> rows(Object? j) => [for (final x in (j as List? ?? const [])) Map<String, dynamic>.from(x as Map)];
      return (
        forms: [for (final x in rows(m['forms'])) SavedForm.fromMap(x)],
        bodies: rows(m['bodies']).map(Body.fromMap).nonNulls.toList(),
        settings: Map<String, dynamic>.from(m['settings'] as Map? ?? {}),
        at: DateTime.tryParse('${m['at']}'),
      );
    } catch (_) {
      return null;
    }
  }

  /// يضيف ما في النسخة إلى الموجود ولا يحذف شيئاً؛ ولو النموذج موجود في الاثنين يبقى الأحدث.
  Future<void> restoreBackup(({List<SavedForm> forms, List<Body> bodies, Map<String, dynamic> settings, DateTime? at}) b) => _tx(() async {
    for (final f in b.forms) {
      final cur = forms.where((x) => x.id == f.id).firstOrNull;
      if (cur == null || f.updatedAt.isAfter(cur.updatedAt)) _put(forms, f, (x) => x.id);
    }
    for (final x in b.bodies) {
      if (bodies.any((y) => y.id == x.id)) continue;
      // جهة واحدة من كل نوع تنزل تلقائياً: الموجودة على الجهاز أولى
      final auto = x.auto && autoBody(x.kind) == null;
      bodies.add(Body(id: x.id, kind: x.kind, data: x.data, auto: auto));
    }
    for (final k in _kept) {
      if (b.settings[k] != null) settings[k] = k == 'formTypes' || k == 'myParts' || k == 'favs' || k.startsWith('extra_') ? {...extraChoices(k), for (final t in b.settings[k] as List) '$t'}.toList() : b.settings[k];
    }
    _sort();
    notifyListeners();
    await _saveForms();
    await _saveBodies();
    await _write('settings', settings);
  });

  // ---------- الإعدادات ----------

  /// حجم الخط: أربع درجات فوق إعداد الموبايل.
  static const fontNames = ['عادي', 'كبير قليلاً', 'كبير', 'أكبر'];
  static const fontScales = [1.0, 1.08, 1.16, 1.24];
  int get fontStep => (settings['font'] is int ? settings['font'] as int : 0).clamp(0, fontScales.length - 1);
  double get fontScale => fontScales[fontStep];

  /// شاشات التعريف تظهر أول مرة، و«ما الجديد» مرة واحدة بعد كل تحديث.
  bool get introDone => settings['introDone'] == true;
  int get lastBuild => settings['lastBuild'] is int ? settings['lastBuild'] as int : 0;

  /// اللون والوضع كما حُفظا؛ معناهما في look.dart.
  Object? get lookId => settings['look'];
  Object? get modeId => settings['mode'];

  String get lawNo => '${settings['lawNo'] ?? '152'}';
  String get lawYear => '${settings['lawYear'] ?? '2026'}';

  /// نماذج ربط يضيفها المستخدم لقائمة «النموذج المطعون عليه».
  List<String> get extraFormTypes => extraChoices('formTypes');

  /// ما أضافه المستخدم لقائمة اختيار (مفتاحها في الإعدادات).
  List<String> extraChoices(String k) => [for (final x in (settings[k] as List? ?? const [])) '$x'];

  /// «أقسامي»: مفتاح المجموعة كاملة، أو «المجموعة/الموضوع». فارغ = لم يختر، فتظهر كل النماذج.
  Set<String> get myParts => {...extraChoices('myParts')};

  /// «مفضلتي»: معرّفات النماذج.
  Set<String> get favs => {...extraChoices('favs')};

  Future<void> setMyParts(Set<String> parts) => setSetting('myParts', parts.isEmpty ? null : parts.toList());

  Future<void> toggleFav(String id) {
    final f = favs;
    f.remove(id) || f.add(id);
    return setSetting('favs', f.isEmpty ? null : f.toList());
  }

  Future<void> setSetting(String k, Object? v) => setSettings({k: v});

  Future<void> setSettings(Map<String, Object?> m) => _tx(() {
    for (final MapEntry(key: k, value: v) in m.entries) {
      v == null ? settings.remove(k) : settings[k] = v;
    }
    notifyListeners();
    return _write('settings', settings);
  });

  /// شاهد التعريف و«ما الجديد» لهذه النسخة. لو تعذرت الكتابة لا يتوقف التطبيق، وتظهر مرة أخرى فقط.
  Future<void> markSeen(int build) {
    settings
      ..['introDone'] = true
      ..['lastBuild'] = build;
    notifyListeners();
    return _write('settings', settings).catchError((_) {});
  }
}
