import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import 'data/store.dart';
import 'logic/examples.dart';
import 'logic/trial.dart';
import 'screens/form_page.dart' show defOf;
import 'screens/start.dart';
import 'screens/splash.dart';
import 'services/output.dart';
import 'ui/look.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = AppStore(Directory('${(await getApplicationSupportDirectory()).path}/data'));
  await loadVersion();
  await store.load(); // قبل أول إطار: شاشة الفتح تظهر بالشكل الذي اختاره المستخدم
  runApp(EncyclopediaApp(store: store));
}

/// نسخة التجربة وحدها: أول فتح يجد النماذج كلها مملوءة في «المحفوظات».
Future<void> _ready(AppStore store) async {
  await warmUpForms();
  // لو تعذرت الكتابة لا يتوقف التطبيق، ويُعاد في الفتح التالي
  if (!kTrial) await addExamples(store).catchError((_) {});
  if (!kTrial || store.settings[kTrialSeeded] == true) return;
  await store.saveForms(trialForms((d) => defOf(store, d), DateTime.now()));
  await store.setSetting(kTrialSeeded, true);
}

class EncyclopediaApp extends StatefulWidget {
  const EncyclopediaApp({super.key, required this.store, this.home});
  final AppStore store;
  final Widget? home; // للاختبار
  @override
  State<EncyclopediaApp> createState() => _EncyclopediaAppState();
}

class _EncyclopediaAppState extends State<EncyclopediaApp> with WidgetsBindingObserver {
  Look _pick() => LookColor.of(widget.store.lookId).at(LookMode.of(widget.store.modeId).dark(WidgetsBinding.instance.platformDispatcher.platformBrightness));

  @override
  void initState() {
    super.initState();
    Look.cur = _pick();
    _native();
    widget.store.addListener(_look);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    widget.store.removeListener(_look);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// وضع «حسب الموبايل» يتغير معه فوراً والتطبيق مفتوح.
  @override
  void didChangePlatformBrightness() => _look();

  void _look() {
    final l = _pick();
    if (identical(l, Look.cur) || !mounted) return;
    Look.cur = l;
    _native();
    // الألوان تُقرأ من الشكل الظاهر لا من السياق، فتُبنى كل الشاشات المفتوحة من جديد، ومكان المستخدم فيها كما هو
    void again(Element e) {
      e.markNeedsBuild();
      e.visitChildren(again);
    }

    setState(() {});
    (context as Element).visitChildren(again);
  }

  /// شاشة أندرويد القصيرة قبل فتح التطبيق: داكنة في الوضع الليلي (أندرويد 12 فأحدث).
  void _native() => const MethodChannel('taxforms/app').invokeMethod<void>('night', Look.cur.night).catchError((_) {});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
    value: widget.store,
    child: Builder(
      builder: (context) {
        final look = Look.cur, font = context.select((AppStore s) => s.fontScale);
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: (look.solid || look.night ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: look.card,
            systemNavigationBarIconBrightness: look.night ? Brightness.light : Brightness.dark,
          ),
          child: MaterialApp(
            title: kAppName,
            debugShowCheckedModeBanner: false,
            theme: appTheme(look),
            locale: const Locale('ar', 'EG'),
            supportedLocales: const [Locale('ar', 'EG')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            builder: (c, child) {
              // «حجم الخط» فوق إعداد الموبايل، بحد أعلى حتى لا تنكسر الشاشات
              final mq = MediaQuery.of(c), k = (mq.textScaler.scale(100) / 100 * font).clamp(0.85, 1.5);
              return MediaQuery(
                data: mq.copyWith(textScaler: TextScaler.linear(k)),
                child: child!,
              );
            },
            home: widget.home ?? Splash(ready: _ready(widget.store), next: (_) => const Start()),
          ),
        );
      },
    ),
  );
}
