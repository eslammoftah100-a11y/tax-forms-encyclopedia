import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/store.dart';
import '../ui/look.dart';
import '../ui/widgets.dart';
import 'bodies.dart';
import 'home.dart';
import 'more.dart';
import 'saved.dart';

/// الأقسام الأربعة: الموسوعة، المحفوظات، جهاتي، المزيد.
class Shell extends StatefulWidget {
  const Shell({super.key, this.tab = 0});
  final int tab;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  late int _tab = widget.tab;
  static const _tabs = [(Icons.menu_book_rounded, 'الموسوعة'), (Icons.folder_copy_outlined, 'المحفوظات'), (Icons.account_balance_outlined, 'جهاتي'), (Icons.tune_rounded, 'المزيد')];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && context.read<AppStore>().damaged.isNotEmpty) {
        toast(context, 'تعذرت قراءة بعض البيانات المحفوظة، واحتفظنا بنسخة منها على الجهاز');
      }
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _tab == 0,
    onPopInvokedWithResult: (did, _) => did ? null : setState(() => _tab = 0),
    child: Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          HomeTab(active: _tab == 0, openSaved: () => setState(() => _tab = 1)),
          const SavedTab(),
          const BodiesTab(),
          const MoreTab(),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: kLine)),
        ),
        child: SafeArea(
          top: false,
          child: Mid(
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.12,
              child: Row(
                children: [
                  for (final (i, (ic, l)) in _tabs.indexed)
                    Expanded(
                      child: Semantics(
                        selected: i == _tab,
                        button: true,
                        child: InkWell(
                          onTap: () {
                            FocusScope.of(context).unfocus();
                            setState(() => _tab = i);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(ic, size: 23, color: i == _tab ? kBlue : kMut),
                                const SizedBox(height: 3),
                                Text(
                                  l,
                                  style: tx(11.5, w: i == _tab ? w6 : FontWeight.w400, c: i == _tab ? kBlue : kMut),
                                ),
                              ],
                            ),
                          ),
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
