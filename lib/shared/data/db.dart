import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

const kTables = ['measure', 'tiles', 'cut'];

/// Bumped after any write so list screens reload.
final dataRevision = ValueNotifier<int>(0);

class Rec {
  final int id;
  final Map<String, dynamic> data;
  const Rec(this.id, this.data);
  String get name => (data['name'] ?? '').toString();
  num num_(String k) => data[k] is num ? data[k] as num : 0;
  int get ts => num_('ts').toInt();
}

abstract class RecordStore {
  Future<List<Rec>> all();

  /// Inserts, or updates when [id] is given.
  Future<void> save(Map<String, dynamic> data, {int? id});
  Future<void> remove(int id);
  Future<void> replaceAll(List<Map<String, dynamic>> rows);
}

/// One SQLite file (tho.db), one table per module, payload stored as JSON.
class PayloadRepo implements RecordStore {
  PayloadRepo(this.table);
  final String table;
  static Database? _db;

  static Future<Database> _open() async =>
      _db ??= await openDatabase(join(await getDatabasesPath(), 'tho.db'),
          version: 1, onCreate: (d, v) async {
        for (final t in kTables) {
          await d.execute(
              'CREATE TABLE $t(id INTEGER PRIMARY KEY AUTOINCREMENT, payload TEXT NOT NULL)');
        }
      });

  @override
  Future<List<Rec>> all() async {
    final rows = await (await _open()).query(table, orderBy: 'id DESC');
    return rows
        .map((r) => Rec(
            r['id'] as int,
            Map<String, dynamic>.from(
                jsonDecode(r['payload'] as String) as Map)))
        .toList();
  }

  @override
  Future<void> save(Map<String, dynamic> data, {int? id}) async {
    final db = await _open();
    final p = jsonEncode(data);
    if (id == null) {
      await db.insert(table, {'payload': p});
    } else {
      await db.update(table, {'payload': p}, where: 'id=?', whereArgs: [id]);
    }
    dataRevision.value++;
  }

  @override
  Future<void> remove(int id) async {
    await (await _open()).delete(table, where: 'id=?', whereArgs: [id]);
    dataRevision.value++;
  }

  @override
  Future<void> replaceAll(List<Map<String, dynamic>> rows) async {
    await (await _open()).transaction((t) async {
      await t.delete(table);
      for (final r in rows) {
        await t.insert(table, {'payload': jsonEncode(r)});
      }
    });
    dataRevision.value++;
  }
}
