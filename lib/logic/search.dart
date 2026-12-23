/// توحيد النص العربي للبحث: بلا تشكيل ولا همزات، والأرقام لاتينية.
library;

String _fold(int r) {
  if (r >= 0x64B && r <= 0x652 || r == 0x640 || r == 0x670) return ''; // تشكيل وتطويل
  if (r >= 0x660 && r <= 0x669) return String.fromCharCode(r - 0x660 + 0x30);
  if (r >= 0x6F0 && r <= 0x6F9) return String.fromCharCode(r - 0x6F0 + 0x30);
  return switch (r) {
    0x622 || 0x623 || 0x625 || 0x671 => 'ا',
    0x649 || 0x626 => 'ي',
    0x624 => 'و',
    0x629 => 'ه',
    _ => String.fromCharCode(r),
  };
}

String norm(String t) => t.toLowerCase().runes.map(_fold).join().replaceAll(RegExp(r'\s+'), ' ').trim();

String digitsOf(String t) => norm(t).replaceAll(RegExp(r'[^0-9]'), '');

/// كل كلمات البحث موجودة في النص، بأي ترتيب.
bool matches(String text, String query) {
  final t = norm(text);
  return norm(query).split(' ').every(t.contains);
}

/// مواضع كلمات البحث داخل [text] كما هو مكتوب، لإبرازها. مرتبة وبلا تداخل.
List<(int, int)> hitRanges(String text, String query) {
  final words = norm(query).split(' ').where((w) => w.isNotEmpty);
  final b = StringBuffer(), at = <int>[]; // موضع كل حرف موحّد في النص الأصلي
  for (var i = 0; i < text.length; i++) {
    final f = _fold(text[i].toLowerCase().codeUnitAt(0));
    b.write(f);
    if (f.isNotEmpty) at.add(i);
  }
  final t = b.toString(), out = <(int, int)>[];
  for (final w in words) {
    for (var i = t.indexOf(w); i >= 0; i = t.indexOf(w, i + w.length)) {
      out.add((at[i], at[i + w.length - 1] + 1));
    }
  }
  out.sort((a, b) => a.$1 - b.$1);
  final clean = <(int, int)>[];
  for (final r in out) {
    if (clean.isEmpty || r.$1 >= clean.last.$2) {
      clean.add(r);
    } else if (r.$2 > clean.last.$2) {
      clean.last = (clean.last.$1, r.$2);
    }
  }
  return clean;
}
