import 'package:flutter/material.dart';
import '../../../shared/data/db.dart';
import '../../../shared/ui/widgets.dart';
import '../../../shared/util/lang.dart';
import '../data/measure_repo.dart';
import 'measure_form_screen.dart';

class MeasureListScreen extends StatefulWidget {
  MeasureListScreen({super.key, RecordStore? store})
      : store = store ?? measureRepo;
  final RecordStore store;
  @override
  State<MeasureListScreen> createState() => _State();
}

class _State extends State<MeasureListScreen> {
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
          builder: (_) => MeasureFormScreen(store: widget.store, rec: r)));

  @override
  Widget build(BuildContext context) {
    final vi = isVi(context);
    return RecordListPage(
      title: vi ? 'Đo & Ghi' : 'Measure',
      searchHint: vi ? 'Tìm theo tên, khu vực...' : 'Search by location...',
      rows: [
        for (final r in recs)
          RowData(
              r.name,
              '${fmt(r.num_('w'))} × ${fmt(r.num_('h'))} mm'
                  '${(r.data['note'] ?? '').toString().trim().isEmpty ? '' : '\n${r.data['note']}'}',
              fmt(r.num_('area'), 2),
              'm²')
      ],
      emptyIcon: Icons.straighten,
      emptyTitle: vi ? 'Chưa có số đo nào' : 'No measurements yet',
      emptyDesc: vi
          ? 'Ghi vị trí, chiều rộng, chiều cao để tính diện tích và dùng cho Tính gạch.'
          : 'Log location, width and height to get the area and reuse it in Tiles.',
      addLabel: vi ? 'Thêm số đo' : 'Add measurement',
      deleteTitle: vi ? 'Xoá số đo?' : 'Delete measurement?',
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
