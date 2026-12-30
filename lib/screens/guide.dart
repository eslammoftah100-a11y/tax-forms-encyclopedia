import 'package:material_ui/material_ui.dart';

import '../data/releases.dart';
import '../ui/look.dart';
import '../ui/update_sheet.dart';
import '../ui/widgets.dart';

/// «ما الجديد»: تظهر مرة واحدة عند أول فتح بعد التحديث.
class WhatsNewScreen extends StatelessWidget {
  const WhatsNewScreen({super.key, required this.onDone});
  final VoidCallback onDone;
  @override
  Widget build(BuildContext context) {
    final l = Look.of(context), r = kCurrentRelease;
    return Scaffold(
      backgroundColor: l.head,
      body: HeadBack(
        child: SafeArea(
          child: Mid(
            Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 36, 24, 10),
                    children: [
                      Center(
                        child: Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(color: l.headTile, shape: BoxShape.circle),
                          child: Icon(Icons.auto_awesome_rounded, size: 40, color: l.headIcon),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'ما الجديد في الموسوعة',
                        style: tx(20, w: w7, c: l.headTitle),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        'الإصدار ${r.version}',
                        style: tx(13, c: l.headMut),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                        decoration: BoxDecoration(color: l.headTile, borderRadius: BorderRadius.circular(14)),
                        child: Column(
                          children: [for (final t in r.items) CheckLine(t, color: l.headInk, tick: l.solid ? Colors.white : kGreen)],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
                  child: MainBtn('تمام', color: l.headBtn, onTap: onDone),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// سجل كل الإصدارات من الأحدث.
class ReleasesScreen extends StatelessWidget {
  const ReleasesScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        const PageHead('ما الجديد', sub: 'كل الإصدارات من الأحدث'),
        Expanded(
          child: Mid(
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                for (final r in kReleases)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: kCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: kLine, width: 1.2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Text(
                              'الإصدار ${r.version}',
                              style: tx(15.5, w: w7, c: kBlue),
                            ),
                            if (r == kCurrentRelease)
                              Container(
                                margin: const EdgeInsetsDirectional.only(start: 10),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                                decoration: BoxDecoration(color: kSoft, borderRadius: BorderRadius.circular(20)),
                                child: Text(
                                  'الحالي',
                                  style: tx(11.5, w: w6, c: kGreenInk),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        for (final t in r.items) CheckLine(t),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// قسم من دليل المستخدم.
class GuideSection {
  const GuideSection(this.icon, this.title, this.steps);
  final IconData icon;
  final String title;
  final List<String> steps;
}

const kGuide = <GuideSection>[
  GuideSection(Icons.search_rounded, 'المجموعات والبحث', [
    'الشاشة الأولى «الموسوعة» فيها إحدى عشرة مجموعة. اضغط على المجموعة لترى نماذجها، ونماذج الموضوع الواحد وراء بعضها تحت عنوانه.',
    'الرقم على يسار المجموعة عدد نماذجها، وتحته كم نموذجاً منها جاهز. الباقي ينزل مع التحديثات.',
    'اكتب في خانة البحث رقم النموذج مثل «2 طعن»، أو أي كلمة من اسمه. البحث يشمل كل النماذج دائماً.',
    'تنقل بين «الموسوعة» و«المحفوظات» و«جهاتي» و«المزيد» بالضغط على الأيقونة، أو بسحب الشاشة يميناً ويساراً. المستطيل الأخضر يبين مكانك.',
    'زر الرجوع يمسح البحث أولاً، ثم يرجع خطوة واحدة كل مرة.',
  ]),
  GuideSection(Icons.star_outline_rounded, 'أقسامي ومفضلتي', [
    'في الشاشة الأولى اضغط «أقسامي»، وعلّم على أقسام عملك أو موضوعات منها مثل «الحجز الإداري»، ثم «حفظ». تظهر وحدها، والنماذج الجديدة فيها تنضم تلقائياً.',
    '«الكل» يعرض كل الأقسام، و«أقسامي» يرجع لاختيارك، و«تعديل» يغيره. و«إلغاء الكل» ثم «حفظ» يعيد الشاشة كما كانت.',
    'اضغط النجمة بجانب أي نموذج فيظهر تحت «مفضلتي» أعلى الشاشة الأولى، واضغطها ثانية لإزالته.',
    'اختيارك ومفضلتك محفوظان على جهازك، ويدخلان في النسخة الاحتياطية.',
  ]),
  GuideSection(Icons.description_outlined, 'النموذج فارغاً', [
    'اضغط على اسم النموذج لترى صورته ومادته في القانون.',
    'اضغط على الصورة لتكبيرها، ومنها تشاركه أو تطبعه فارغاً لتكتبه بخط اليد.',
    '«املأ النموذج» يفتح خاناته.',
    'في صفحة «طلب إنهاء منازعة ضريبية»: لو صدر قانون تجديد أحدث، اضغط على «اضغط هنا لتعديل رقم القانون» واكتب رقمه وسنته. علامة المعلومات بجانبه تشرح السبب.',
  ]),
  GuideSection(Icons.edit_note_rounded, 'ملء نموذج', [
    'الأقسام مرقمة على جانب الشاشة. اضغط على القسم، أو اسحب الشاشة لليمين للقسم التالي. العلامة الخضراء معناها أن خاناته اكتملت.',
    'اكتب في أي قسم بأي ترتيب، ولا توجد خانة إلزامية: الخانة الفارغة تُطبع نقطاً كالأصل.',
    'العداد فوق الخانة يبين المساحة المتاحة لها في النموذج، ولا يقبل أكثر منها.',
    'خانات الأرقام تقبل الأرقام فقط. لو كان رقم التسجيل أو الرقم القومي ناقصاً يظهر السبب تحت خانته عند الحفظ.',
    'لو خرجت قبل الحفظ يسألك التطبيق أولاً، فلا يضيع ما كتبته.',
  ]),
  GuideSection(Icons.mic_none_rounded, 'الكتابة بالصوت', [
    'اضغط على الميكروفون بجانب الخانة وتكلم، فيُكتب كلامك بعد المكتوب فيها. اضغط مرة أخرى للإيقاف.',
    'أول مرة فقط يطلب الموبايل إذن الميكروفون.',
    'التحويل من الكلام إلى نص تقوم به خدمة الصوت في موبايلك نفسه، وقد تحتاج إلى إنترنت. التطبيق لا يسجل صوتك.',
  ]),
  GuideSection(Icons.print_outlined, 'المعاينة والطباعة والمشاركة', [
    '«معاينة» تعرض الصفحات كما ستُطبع، وتكبرها بإصبعين.',
    '«مشاركة PDF» ترسل النموذج جاهزاً للطباعة، ومنها واتساب والبريد.',
    'Word يخرج بنفس الشكل وقابلاً للتعديل على الكمبيوتر.',
    '«طباعة» ترسله لأي طابعة متصلة بالموبايل.',
    'بيان فواتير الشراء وأذون الإفراج وحافظة ضريبة الدخل لها زر Excel أيضاً: الملف بعنوانه وشكله، وغير محمي، فتضيف فيه ما تشاء من سطور وأعمدة. سطر الإجمالي يجمع ما تضيفه فوقه.',
  ]),
  GuideSection(Icons.folder_copy_outlined, 'المحفوظات', [
    '«حفظ على الجهاز» يضع النموذج في «المحفوظات»، وتحته اسم الممول والفترة وتاريخ الحفظ.',
    'النماذج الجديدة ينزل معها مثال مملوء ببيانات وهمية، أول اسمه «مثال». عدّله أو احذفه كما تريد.',
    'تظهر كل النماذج المحفوظة معاً، الأحدث أولاً. وتحت البحث ثلاث قوائم تستخدمها وحدها أو معاً.',
    '«كل النماذج»: اختر نموذجاً واحداً لعرضه، أو ابحث عنه برقمه أو اسمه. ما له محفوظات عندك يأتي أولاً وبجانبه عدده.',
    '«كل الفترات»: آخر أسبوع، أو الشهر الحالي، أو الشهر السابق، أو شهر وسنة تختارهما. الفترة بتاريخ آخر حفظ، وهو المكتوب تحت كل نموذج.',
    '«الأحدث أولاً»: غيّر الترتيب إلى الأقدم أولاً أو أبجدي. و«عرض الكل» يرجع كل شيء كما كان.',
    'ابحث بالاسم أو برقم التسجيل، وافتح النموذج ثم اضغط «تعديل» أو «عرض ومشاركة وطباعة».',
    'للحذف اضغط علامة السلة بجانب النموذج في القائمة، أو أعلى شاشته. تظهر رسالة تأكيد باسمه أولاً، ولا يُحذف قبل أن تضغط «حذف».',
    'المحذوف يبقى في «سلة المهملات» من «المزيد» 30 يوماً، ويمكنك استرجاعه. أما «حذف نهائي» من السلة فلا رجوع فيه.',
  ]),
  GuideSection(Icons.account_balance_outlined, 'جهاتي', [
    'اختيارية: سجّل مأموريتك أو لجنتك أو مكتبك مرة واحدة، فتنزل بياناتها في كل نموذج جديد.',
    'لو سجلت أكثر من جهة، اختر منها داخل النموذج من الشريط الأخضر.',
    'جهة واحدة من كل نوع تنزل تلقائياً، وتقدر توقف ذلك من شاشة الجهة.',
  ]),
  GuideSection(Icons.palette_outlined, 'اللون والوضع وحجم الخط', [
    'من «المزيد» اختر اللون: أبيض أو أزرق أو أخضر أو رملي.',
    'والوضع: نهاري، أو ليلي، أو «حسب الموبايل» فيتغير مع إعداد جهازك. ورقة النموذج تبقى بيضاء دائماً.',
    '«حجم الخط» أربع درجات لكلام التطبيق، ولا تغير النماذج المطبوعة.',
  ]),
  GuideSection(Icons.save_alt_rounded, 'النسخة الاحتياطية', [
    'من «المزيد» ثم «النسخة الاحتياطية»: ملف واحد فيه محفوظاتك وجهاتك، تحفظه حيث تختار.',
    'على موبايل جديد أو بعد إعادة التثبيت اضغط «استرجاع من ملف» واختره. لا يُحذف شيء من الموجود.',
  ]),
  GuideSection(Icons.system_update_rounded, 'التحديثات', [
    'عند فتح التطبيق ومعك إنترنت تظهر «يوجد تحديث جديد» لو نزلت نسخة أحدث. اضغط «تحديث الآن» أو «لاحقاً».',
    'التنزيل يستمر في الخلفية ومعه نسبته، ولو انقطع الإنترنت يكمل من حيث توقف.',
    'عند «التحديث جاهز للتثبيت» اضغط «تثبيت الآن»، ثم «تثبيت» في رسالة أندرويد. محفوظاتك تبقى كما هي.',
    'للبحث بنفسك: «المزيد» ثم «عن التطبيق والتحديثات» ثم «البحث عن تحديث».',
  ]),
  GuideSection(Icons.support_agent_rounded, 'الدعم الفني', ['من «المزيد» ثم «عن التطبيق والتحديثات»: اتصال أو واتساب على $kSupport.', 'لو في ملاحظة على نموذج، أرسل صورته مع رقمه.']),
];

/// دليل المستخدم: بطاقة لكل قسم، تفتح على خطواته المرقمة.
class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        const PageHead('دليل المستخدم', sub: 'اضغط على القسم لترى خطواته'),
        Expanded(
          child: Mid(
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                for (final g in kGuide)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
                    foregroundDecoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: kLine, width: 1.2),
                    ),
                    child: Material(
                      color: kCard,
                      child: ExpansionTile(
                        shape: const Border(),
                        collapsedShape: const Border(),
                        iconColor: kBlue,
                        collapsedIconColor: kMut,
                        tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                        leading: Icon(g.icon, color: kBlue, size: 25),
                        title: Text(g.title, style: tx(14.8, w: w6)),
                        children: [
                          for (final (i, t) in g.steps.indexed)
                            Padding(
                              padding: const EdgeInsets.only(top: 9),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 25,
                                    height: 25,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(color: kWash, shape: BoxShape.circle),
                                    child: Text(
                                      '${i + 1}',
                                      style: tx(12, w: w7, c: kBlue, h: 1.1),
                                      textScaler: TextScaler.noScaling,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text(t, style: tx(13.4, h: 1.75))),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
