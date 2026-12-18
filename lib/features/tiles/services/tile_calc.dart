const maxTiles = 1000000;

/// tiles = area / tile area * (1 + waste), rounded up.
int tileCount(
    {required double areaM2,
    required double tileLcm,
    required double tileWcm,
    required double wastePct}) {
  final x = areaM2 / (tileLcm * tileWcm / 10000) * (1 + wastePct / 100);
  return (x - 1e-9).ceil(); // epsilon: 10.000000000000002 must not become 11
}

/// A tile side outside 5..200 cm is probably a wrong unit (0,6 typed instead of 60).
bool tileSideSuspicious(double cm) => cm < 5 || cm > 200;
