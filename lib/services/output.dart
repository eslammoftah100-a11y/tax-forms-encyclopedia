/// إخراج النماذج: تجهيز الشعار والخط، وملفا PDF وWord، والمشاركة والطباعة.
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../forms/forms.dart';

/// للاختبارات: بدل تسليم الملف للنظام. يستلم الاسم ويرجع نتيجته.
@visibleForTesting
Future<bool> Function(String name)? debugDeliver;

FormStyle? _style;

/// الشعار يُمرَّر للمحرك مدخلاً، ويُحمَّل مرة واحدة.
Future<FormStyle> formStyle() async {
  if (_style != null) return _style!;
  final d = await rootBundle.load('assets/images/eta_emblem.png');
  final codec = await ui.instantiateImageCodec(d.buffer.asUint8List());
  return _style = FormStyle(emblem: (await codec.getNextFrame()).image, font: 'IBMPlexSansArabic');
}

/// يُنادى عند فتح التطبيق: يحمّل الشعار ويرسم نصاً بخطي النماذج مرة، حتى لا يخرج أول نموذج ناقص الحروف.
Future<void> warmUpForms() async {
  final st = await formStyle();
  final imgs = await renderForm(formWarmUp, const {}, st, k: 1);
  for (final i in imgs) {
    i.dispose();
  }
}

const formWarmUp = FormDef(
  id: 'warm-up',
  title: '',
  formNo: '',
  crop: [0, 0, 1000, 1414],
  pages: [
    [
      FText(950, 100, 'ءآأؤإئابةتثجحخدذرزسشصضطظعغـفقكلمنهوىي ًٌٍَُِّْ 0123456789 ٠١٢٣٤٥٦٧٨٩ /:.,()«»-', size: 30),
      FText(950, 200, 'ءآأؤإئابةتثجحخدذرزسشصضطظعغـفقكلمنهوىي ًٌٍَُِّْ 0123456789 ٠١٢٣٤٥٦٧٨٩ /:.,()«»-', size: 30, bold: true),
      FEmblem(100, 300, 160),
    ],
  ],
);

Future<Uint8List> _asset(String p) async {
  final d = await rootBundle.load(p);
  return d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes);
}

Future<Uint8List> formWord(FormDef def, FValues v) async => formDocx(
  def,
  v,
  await _asset('assets/images/eta_emblem_docx.png'),
  fontRegular: await _asset('assets/fonts/IBMPlexSansArabic-Regular.ttf'),
  fontBold: await _asset('assets/fonts/IBMPlexSansArabic-Bold.ttf'),
);

/// ملف مؤقت باسم مفهوم. الملفات المؤقتة السابقة تُمسح أولاً، فلا تتراكم بيانات الممولين.
Future<File> tempFile(String name, Uint8List bytes) async {
  final dir = Directory('${(await getTemporaryDirectory()).path}/out');
  if (await dir.exists()) await dir.delete(recursive: true);
  await dir.create(recursive: true);
  return File('${dir.path}/$name').writeAsBytes(bytes, flush: true);
}

/// يرجع true حين يختار المستخدم تطبيقاً يستلم الملف، وfalse لو أغلق القائمة.
Future<bool> shareBytes(String name, Uint8List bytes) async {
  if (debugDeliver case final d?) return d(name);
  final f = await tempFile(name, bytes);
  return (await SharePlus.instance.share(ShareParams(files: [XFile(f.path)], fileNameOverrides: [name]))).status == ShareResultStatus.success;
}

/// يرجع true حين تُسلَّم الصفحات للطابعة، وfalse لو أغلق شاشة الطباعة.
Future<bool> printPdf(String name, Uint8List bytes) => debugDeliver?.call(name) ?? Printing.layoutPdf(onLayout: (_) async => bytes, name: name);

/// يفتح الملف في التطبيق المناسب على الجهاز. يرجع false إن لم يوجد تطبيق يفتحه.
Future<bool> openBytes(String name, Uint8List bytes) async => debugDeliver != null ? debugDeliver!(name) : (await OpenFilex.open((await tempFile(name, bytes)).path)).type == ResultType.done;

/// ملف Excel للبيانات الجدولية؛ الشعار لا يدخل إلا إن كان في النموذج.
Future<Uint8List> formExcel(FormDef def, FValues v) async => formXlsx(def, v, emblem: formHasEmblem(def) ? await _asset('assets/images/eta_emblem_docx.png') : null);
