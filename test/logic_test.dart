import 'package:flutter_test/flutter_test.dart';
import 'package:tho/features/cut/services/cut_calc.dart';
import 'package:tho/features/measure/services/measure_calc.dart';
import 'package:tho/features/settings/services/backup.dart';
import 'package:tho/features/tiles/services/tile_calc.dart';
import 'package:tho/shared/util/parse_number.dart';
import 'package:tho/shared/util/validate.dart';
import 'helpers.dart';

void main() {
  group('parseNumber', () {
    final cases = <String?, double?>{
      '4,5': 4.5,
      '3.5': 3.5,
      '2.400': 2400,
      '1.234,56': 1234.56,
      '1,234.56': 1234.56,
      ' 2 400 ': 2400,
      '1.234.567': 1234567,
      '1,234,567': 1234567,
      '0.500': 0.5,
      '0,5': 0.5,
      ',5': 0.5,
      '.5': 0.5,
      '2400': 2400,
      '12.34': 12.34,
      '2,400': 2.4,
      '-3': -3,
      '': null,
      'abc': null,
      '1.2.3': null,
      '5.': null,
      '1,2.3,4': null,
      '3,5m': null,
      null: null,
    };
    cases.forEach((k, v) => test('"$k"', () => expect(parseNumber(k), v)));
    test('small metric: 2.400 is 2.4',
        () => expect(parseNumber('2.400', small: true), 2.4));
    test('small metric: 1.234,56 still works',
        () => expect(parseNumber('1.234,56', small: true), 1234.56));
  });

  group('numberError', () {
    test('required / invalid / zero / negative', () {
      expect(numberError(true, ''), isNotNull);
      expect(numberError(true, 'x'), isNotNull);
      expect(numberError(true, '0'), isNotNull);
      expect(numberError(true, '-5'), isNotNull);
      expect(numberError(true, '0', zeroOk: true), isNull);
      expect(numberError(true, '101', zeroOk: true, max: 100), isNotNull);
      expect(numberError(true, '4,5'), isNull);
    });
  });

  group('parseCutList', () {
    List<String> fmtP(CutParse p) =>
        [for (final e in p.pieces) '${e.len}x${e.qty}'];
    final ok = {
      '2400x2': ['2400.0x2'],
      '2400X2': ['2400.0x2'],
      '2400×2': ['2400.0x2'],
      '2400*2': ['2400.0x2'],
      '2400 x 2': ['2400.0x2'],
      '2400': ['2400.0x1'],
      '2400,5x2': ['2400.5x2'],
      '2400.5x2': ['2400.5x2'],
      '2400x2,1800x3': ['2400.0x2', '1800.0x3'],
      '2400x2;1800x3': ['2400.0x2', '1800.0x3'],
      '2400x2\n1800x3\n': ['2400.0x2', '1800.0x3'],
      '2400, 1800': ['2400.0x1', '1800.0x1'],
      '  2400x2 ,\n 1800 X 3 ; 600': ['2400.0x2', '1800.0x3', '600.0x1'],
    };
    ok.forEach((k, v) => test('ok ${k.replaceAll('\n', '\\n')}', () {
          final p = parseCutList(k);
          expect(fmtP(p), v);
          expect(p.bad, isEmpty);
        }));
    test('bad items are listed, good ones kept', () {
      final p = parseCutList('2400x2, abc, 1800x, 0x3, 100x0, 600x1');
      expect(fmtP(p), ['2400.0x2', '600.0x1']);
      expect(p.bad, ['abc', '1800x', '0x3', '100x0']);
    });
    test('empty', () {
      final p = parseCutList('  ');
      expect(p.pieces, isEmpty);
      expect(p.bad, isEmpty);
    });
  });

  group('packCuts', () {
    test('first-fit with kerf', () {
      // 3 x 2000 in 6000 bar, kerf 3: 2000+3+2000+3+2000 = 6006 > 6000 -> 2 bars
      expect(packCuts([const Piece(2000, 3)], 6000, 3).bars, 2);
      expect(packCuts([const Piece(2000, 3)], 6000, 0).bars, 1);
    });
    test('oversize is flagged and skipped', () {
      final r = packCuts([const Piece(6500, 1), const Piece(1000, 2)], 6000, 3);
      expect(r.oversize, [6500]);
      expect(r.bars, 1);
      expect(r.pieces, 2);
      expect(r.leftoverMm, 4000);
    });
    test('piece cap', () {
      expect(
          packCuts([const Piece(1, 10000), const Piece(1, 1)], 6000, 0).tooMany,
          isTrue);
    });
  });

  group('tiles', () {
    test('count rounds up with waste', () {
      expect(tileCount(areaM2: 20, tileLcm: 60, tileWcm: 60, wastePct: 10), 62);
    });
    test('exact fit does not round up by float noise', () {
      expect(tileCount(areaM2: 3.6, tileLcm: 60, tileWcm: 60, wastePct: 0), 10);
    });
    test('sanity of tile side', () {
      expect(tileSideSuspicious(0.6), isTrue);
      expect(tileSideSuspicious(4.9), isTrue);
      expect(tileSideSuspicious(200.1), isTrue);
      expect(tileSideSuspicious(60), isFalse);
    });
  });

  test('measure area', () => expect(areaM2(2840, 2800), closeTo(7.952, 1e-9)));

  group('backup', () {
    test('round trip', () async {
      final a = {
        'measure': MemStore([
          {'name': 'A', 'w': 1000, 'area': 1.0}
        ]),
        'tiles': MemStore([
          {'name': 'T', 'count': 5},
          {'name': 'T2', 'count': 6}
        ]),
        'cut': MemStore(),
      };
      final json = await exportBackup(a);
      final b = {
        for (final k in a.keys)
          k: MemStore([
            {'name': 'old'}
          ])
      };
      expect(await importBackup(json, b), 3);
      expect(
          (await b['tiles']!.all()).map((r) => r.name).toList(), ['T2', 'T']);
      expect(await b['cut']!.all(), isEmpty);
      expect(await exportBackup(b), json);
    });
    test('rejects bad input', () {
      expect(() => parseBackup('nope'), throwsFormatException);
      expect(() => parseBackup('{"app":"x"}'), throwsFormatException);
      expect(
          () =>
              parseBackup('{"app":"tho","version":1,"tables":{"measure":[]}}'),
          throwsFormatException);
      expect(
          () => parseBackup(
              '{"app":"tho","version":1,"tables":{"measure":[1],"tiles":[],"cut":[]}}'),
          throwsFormatException);
    });
  });
}
