import 'package:flutter/material.dart';
import '../../../shared/data/db.dart';
import '../../../shared/ui/theme.dart';
import '../../../shared/ui/widgets.dart';
import '../../../shared/util/lang.dart';
import '../../cut/data/cut_repo.dart';
import '../../measure/data/measure_repo.dart';
import '../../settings/screens/settings_screen.dart';
import '../../tiles/data/tiles_repo.dart';

class DashboardScreen extends StatefulWidget {
  DashboardScreen(
      {super.key,
      required this.onGoto,
      RecordStore? measure,
      RecordStore? tiles,
      RecordStore? cut})
      : measure = measure ?? measureRepo,
        tiles = tiles ?? tilesRepo,
        cut = cut ?? cutRepo;
  final void Function(int tab) onGoto;
  final RecordStore measure, tiles, cut;
  @override
  State<DashboardScreen> createState() => _State();
}

class _State extends State<DashboardScreen> {
  List<Rec> m = [], t = [], c = [];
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
    final r = await Future.wait(
        [widget.measure.all(), widget.tiles.all(), widget.cut.all()]);
    if (mounted)
      setState(() {
        m = r[0];
        t = r[1];
        c = r[2];
      });
  }

  @override
  Widget build(BuildContext context) {
    final vi = isVi(context);
    final d = DateTime.now();
    final date =
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    // Recent activity: newest records across the three modules (real data only).
    final recent = <(int, IconData, String, String)>[
      for (final r in m)
        (r.ts, Icons.straighten, r.name, '${fmt(r.num_('w'))} mm'),
      for (final r in t)
        (
          r.ts,
          Icons.grid_view,
          r.name,
          '${fmt(r.num_('count'))} ${vi ? 'viên' : 'tiles'}'
        ),
      for (final r in c)
        (
          r.ts,
          Icons.content_cut,
          r.name,
          '${fmt(r.num_('bars'))} ${vi ? 'thanh' : 'bars'}'
        ),
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Row(children: [
              Expanded(child: Cap('${vi ? 'Xưởng' : 'Workshop'} · $date')),
              _Lang(vi),
              IconButton(
                  tooltip: vi ? 'Cài đặt' : 'Settings',
                  icon: const Icon(Icons.settings, color: C.dim),
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => SettingsScreen(stores: {
                                'measure': widget.measure,
                                'tiles': widget.tiles,
                                'cut': widget.cut
                              }))))
            ]),
            const Text('THỢ',
                style: TextStyle(
                    color: C.yellow,
                    fontSize: 40,
                    fontWeight: FontWeight.w900)),
            gap(12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: C.panel,
                  border: Border.all(color: C.line),
                  borderRadius: BorderRadius.circular(4)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Cap(vi ? 'Số đo gần nhất' : 'Latest measurement'),
                    const SizedBox(height: 6),
                    if (m.isEmpty)
                      Text('— —', style: mono(36, color: C.line))
                    else ...[
                      FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text('${fmt(m.first.num_('w'))} mm',
                              style: mono(36))),
                      Text(m.first.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: mono(11, color: C.dim, w: FontWeight.w400)),
                    ],
                  ]),
            ),
            gap(10),
            _Tile(
                '01',
                Icons.straighten,
                vi ? 'Đo & Ghi' : 'Measure',
                vi
                    ? 'Ghi số đo theo phòng, khu vực'
                    : 'Log sizes by room and area',
                '${m.length}',
                vi ? 'bản ghi' : 'records',
                true,
                () => widget.onGoto(1)),
            gap(10),
            IntrinsicHeight(
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                  Expanded(
                      child: _Tile(
                          '02',
                          Icons.grid_view,
                          vi ? 'Tính gạch' : 'Tiles',
                          vi ? 'Số viên, hao hụt' : 'Tile count, waste',
                          t.isEmpty
                              ? '—'
                              : '${fmt(t.first.num_('count'))} ${vi ? 'viên' : 'tiles'}',
                          '',
                          false,
                          () => widget.onGoto(2))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _Tile(
                          '03',
                          Icons.content_cut,
                          vi ? 'Cắt vật liệu' : 'Cut list',
                          vi ? 'Số thanh, hao lưỡi' : 'Bars, blade kerf',
                          c.isEmpty
                              ? '—'
                              : '${fmt(c.first.num_('bars'))} ${vi ? 'thanh' : 'bars'}',
                          '',
                          false,
                          () => widget.onGoto(3))),
                ])),
            gap(20),
            Cap(vi ? 'Hoạt động gần đây' : 'Recent activity'),
            const SizedBox(height: 6),
            if (recent.isEmpty)
              Text(vi ? 'Chưa có hoạt động nào.' : 'No activity yet.',
                  style: const TextStyle(color: C.dim)),
            for (final e in recent.take(4))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(children: [
                  Icon(e.$2, size: 16, color: C.dim),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text(e.$3,
                          maxLines: 2, overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 8),
                  Flexible(
                      child: Text(e.$4,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: mono(12, color: C.yellow))),
                ]),
              ),
          ]),
        ),
      ),
    );
  }
}

class _Lang extends StatelessWidget {
  const _Lang(this.vi);
  final bool vi;
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        for (final e in const [('vi', 'VI'), ('en', 'EN')])
          InkWell(
            onTap: () => setLang(e.$1),
            child: Container(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              alignment: Alignment.center,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                color: (e.$1 == 'vi') == vi ? C.yellow : Colors.transparent,
                child: Text(e.$2,
                    style: mono(12,
                        color: (e.$1 == 'vi') == vi ? Colors.black : C.dim)),
              ),
            ),
          )
      ]);
}

class _Tile extends StatelessWidget {
  const _Tile(this.no, this.icon, this.title, this.sub, this.value, this.unit,
      this.big, this.onTap);
  final String no, title, sub, value, unit;
  final IconData icon;
  final bool big;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final fg = big ? Colors.black : Colors.white;
    return Material(
      color: big ? C.yellow : C.panel,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: BorderSide(color: big ? C.yellow : C.line)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(no,
                  style: mono(10,
                      color: big ? Colors.black : C.yellow,
                      w: FontWeight.w400)),
              const Spacer(),
              Icon(Icons.north_east, size: 16, color: fg),
            ]),
            const SizedBox(height: 8),
            Icon(icon, color: fg, size: 22),
            const SizedBox(height: 6),
            Text(title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: fg, fontSize: 20, fontWeight: FontWeight.w800)),
            Text(sub,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: big ? Colors.black87 : C.dim, fontSize: 11)),
            const SizedBox(height: 6),
            FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(unit.isEmpty ? value : '$value $unit',
                    style: mono(big ? 28 : 16, color: fg))),
          ]),
        ),
      ),
    );
  }
}
