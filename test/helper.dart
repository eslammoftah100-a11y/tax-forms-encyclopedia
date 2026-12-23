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
