import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import 'data/store.dart';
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

class EncyclopediaApp extends StatelessWidget {
  const EncyclopediaApp({super.key, required this.store, this.home});
  final AppStore store;
  final Widget? home; // للاختبار
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
    value: store,
    child: Builder(
      builder: (context) {
        final look = context.select((AppStore s) => s.blueLook) ? Look.deep : Look.white;
        final font = context.select((AppStore s) => s.fontScale);
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: (look.blue ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.white,
            systemNavigationBarIconBrightness: Brightness.dark,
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
            home: home ?? Splash(ready: warmUpForms(), next: (_) => const Start()),
          ),
        );
      },
    ),
  );
}
