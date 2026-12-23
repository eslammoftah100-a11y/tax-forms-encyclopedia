import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:tax_forms_encyclopedia/forms/forms.dart';

Future<FormStyle> loadStyle() async {
  final l = FontLoader('IBMPlexSansArabic');
  for (final f in ['Regular', 'Bold']) {
    l.addFont(Future.value(ByteData.sublistView(File('assets/fonts/IBMPlexSansArabic-$f.ttf').readAsBytesSync())));
  }
  await l.load();
  final codec = await ui.instantiateImageCodec(File('assets/images/eta_emblem.png').readAsBytesSync());
  return FormStyle(emblem: (await codec.getNextFrame()).image);
}

/// خطوط الواجهة كما في pubspec، والأيقونات.
Future<void> loadUiFonts() async {
  await loadStyle();
  Future<void> add(String family, String path) => (FontLoader(family)..addFont(Future.value(ByteData.sublistView(File(path).readAsBytesSync())))).load();
  await add('Alexandria', 'assets/fonts/Alexandria.ttf');
  await add('Amiri', 'assets/fonts/Amiri-Bold.ttf');
  final sdk = Platform.environment['FLUTTER_ROOT'] ?? File(Platform.resolvedExecutable).parent.parent.parent.parent.path;
  final icons = File('$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) await add('MaterialIcons', icons.path);
}
