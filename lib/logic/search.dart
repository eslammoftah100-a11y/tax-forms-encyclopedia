/// توحيد النص العربي للبحث: بلا تشكيل ولا همزات، والأرقام لاتينية.
library;

String norm(String t) {
  final b = StringBuffer();
  for (final r in t.toLowerCase().runes) {
    if (r >= 0x64B && r <= 0x652 || r == 0x640 || r == 0x670) continue; // تشكيل وتطويل
    if (r >= 0x660 && r <= 0x669) {
      b.writeCharCode(r - 0x660 + 0x30);
    } else if (r >= 0x6F0 && r <= 0x6F9) {
      b.writeCharCode(r - 0x6F0 + 0x30);
    } else {
      b.write(switch (r) {
        0x622 || 0x623 || 0x625 || 0x671 => 'ا',
        0x649 || 0x626 => 'ي',
        0x624 => 'و',
        0x629 => 'ه',
        _ => String.fromCharCode(r),
      });
    }
  }
  return b.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

String digitsOf(String t) => norm(t).replaceAll(RegExp(r'[^0-9]'), '');

/// كل كلمات البحث موجودة في النص، بأي ترتيب.
bool matches(String text, String query) {
  final t = norm(text);
  return norm(query).split(' ').every(t.contains);
}
