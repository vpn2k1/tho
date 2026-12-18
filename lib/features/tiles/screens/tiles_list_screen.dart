import 'package:flutter/material.dart';
import '../../../shared/data/db.dart';
import '../../../shared/ui/widgets.dart';
import '../../../shared/util/lang.dart';
import '../../measure/data/measure_repo.dart';
import '../data/tiles_repo.dart';
import 'tiles_form_screen.dart';

class TilesListScreen extends StatefulWidget {
  TilesListScreen({super.key, RecordStore? store, RecordStore? measures})
      : store = store ?? tilesRepo,
        measures = measures ?? measureRepo;
  final RecordStore store, measures;
  @override
  State<TilesListScreen> createState() => _State();
}

class _State extends State<TilesListScreen> {
  List<Rec> recs = [];
  @override
  void initState() {
    super.initState();
    dataRevision.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    dataRevision.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final r = await widget.store.all();
    if (mounted) setState(() => recs = r);
  }

  void _open([Rec? r]) => Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => TilesFormScreen(
              store: widget.store, measures: widget.measures, rec: r)));

  @override
  Widget build(BuildContext context) {
    final vi = isVi(context);
    return RecordListPage(
      title: vi ? 'Tính gạch' : 'Tiles',
      searchHint: vi ? 'Tìm theo khu vực...' : 'Search by area...',
      rows: [
        for (final r in recs)
          RowData(
              r.name,
              '${fmt(r.num_('area'), 2)} m² · ${fmt(r.num_('tl'))}×${fmt(r.num_('tw'))} cm · ${fmt(r.num_('waste'))}%',
              fmt(r.num_('count')),
              vi ? 'viên' : 'tiles')
      ],
      emptyIcon: Icons.grid_view,
      emptyTitle: vi ? 'Chưa có phép tính nào' : 'No calculations yet',
      emptyDesc: vi
          ? 'Nhập kích thước khu vực và gạch để biết cần mua bao nhiêu viên.'
          : 'Enter area and tile size to know how many tiles to buy.',
      addLabel: vi ? 'Thêm phép tính' : 'New calculation',
      deleteTitle: vi ? 'Xoá phép tính?' : 'Delete calculation?',
      cancelLabel: vi ? 'Huỷ' : 'Cancel',
      deleteLabel: vi ? 'Xoá' : 'Delete',
      onAdd: _open,
      onOpen: (i) => _open(recs[i]),
      onDelete: (i) async {
        final id = recs[i].id;
        setState(() => recs = [...recs]..removeAt(i));
        await widget.store.remove(id);
      },
    );
  }
}
