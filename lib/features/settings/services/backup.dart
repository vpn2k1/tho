import 'dart:convert';
import '../../../shared/data/db.dart';

const backupVersion = 1;

Future<String> exportBackup(Map<String, RecordStore> stores) async {
  final tables = <String, dynamic>{};
  for (final e in stores.entries) {
    tables[e.key] = [
      for (final r in await e.value.all().then((l) => l.reversed)) r.data
    ];
  }
  return const JsonEncoder.withIndent('  ')
      .convert({'app': 'tho', 'version': backupVersion, 'tables': tables});
}

/// Validates and returns table -> rows. Throws FormatException on any problem.
Map<String, List<Map<String, dynamic>>> parseBackup(String text) {
  final Object? j;
  try {
    j = jsonDecode(text);
  } catch (_) {
    throw const FormatException('not JSON');
  }
  if (j is! Map || j['app'] != 'tho')
    throw const FormatException('not a Tho backup');
  if (j['version'] != backupVersion)
    throw const FormatException('unsupported version');
  final t = j['tables'];
  if (t is! Map) throw const FormatException('missing tables');
  final out = <String, List<Map<String, dynamic>>>{};
  for (final k in kTables) {
    final rows = t[k];
    if (rows is! List || rows.any((r) => r is! Map))
      throw FormatException('bad table $k');
    out[k] = [for (final r in rows) Map<String, dynamic>.from(r as Map)];
  }
  return out;
}

/// Overwrites all tables (all validated first). Returns number of records.
Future<int> importBackup(String text, Map<String, RecordStore> stores) async {
  final data = parseBackup(text);
  var n = 0;
  for (final k in kTables) {
    await stores[k]!.replaceAll(data[k]!);
    n += data[k]!.length;
  }
  return n;
}
