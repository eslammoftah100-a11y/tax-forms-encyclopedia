# موسوعة النماذج الضريبية

تطبيق لملء نماذج قانون الإجراءات الضريبية الموحد كقوالب رقمية مطابقة للأصل، وإخراجها PDF وWord. كل البيانات على الجهاز فقط. الإنترنت للتحديث من داخل التطبيق وحده (قراءة بلا إرسال)، والتطبيق يعمل كاملاً بدونه.

- `lib/forms`: محرك القوالب (انظر `ENGINE.md` للمزامنة).
- `lib/catalog.dart`: فهرس النماذج الـ55 والمتاح منها.
- `lib/data` و`lib/logic`: الحفظ المحلي ومنطق الملء، بلا واجهة.
- `lib/ui` و`lib/screens`: الهوية (شكلان: أبيض وأزرق) والشاشات.

- التحديث: `lib/services/update_service.dart` (العنوان `kUpdateUrl`) و`lib/ui/update_sheet.dart`. قبل كل نسخة: رقمها في `pubspec.yaml` وأول `lib/data/releases.dart` معاً (وعليهما اختبار)، و`latest.json` في مستودع التنزيل بعد نجاح البناء والنشر فقط.

الاختبارات: `flutter test`. صور الشاشات: `flutter test test/screens_shots_test.dart` ثم `build/shots`. الأيقونات: `flutter test tool/icons_test.dart`. نسخة أندرويد: رفع فرع `release/…`.

عمل شخصي، وليس تطبيقاً رسمياً لمصلحة الضرائب المصرية. © 2027 Eslam Moftah
