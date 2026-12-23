import 'package:material_ui/material_ui.dart';

import '../ui/logo.dart';
import '../ui/look.dart';

/// شاشة الفتح: شعار المصلحة أعلى اليسار، ولوجو الموسوعة في المنتصف، و«إعداد وتصميم» أسفلها.
class Splash extends StatefulWidget {
  const Splash({super.key, required this.ready, required this.next});
  final Future<void> ready;
  final WidgetBuilder next;
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void initState() {
    super.initState();
    _go();
  }

  Future<void> _go() async {
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _a.forward() : null);
    await Future.wait([Future<void>.delayed(const Duration(milliseconds: 1900)), widget.ready.timeout(const Duration(seconds: 6)).catchError((_) {})]);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (c, _, _) => widget.next(c),
        transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 280),
      ),
    );
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = Look.of(context), still = MediaQuery.disableAnimationsOf(context);
    double at(double from, double to) => still ? 1 : Curves.easeOutCubic.transform(((_a.value - from) / (to - from)).clamp(0.0, 1.0));
    return Scaffold(
      backgroundColor: l.head,
      body: HeadBack(
        child: SizedBox.expand(
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.2,
            child: AnimatedBuilder(
              animation: _a,
              builder: (context, _) => LayoutBuilder(
                builder: (context, box) => Stack(
                  children: [
                    Positioned(top: MediaQuery.paddingOf(context).top + 18, left: 24, child: const Emblem(56)),
                    // ألسنة المجموعات الخمس تخرج من حافة الشاشة واحداً بعد الآخر
                    for (var i = 0; i < 5; i++)
                      Positioned(
                        right: -20 * (1 - at(i * 0.1, i * 0.1 + 0.4)),
                        top: box.maxHeight * 0.3 + i * box.maxHeight * 0.078,
                        child: Container(
                          width: i == 2 ? 16 : 9,
                          height: box.maxHeight * 0.068,
                          decoration: BoxDecoration(
                            color: i == 2 ? kGreen : (l.blue ? const Color(0xFF7FA3D4) : kBlue),
                            borderRadius: const BorderRadius.horizontal(left: Radius.circular(7)),
                          ),
                        ),
                      ),
                    Positioned.fill(
                      top: MediaQuery.paddingOf(context).top + 74,
                      bottom: MediaQuery.paddingOf(context).bottom + 18,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 26),
                        child: Column(
                          children: [
                            Expanded(
                              child: Opacity(
                                opacity: at(0.1, 0.7),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(
                                        width: 150,
                                        height: 150,
                                        child: CustomPaint(
                                          painter: l.blue ? const VolumeLogo() : const VolumeLogo(page: kBlue, ink: Colors.white, tabs: Color(0xFF7FA3D4)),
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      Text(
                                        'موسوعة',
                                        style: tx(40, w: w7, c: l.headTitle, h: 1.2),
                                      ),
                                      NameTm('النماذج الضريبية', tx(25, w: w5, c: l.headInk, h: 1.3)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            OwnerBlock(ink: l.headInk, mut: l.headMut),
                            const SizedBox(height: 16),
                            RightsLine(color: l.headMut, size: 10.5),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
