import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// الكتابة بالصوت كما في السايح: الكلام يُكتب كما هو بلا تعديل، بخدمة التعرف على الكلام الموجودة في الموبايل.
/// إذن الميكروفون يُطلب عند أول ضغطة فقط، والتطبيق لا يسجل الصوت ولا يحفظه.
class Speech extends ChangeNotifier {
  Speech._();
  static final Speech instance = Speech._();
  final _stt = SpeechToText();
  bool _ready = false;
  Object? activeOwner;

  /// مستوى الصوت من 0 إلى 1، لتتحرك موجة الميكروفون مع الكلام.
  final level = ValueNotifier<double>(0);

  Future<void> _cue(bool on) async {
    try {
      on ? await HapticFeedback.mediumImpact() : await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  void _ended() {
    if (activeOwner == null) return;
    activeOwner = null;
    level.value = 0;
    _cue(false);
    notifyListeners();
  }

  bool isListening(Object owner) => activeOwner == owner;

  Future<bool> _ensure() async {
    if (_ready) return true;
    try {
      _ready = await _stt.initialize(onStatus: (s) => s == 'done' || s == 'notListening' ? _ended() : null, onError: (_) => _ended());
    } catch (_) {
      _ready = false;
    }
    return _ready;
  }

  Future<void> stop([Object? owner]) async {
    if (activeOwner == null || (owner != null && owner != activeOwner)) return;
    try {
      await _stt.stop();
    } catch (_) {}
    _ended();
  }

  /// يبدأ الاستماع لخانة [owner] أو يوقفه. يرجع رسالة إن تعذر.
  Future<String?> toggle(Object owner, void Function(String text) onText) async {
    if (activeOwner == owner) {
      await stop();
      return null;
    }
    if (!await _ensure()) return 'الكتابة بالصوت غير متاحة: اسمح للتطبيق بالميكروفون من إعدادات الموبايل';
    if (activeOwner != null) await _stt.stop();
    activeOwner = owner;
    notifyListeners();
    String? locale;
    try {
      final all = await _stt.locales();
      bool ar(LocaleName l, String p) => l.localeId.replaceAll('-', '_').startsWith(p);
      locale = (all.where((l) => ar(l, 'ar_EG')).firstOrNull ?? all.where((l) => ar(l, 'ar')).firstOrNull)?.localeId;
    } catch (_) {}
    await _cue(true);
    if (activeOwner != owner) return null;
    try {
      await _stt.listen(
        onResult: (r) => activeOwner == owner || r.finalResult ? onText(r.recognizedWords) : null,
        onSoundLevelChange: (db) => level.value = ((db + 2) / 12).clamp(0.0, 1.0),
        listenOptions: SpeechListenOptions(
          localeId: locale ?? 'ar_EG',
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
          pauseFor: const Duration(seconds: 4),
          listenFor: const Duration(minutes: 2),
        ),
      );
    } catch (_) {
      _ended();
      return 'لم يبدأ الاستماع. حاول مرة أخرى.';
    }
    return null;
  }
}
