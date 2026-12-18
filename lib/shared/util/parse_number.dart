/// Parses a number typed the Vietnamese way. Returns null if unreadable.
///
/// Rules (spaces / NBSP are ignored; a leading "-" is kept so callers can reject it):
/// - "," alone once  -> decimal comma:        "4,5" = 4.5, "2,400" = 2.4
/// - both "." and "," -> the LAST one is the decimal mark, the other is grouping:
///   "1.234,56" = 1234.56, "1,234.56" = 1234.56
/// - repeated "." or "," (only one kind) -> grouping, groups must be 3 digits:
///   "1.234.567" = 1234567
/// - "." once with exactly 3 digits after it -> thousands separator: "2.400" = 2400,
///   EXCEPT when the integer part is 0 ("0.500" = 0.5) or [small] is true
///   (metre / cm / % / m2 fields, where "2.400" can only mean 2.4).
/// - any other single "." -> decimal point: "3.5" = 3.5
/// - leading separator is ok (",5" = 0.5); trailing separator or letters -> null.
double? parseNumber(String? input, {bool small = false}) {
  if (input == null) return null;
  var s = input.replaceAll(RegExp(r'[\s  ]'), '');
  final neg = s.startsWith('-');
  if (neg) s = s.substring(1);
  if (!RegExp(r'^[\d.,]+$').hasMatch(s) || RegExp(r'[.,]$').hasMatch(s)) {
    return null;
  }
  if (RegExp(r'^[.,]').hasMatch(s)) s = '0$s';
  final dots = '.'.allMatches(s).length, commas = ','.allMatches(s).length;
  String norm;
  if (dots > 0 && commas > 0) {
    final dec = s.lastIndexOf('.') > s.lastIndexOf(',') ? '.' : ',';
    final grp = dec == '.' ? ',' : '.';
    if (dec.allMatches(s).length != 1 ||
        s.substring(s.indexOf(dec)).contains(grp)) {
      return null;
    }
    norm = s.replaceAll(grp, '').replaceAll(dec, '.');
  } else if (dots + commas > 1) {
    final parts = s.split(dots > 0 ? '.' : ',');
    final ok = parts.first.length <= 3 &&
        parts.skip(1).every((p) => p.length == 3) &&
        int.parse(parts.first) != 0;
    if (!ok) return null;
    norm = parts.join();
  } else if (dots + commas == 1) {
    final parts = s.split(dots > 0 ? '.' : ',');
    final thousands =
        dots == 1 && !small && parts[1].length == 3 && int.parse(parts[0]) != 0;
    norm = thousands ? parts.join() : parts.join('.');
  } else {
    norm = s;
  }
  final v = double.tryParse(norm);
  if (v == null || !v.isFinite) return null;
  return neg ? -v : v;
}
