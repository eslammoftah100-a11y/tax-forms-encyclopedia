/// التخزين المحلي: ملف JSON لكل نوع داخل مجلد التطبيق على الجهاز. لا شبكة ولا مزامنة.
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
  final taxpayers = <Taxpayer>[];
  final forms = <SavedForm>[];
  final settings = <String, dynamic>{};

  /// ملفات تعذرت قراءتها عند الفتح (تُحفظ نسخة منها بجوارها ولا تُمسح).
  final damaged = <String>[];

  static int _seq = 0;
  static String newId() => '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}${(_seq++ % 1296).toRadixString(36).padLeft(2, '0')}';

  // ---------- القراءة ----------

  Future<void> load() async {
    await dir.create(recursive: true);
    List<Map<String, dynamic>> rows(Object? j) => [for (final m in (j as List? ?? const [])) Map<String, dynamic>.from(m as Map)];
    await _read('bodies', (j) => bodies..clear()..addAll(rows(j).map(Body.fromMap).nonNulls));
    await _read('taxpayers', (j) => taxpayers..clear()..addAll(rows(j).map(Taxpayer.fromMap)));
    await _read('forms', (j) => forms..clear()..addAll(rows(j).map(SavedForm.fromMap)));
    await _read('settings', (j) => settings..clear()..addAll(Map<String, dynamic>.from(j as Map)));
    _sort();
    notifyListeners();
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

  void _sort() {
    forms.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    taxpayers.sort((a, b) => norm(a.name).compareTo(norm(b.name)));
  }

  Future<void> _saveBodies() => _write('bodies', [for (final x in bodies) x.toMap()]);
  Future<void> _saveTaxpayers() => _write('taxpayers', [for (final x in taxpayers) x.toMap()]);
  Future<void> _saveForms() => _write('forms', [for (final x in forms) x.toMap()]);

  void _put<T>(List<T> l, T v, String Function(T) id) {
    final i = l.indexWhere((x) => id(x) == id(v));
    i < 0 ? l.add(v) : l[i] = v;
  }

  // ---------- الجهات ----------

  /// جهة واحدة من كل نوع تنزل تلقائياً: تفعيلها يوقف غيرها من نوعها.
  Future<void> saveBody(Body b) {
    if (b.auto) {
      for (final (i, x) in bodies.indexed) {
        if (x.kind == b.kind && x.id != b.id && x.auto) bodies[i] = Body(id: x.id, kind: x.kind, data: x.data, auto: false);
      }
    }
    _put(bodies, b, (x) => x.id);
    notifyListeners();
    return _saveBodies();
  }

  Future<void> deleteBody(String id) {
    bodies.removeWhere((x) => x.id == id);
    notifyListeners();
    return _saveBodies();
  }

  Body? autoBody(BodyKind k) => bodies.where((b) => b.kind == k && b.auto).firstOrNull;
  List<Body> bodiesOf(BodyKind k) => [for (final b in bodies) if (b.kind == k) b];

  // ---------- الممولون ----------

  Future<void> saveTaxpayer(Taxpayer t) {
    _put(taxpayers, t, (x) => x.id);
    _sort();
    notifyListeners();
    return _saveTaxpayers();
  }

  Future<void> deleteTaxpayer(String id) {
    taxpayers.removeWhere((x) => x.id == id);
    notifyListeners();
    return _saveTaxpayers();
  }

  Taxpayer? byRegNo(String reg, {String exceptId = ''}) {
    final d = digitsOf(reg);
    return d.length < 9 ? null : taxpayers.where((t) => t.id != exceptId && digitsOf(t.regNo) == d).firstOrNull;
  }

  /// بحث فوري: رقم التسجيل من أوله، أو أي جزء من الاسم.
  List<Taxpayer> findTaxpayers(String q, {int limit = 5}) {
    final t = norm(q), d = digitsOf(q);
    if (t.isEmpty) return const [];
    final byNumber = d.isNotEmpty && d.length == t.replaceAll(' ', '').length;
    return taxpayers.where((x) => byNumber ? digitsOf(x.regNo).startsWith(d) : matches(x.name, t)).take(limit).toList();
  }

  // ---------- النماذج المحفوظة ----------

  Future<void> saveForm(SavedForm f) {
    _put(forms, f, (x) => x.id);
    _sort();
    notifyListeners();
    return _saveForms();
  }

  Future<void> deleteForm(String id) {
    forms.removeWhere((x) => x.id == id);
    notifyListeners();
    return _saveForms();
  }

  // ---------- الإعدادات ----------

  String get lawNo => '${settings['lawNo'] ?? '152'}';
  String get lawYear => '${settings['lawYear'] ?? '2026'}';

  /// نماذج ربط يضيفها المستخدم لقائمة «النموذج المطعون عليه».
  List<String> get extraFormTypes => [for (final x in (settings['formTypes'] as List? ?? const [])) '$x'];

  Future<void> setSetting(String k, Object? v) {
    v == null ? settings.remove(k) : settings[k] = v;
    notifyListeners();
    return _write('settings', settings);
  }
}
