import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tax_forms_encyclopedia/data/releases.dart';
import 'package:tax_forms_encyclopedia/data/store.dart';
import 'package:tax_forms_encyclopedia/main.dart';
import 'package:tax_forms_encyclopedia/screens/shell.dart';
import 'package:tax_forms_encyclopedia/screens/start.dart';
import 'package:tax_forms_encyclopedia/screens/updates.dart';
import 'package:tax_forms_encyclopedia/services/update_service.dart';
import 'package:tax_forms_encyclopedia/ui/look.dart';

import 'helper.dart';

/// التحديث من أوله لآخره على خادم محلي: لا شيء منشور، ولا اتصال خارج الجهاز.
void main() {
  late HttpServer srv;
  late Directory dir;
  late AppStore store;
  final apk = List<int>.generate(300000, (i) => i * 7 % 251);
  final ranges = <String?>[];
  final headersSeen = <String>{};
  var latest = 0; // 0 = لا ملف منشور
  var cutAt = 0; // يقطع أول تنزيل عند هذا الحد
  var slow = false;
  final c = UpdateController.I;
  final installed = <String>[];

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    HttpOverrides.global = null;
    await loadUiFonts();
    await loadVersion();
  });

  setUp(() async {
    ranges.clear();
    installed.clear();
    latest = cutAt = 0;
    slow = false;
    dir = Directory.systemTemp.createTempSync('upd');
    store = AppStore(Directory('${dir.path}/data')..createSync());
    srv = await HttpServer.bind('127.0.0.1', 0);
    srv.listen((q) async {
      q.headers.forEach((k, _) => headersSeen.add(k));
      final base = 'http://127.0.0.1:${srv.port}', r = q.response;
      if (q.uri.path == '/latest.json') {
        if (latest == 0) {
          r.statusCode = 404;
        } else {
          r.add(
            utf8.encode(
              jsonEncode({
                'version': '9.$latest',
                'build': latest,
                'url': '$base/go',
                'notes': ['ملاحظة أولى', 'ملاحظة ثانية'],
              }),
            ),
          );
        }
        return r.close();
      }
      if (q.uri.path == '/go') {
        r
          ..statusCode = 302
          ..headers.set('location', '$base/app.apk');
        return r.close();
      }
      final range = q.headers.value('range');
      ranges.add(range);
      final from = range == null ? 0 : int.parse(RegExp(r'(\d+)').firstMatch(range)![1]!);
      final left = apk.sublist(from);
      r
        ..statusCode = from > 0 ? 206 : 200
        ..contentLength = left.length;
      if (cutAt > 0) {
        final n = cutAt;
        cutAt = 0;
        r.add(left.sublist(0, n));
        await r.flush();
        await Future<void>.delayed(const Duration(milliseconds: 100));
        // إغلاق قبل اكتمال الطول المعلن: انقطاع حقيقي
        await r.close().catchError((_) => null);
        return;
      }
      if (slow) {
        r.add(left.sublist(0, 120000));
        await r.flush();
        await Future<void>.delayed(const Duration(milliseconds: 1500));
        r.add(left.sublist(120000));
      } else {
        r.add(left);
      }
      await r.close();
    });
    UpdateService.url = 'http://127.0.0.1:${srv.port}/latest.json';
    UpdateService.autoChecked = false;
    c
      ..debugDir = Directory('${dir.path}/updates')
      ..retryStep = const Duration(milliseconds: 20)
      ..debugInstall = (f) async {
        installed.add(f.path);
        return true;
      }
      ..apk = null
      ..promptReady = false
      ..debugSet(UpdStage.idle);
  });
  tearDown(() async {
    c.debugSet(UpdStage.idle);
    await srv.close(force: true);
    dir.deleteSync(recursive: true);
  });

  Future<void> settle(WidgetTester t, [int n = 6]) async {
    for (var i = 0; i < n * 4; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
      await t.pump(const Duration(milliseconds: 80));
    }
  }

  Future<void> start(WidgetTester t, Widget home, {Size size = const Size(390, 844)}) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpWidget(EncyclopediaApp(store: store, home: home));
    await settle(t);
  }

  test('رقم الإصدار والبناء في سجل الإصدارات هما نفسهما في pubspec', () {
    final m = RegExp(r'^version: (\d+)\.(\d+)\.\d+\+(\d+)', multiLine: true).firstMatch(File('pubspec.yaml').readAsStringSync())!;
    expect(kCurrentRelease.version, '${m[1]}.${m[2]}');
    expect('${kCurrentRelease.build}', m[3]);
    for (var i = 1; i < kReleases.length; i++) {
      expect(kReleases[i].build, lessThan(kReleases[i - 1].build));
    }
  });

  test('لا ملف منشور، أو نفس النسخة: محدَّث. ونسخة أحدث تُعرف', () async {
    expect(await UpdateService.check(), isNull);
    latest = kCurrentRelease.build;
    expect(await UpdateService.check(), isNull);
    latest = 90;
    expect((await UpdateService.check())!.version, '9.90');
    // لا معلومة عن المستخدم في الطلب: العناوين المعتادة فقط
    expect(headersSeen.difference({'user-agent', 'accept-encoding', 'host', 'content-length', 'range'}), isEmpty);
  });

  test('انقطاع التنزيل يُستكمل من حيث توقف، والملف سليم', () async {
    latest = 90;
    cutAt = 100000;
    await c.start((await UpdateService.check())!);
    expect(c.ready, isTrue);
    expect(ranges.length, 2);
    expect(ranges.first, isNull);
    expect(ranges.last, startsWith('bytes='));
    expect(ranges.last, isNot('bytes=0-'));
    expect(c.apk!.readAsBytesSync(), apk);
  });

  test('بلا إنترنت: يفشل بوضوح ثم يكمل بعد عودته، والمُنزَّل يبقى جاهزاً بعد إغلاق التطبيق', () async {
    latest = 90;
    final info = (await UpdateService.check())!;
    await c.start(UpdateInfo(version: info.version, build: 90, url: 'http://127.0.0.1:1/x', notes: const []));
    expect(c.stage, UpdStage.failed);
    expect(c.err, contains('استكمال التحديث'));
    await c.start(info);
    expect(c.ready, isTrue);
    // فتح جديد
    c
      ..apk = null
      ..debugSet(UpdStage.idle);
    await c.restore();
    expect(c.ready, isTrue);
    expect(c.apk!.readAsBytesSync(), apk);
  });

  testWidgets('عند الفتح تظهر «يوجد تحديث جديد»، والتنزيل في الخلفية بشريط، ثم التثبيت', (t) async {
    latest = 90;
    slow = true;
    await start(t, const Shell());
    expect(find.text('يوجد تحديث جديد'), findsOneWidget);
    expect(find.text('ملاحظة أولى'), findsOneWidget);
    // لا تُغلق باللمس خارجها
    await t.tapAt(const Offset(200, 40));
    await settle(t, 2);
    expect(find.text('يوجد تحديث جديد'), findsOneWidget);
    await t.tap(find.text('تحديث الآن'));
    await settle(t, 2);
    expect(find.text('جاري تنزيل التحديث…'), findsOneWidget);
    await t.tap(find.text('متابعة التحديث في الخلفية'));
    await settle(t, 3);
    expect(find.text('جاري تنزيل التحديث 9.90 في الخلفية'), findsOneWidget);
    await settle(t, 30);
    expect(find.text('التحديث جاهز للتثبيت'), findsOneWidget);
    expect(installed, hasLength(1)); // التطبيق ظاهر: شاشة التثبيت تُفتح وحدها
    await t.tap(find.text('تثبيت'));
    await settle(t, 2);
    expect(installed, hasLength(2));
    expect(t.takeException(), isNull);
  });

  testWidgets('اكتمل والتطبيق في الخلفية: «جاهز للتثبيت» أول ما يرجع', (t) async {
    await start(t, const Shell());
    latest = 90;
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.runAsync(() async => c.start((await UpdateService.check())!));
    expect(installed, isEmpty);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(t, 3);
    expect(find.text('تثبيت الآن'), findsOneWidget);
    await t.tap(find.text('تثبيت الآن'));
    await settle(t, 2);
    expect(installed, hasLength(1));
  });

  testWidgets('البحث عن تحديث: محدَّث، ثم بلا إنترنت، ثم نسخة جديدة', (t) async {
    await start(t, const UpdatesScreen());
    await t.tap(find.text('البحث عن تحديث'));
    await settle(t);
    expect(find.text('أنت تستخدم أحدث إصدار'), findsOneWidget);
    final good = UpdateService.url;
    UpdateService.url = 'http://127.0.0.1:1/latest.json';
    await t.tap(find.text('البحث عن تحديث'));
    await settle(t);
    expect(find.text('تعذر البحث. تأكد من الإنترنت وحاول مرة أخرى.'), findsOneWidget);
    UpdateService.url = good;
    latest = 90;
    await t.tap(find.text('البحث عن تحديث'));
    await settle(t);
    expect(find.text('يوجد إصدار أحدث: 9.90'), findsOneWidget);
    expect(find.text('يوجد تحديث جديد'), findsOneWidget);
    await t.tap(find.text('لاحقاً'));
    await settle(t, 3);
    expect(find.text('يوجد تحديث جديد'), findsNothing);
    expect(find.text('تحديث الآن'), findsOneWidget);
  });

  testWidgets('أول فتح: التعريف بالسحب ثم «ابدأ». وبعد تحديث: «ما الجديد» مرة واحدة', (t) async {
    UpdateService.autoChecked = true;
    await start(t, const Start());
    expect(find.text('أهلاً بك في'), findsOneWidget);
    for (final x in ['إعداد وتصميم', kOwner, kOwnerJob, kOwnerCenter]) {
      expect(find.text(x), findsOneWidget);
    }
    for (var i = 0; i < 4; i++) {
      await t.fling(find.byType(PageView), const Offset(300, 0), 1500); // من اليمين لليسار: العربية تتقدم بالسحب يميناً
      await settle(t, 3);
    }
    expect(find.text('تخطي'), findsNothing);
    await t.tap(find.text('ابدأ'));
    await settle(t);
    expect(find.byType(Shell), findsOneWidget);
    expect(store.lastBuild, kCurrentRelease.build);
    await t.runAsync(() => store.setSetting('lastBuild', 1));
    await settle(t);
    expect(find.text('ما الجديد في الموسوعة'), findsOneWidget);
    await t.ensureVisible(find.text('تمام'));
    await t.tap(find.text('تمام'));
    await settle(t);
    expect(find.byType(Shell), findsOneWidget);
    expect(find.text('ما الجديد في الموسوعة'), findsNothing);
  });
}
