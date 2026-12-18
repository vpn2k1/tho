const maxPieces = 10000;

class Piece {
  const Piece(this.len, this.qty);
  final double len;
  final int qty;
}

class CutParse {
  const CutParse(this.pieces, this.bad);
  final List<Piece> pieces;

  /// Items that could not be read, verbatim (reported to the user, never dropped silently).
  final List<String> bad;
}

class CutResult {
  const CutResult(
      {required this.bars,
      required this.pieces,
      required this.usedMm,
      required this.leftoverMm,
      required this.oversize,
      required this.tooMany});
  final int bars, pieces;
  final double usedMm, leftoverMm;
  final List<double> oversize; // distinct lengths longer than the bar (skipped)
  final bool tooMany; // more than [maxPieces] pieces
}

// "2400", "2400x2", "2400 X 2", "2400×2", "2400*2", "2400,5x2". Separators: , ; newline.
// shortcut: a decimal has at most 2 digits after "," or "." so "2400,1800" splits in two;
// upgrade if users need 3-digit decimals.
final _item = RegExp(
    r'\s*(\d+(?:[.,]\d{1,2}(?!\d))?)\s*(?:[xX×*]\s*(\d+))?\s*(?:[,;\n\r]+|$)');
final _sep = RegExp(r'[,;\n\r]');

CutParse parseCutList(String s) {
  final pieces = <Piece>[], bad = <String>[];
  var pos = 0;
  while (pos < s.length) {
    final m = _item.matchAsPrefix(s, pos);
    if (m != null) {
      final len = double.parse(m.group(1)!.replaceAll(',', '.'));
      final qty = m.group(2) == null ? 1 : int.parse(m.group(2)!);
      if (len > 0 && qty >= 1 && qty <= maxPieces) {
        pieces.add(Piece(len, qty));
      } else {
        bad.add(m.group(0)!.replaceAll(RegExp(r'[,;\s]+$'), '').trim());
      }
      pos = m.end;
      continue;
    }
    final nx = s.indexOf(_sep, pos);
    final end = nx < 0 ? s.length : nx;
    final chunk = s.substring(pos, end).trim();
    if (chunk.isNotEmpty) bad.add(chunk);
    pos = end + 1;
  }
  return CutParse(pieces, bad);
}

/// First-fit decreasing; each extra cut in a bar costs [kerf] mm.
CutResult packCuts(List<Piece> input, double stock, double kerf) {
  final total = input.fold<int>(0, (a, p) => a + p.qty);
  final over = <double>{};
  if (total > maxPieces || stock <= 0) {
    return CutResult(
        bars: 0,
        pieces: 0,
        usedMm: 0,
        leftoverMm: 0,
        oversize: const [],
        tooMany: total > maxPieces);
  }
  final list = <double>[];
  for (final p in input) {
    if (p.len > stock) {
      over.add(p.len);
    } else {
      for (var i = 0; i < p.qty; i++) {
        list.add(p.len);
      }
    }
  }
  list.sort((a, b) => b.compareTo(a));
  final bins = <double>[];
  for (final x in list) {
    var done = false;
    for (var j = 0; j < bins.length; j++) {
      final need = x + kerf;
      if (stock - bins[j] >= need) {
        bins[j] += need;
        done = true;
        break;
      }
    }
    if (!done) bins.add(x);
  }
  final used = list.fold<double>(0, (a, b) => a + b);
  return CutResult(
      bars: bins.length,
      pieces: list.length,
      usedMm: used,
      leftoverMm: bins.length * stock - used,
      oversize: over.toList()..sort(),
      tooMany: false);
}
