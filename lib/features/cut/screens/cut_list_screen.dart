import 'package:flutter/material.dart';
import '../../../shared/data/db.dart';
import '../../../shared/ui/widgets.dart';
import '../../../shared/util/lang.dart';
import '../data/cut_repo.dart';
import 'cut_form_screen.dart';

class CutListScreen extends StatefulWidget {
  CutListScreen({super.key, RecordStore? store}) : store = store ?? cutRepo;
  final RecordStore store;
  @override
  State<CutListScreen> createState() => _State();
}

class _State extends State<CutListScreen> {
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
          builder: (_) => CutFormScreen(store: widget.store, rec: r)));

  @override
  Widget build(BuildContext context) {
    final vi = isVi(context);
    return RecordListPage(
      title: vi ? 'Cắt' : 'Cut',
      searchHint: vi ? 'Tìm theo dự án...' : 'Search by project...',
      rows: [
        for (final r in recs)
          RowData(
              r.name,
              vi
                  ? 'Thanh ${fmt(r.num_('stock'))} · lưỡi ${fmt(r.num_('kerf'))} mm · ${fmt(r.num_('pieces'))} đoạn'
                  : 'Bar ${fmt(r.num_('stock'))} · kerf ${fmt(r.num_('kerf'))} mm · ${fmt(r.num_('pieces'))} cuts',
              fmt(r.num_('bars')),
              vi ? 'thanh' : 'bars')
      ],
      emptyIcon: Icons.content_cut,
      emptyTitle: vi ? 'Chưa có dự án cắt' : 'No cut projects yet',
      emptyDesc: vi
          ? 'Nhập chiều dài thanh và danh sách cắt dạng 2400×2,1800×3 để biết cần bao nhiêu thanh.'
          : 'Enter bar length and a cut list like 2400×2,1800×3 to see how many bars you need.',
      addLabel: vi ? 'Thêm dự án cắt' : 'New cut project',
      deleteTitle: vi ? 'Xoá dự án?' : 'Delete project?',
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
