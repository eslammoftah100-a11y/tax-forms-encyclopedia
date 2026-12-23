import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/releases.dart';
import '../data/store.dart';
import 'guide.dart';
import 'intro.dart';
import 'shell.dart';

/// بعد شاشة الفتح: التعريف أول مرة، أو «ما الجديد» مرة واحدة بعد التحديث، ثم الأقسام.
class Start extends StatelessWidget {
  const Start({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppStore>(), now = kCurrentRelease.build;
    // «ما الجديد» لمن يستخدم التطبيق من قبل فقط: أول فتح يكتفي بالتعريف
    if (!s.introDone) return IntroScreen(onDone: () => s.markSeen(now));
    if (s.lastBuild < now) return WhatsNewScreen(onDone: () => s.markSeen(now));
    return const Shell();
  }
}
