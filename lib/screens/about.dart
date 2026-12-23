import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../ui/look.dart';
import '../ui/widgets.dart';

/// رقم الدعم بالصيغة الدولية لواتساب.
String get waNumber => '2$kSupport';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _open(BuildContext c, List<Uri> uris) async {
    for (final u in uris) {
      try {
        if (await launchUrl(u, mode: LaunchMode.externalApplication)) return;
      } catch (_) {
        // جرّب الطريقة التالية
      }
    }
    await Clipboard.setData(const ClipboardData(text: kSupport));
    if (c.mounted) toast(c, 'لا يوجد تطبيق مناسب على الجهاز، فنسخنا لك الرقم');
  }

  @override
  Widget build(BuildContext context) {
    final blue = Look.of(context).blue;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const PageHead('عن الموسوعة'),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Stack(
                  children: [
                    Positioned.fill(
                      top: blue ? 0 : 128,
                      child: const ColoredBox(
                        color: kBlue,
                        child: CustomPaint(painter: FormGrid()),
                      ),
                    ),
                    Mid(
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
                        child: Column(
                          children: [
                            Container(
                              width: 206,
                              height: 206 * 1405 / 1000,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: Colors.white, width: 4),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.asset('assets/images/about_portrait.jpg', fit: BoxFit.cover, filterQuality: FilterQuality.medium, semanticLabel: 'صورة $kOwner'),
                              ),
                            ),
                            const SizedBox(height: 16),
                            // ثلاثة سطور لا يلتف أي منها، والاسم والوظيفة بنفس الخط والحجم
                            OneLine(kOwner, tx(17, w: w6, c: Colors.white, h: 1.4)),
                            const SizedBox(height: 5),
                            OneLine(kOwnerJob, tx(17, w: w6, c: Colors.white, h: 1.4)),
                            const SizedBox(height: 5),
                            OneLine(kOwnerCenter, tx(14.5, c: kPale, h: 1.4)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Mid(
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'إهداء',
                          style: tx(17, w: w7, c: kBlue),
                        ),
                        const SizedBox(height: 6),
                        Text(kDedication, style: tx(14.2, h: 1.85)),
                        const SizedBox(height: 10),
                        Text(kPrayer, style: tx(14.2, h: 1.85, w: w5)),
                        const SizedBox(height: 20),
                        Text('الدعم الفني والتواصل', style: tx(13, c: kMut)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: MainBtn('اتصال', icon: Icons.call_rounded, onTap: () => _open(context, [Uri.parse('tel:$kSupport')])),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: MainBtn(
                                'واتساب',
                                icon: Icons.chat_rounded,
                                color: kGreen,
                                onTap: () => _open(context, [Uri.parse('whatsapp://send?phone=$waNumber'), Uri.parse('https://wa.me/$waNumber')]),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: SelectableText(kSupport, style: tx(14.5, w: w6)),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          kPersonal,
                          style: tx(11.5, c: kMut),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        const RightsLine(color: kMut),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
