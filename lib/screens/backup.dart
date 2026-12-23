import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/store.dart';
import '../ui/look.dart';
import '../ui/update_sheet.dart';
import '../ui/widgets.dart';

/// النسخة الاحتياطية: ملف يختار المستخدم مكان حفظه بنفسه، ويسترجع منه بعد تغيير الموبايل أو إعادة التثبيت.
class BackupScreen extends StatelessWidget {
  const BackupScreen({super.key});

  /// للاختبارات: بدل شاشتي الحفظ والاختيار في النظام.
  @visibleForTesting
  static Future<bool> Function(String name, Uint8List bytes)? debugSave;
  @visibleForTesting
  static Future<Uint8List?> Function()? debugPick;

  static Future<bool> _saveFile(String name, Uint8List bytes) async => await FilePicker.saveFile(fileName: name, bytes: bytes, mimeType: 'application/json') != null;

  static Future<Uint8List?> _pickFile() async {
    final r = await FilePicker.pickFiles(type: FileType.any);
    return r.isEmpty ? null : await r.first.xFile.readAsBytes();
  }

  Future<void> _save(BuildContext context, AppStore s) async {
    final now = DateTime.now();
    try {
      final ok = await (debugSave ?? _saveFile)('موسوعة-النماذج-${now.year}-${now.month}-${now.day}.json', utf8.encode(s.backupText(now)));
      if (!ok) return;
      await s.setSetting('lastBackup', now.toIso8601String()).catchError((_) {}); // الملف حُفظ، وهذا تاريخه فقط
      if (context.mounted) toast(context, 'تم حفظ النسخة الاحتياطية');
    } catch (_) {
      if (context.mounted) toast(context, 'لم تُحفظ النسخة. اختر مكاناً آخر وحاول مرة أخرى.');
    }
  }

  Future<void> _restore(BuildContext context, AppStore s) async {
    try {
      final bytes = await (debugPick ?? _pickFile)();
      if (bytes == null || !context.mounted) return;
      final b = AppStore.readBackup(utf8.decode(bytes, allowMalformed: true));
      if (b == null) return toast(context, 'هذا الملف ليس نسخة احتياطية من الموسوعة');
      final when = b.at == null ? '' : ' بتاريخ ${dmy(b.at!)}';
      final ok = await confirm(
        context,
        'استرجاع النسخة؟',
        'فيها ${countOf(b.forms.length)}، و${b.bodies.isEmpty ? 'لا جهات' : 'جهات: ${b.bodies.length}'}$when. تُضاف إلى الموجود على جهازك ولا يُحذف شيء، ولو النموذج موجود في الاثنين يبقى الأحدث.${b.settings.isEmpty ? '' : ' أما الشكل وحجم الخط ورقم القانون فتصبح كما في النسخة.'}',
        'استرجاع',
      );
      if (!ok || !context.mounted) return;
      await act(context, () => s.restoreBackup(b), done: 'تم استرجاع النسخة الاحتياطية', failed: 'لم تُسترجع النسخة');
    } catch (_) {
      if (context.mounted) toast(context, 'تعذر فتح الملف');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppStore>(), last = DateTime.tryParse('${s.settings['lastBackup']}');
    return Scaffold(
      body: Column(
        children: [
          PageHead('النسخة الاحتياطية', sub: last == null ? 'لم تحفظ نسخة بعد' : 'آخر نسخة ${dmy(last)}'),
          Expanded(
            child: Mid(
              ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                children: [
                  Text('محفوظاتك على هذا الموبايل وحده، وتُحذف معه أو مع التطبيق. النسخة ملف واحد تحفظه حيث تختار.', style: tx(14, h: 1.8)),
                  const SizedBox(height: 12),
                  CheckLine('فيها الآن: ${countOf(s.forms.length)}${s.bodies.isEmpty ? '' : '، وجهاتك (${s.bodies.length})'}، وإعدادات التطبيق'),
                  const CheckLine('الملف غير مشفر وفيه بيانات النماذج، فاحفظه في مكان خاص بك'),
                  const SizedBox(height: 20),
                  MainBtn('حفظ نسخة احتياطية', icon: Icons.save_alt_rounded, onTap: () => _save(context, s)),
                  const SizedBox(height: 12),
                  MainBtn('استرجاع من ملف', icon: Icons.restore_rounded, outline: true, onTap: () => _restore(context, s)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
