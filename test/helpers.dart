import 'package:tho/shared/data/db.dart';

class MemStore implements RecordStore {
  MemStore([List<Map<String, dynamic>> init = const []]) {
    for (final r in init) {
      _rows[++_next] = r;
    }
  }
  final _rows = <int, Map<String, dynamic>>{};
  int _next = 0;
  @override
  Future<List<Rec>> all() async =>
      [for (final k in _rows.keys.toList().reversed) Rec(k, _rows[k]!)];
  @override
  Future<void> save(Map<String, dynamic> data, {int? id}) async =>
      _rows[id ?? ++_next] = data;
  @override
  Future<void> remove(int id) async => _rows.remove(id);
  @override
  Future<void> replaceAll(List<Map<String, dynamic>> rows) async {
    _rows.clear();
    for (final r in rows) {
      _rows[++_next] = r;
    }
  }
}
