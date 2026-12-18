import 'package:flutter/material.dart';
import '../../../shared/data/db.dart';
import '../../../shared/ui/theme.dart';
import '../../../shared/ui/widgets.dart';
import '../../../shared/util/lang.dart';
import '../../../shared/util/parse_number.dart';
import '../../../shared/util/validate.dart';
import '../services/tile_calc.dart';

class TilesFormScreen extends StatefulWidget {
  const TilesFormScreen(
      {super.key, required this.store, required this.measures, this.rec});
  final RecordStore store, measures;
  final Rec? rec;
  @override
  State<TilesFormScreen> createState() => _State();
}

class _State extends State<TilesFormScreen> {
  final key = GlobalKey<FormState>();
  late bool byArea = widget.rec?.data['mode'] == 'area';
  String? _t(String k, [int d = 0]) => widget.rec == null
      ? null
      : fmt(widget.rec!.num_(k), d).replaceAll(' ', '');
  late final name = TextEditingController(text: widget.rec?.name);
  late final len = TextEditingController(text: _t('len', 2));
  late final wid = TextEditingController(text: _t('wid', 2));
  late final area = TextEditingController(text: byArea ? _t('area', 3) : null);
  late final tl = TextEditingController(text: _t('tl') ?? '60');
  late final tw = TextEditingController(text: _t('tw') ?? '60');
  late final waste = TextEditingController(text: _t('waste') ?? '10');

  double? _p(TextEditingController c) {
    final v = parseNumber(c.text, small: true);
    return (v != null && v > 0) ? v : null;
  }

  double? get _area => byArea
      ? _p(area)
      : (_p(len) != null && _p(wid) != null ? _p(len)! * _p(wid)! : null);

  int? get _count {
    final a = _area,
        l = _p(tl),
        w = _p(tw),
        ws = parseNumber(waste.text, small: true);
    if (a == null || l == null || w == null || ws == null || ws < 0 || ws > 100)
      return null;
    return tileCount(areaM2: a, tileLcm: l, tileWcm: w, wastePct: ws);
  }

  Future<void> _pick() async {
    final vi = isVi(context);
    final recs = await widget.measures.all();
    if (!mounted) return;
    if (recs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(vi
              ? 'Chưa có số đo nào trong Đo & Ghi'
              : 'No measurements in Measure yet')));
      return;
    }
    final r = await showModalBottomSheet<Rec>(
        context: context,
        builder: (c) => SafeArea(
                child: ListView(shrinkWrap: true, children: [
              for (final r in recs)
                ListTile(
                  title: Text(r.name,
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  subtitle:
                      Text('${fmt(r.num_('w'))} × ${fmt(r.num_('h'))} mm'),
                  trailing:
                      Text('${fmt(r.num_('area'), 2)} m²', style: mono(14)),
                  onTap: () => Navigator.pop(c, r),
                )
            ])));
    if (r == null) return;
    setState(() {
      byArea = true;
      area.text = r.num_('area').toStringAsFixed(3);
      if (name.text.trim().isEmpty) name.text = r.name;
    });
  }

  Future<void> _save() async {
    if (!key.currentState!.validate()) return;
    final a = _area!, c = _count!;
    await widget.store.save({
      'name': name.text.trim(),
      'mode': byArea ? 'area' : 'dim',
      if (!byArea) 'len': _p(len),
      if (!byArea) 'wid': _p(wid),
      'area': a,
      'tl': _p(tl),
      'tw': _p(tw),
      'waste': parseNumber(waste.text, small: true),
      'count': c,
      'ts': widget.rec?.ts ?? DateTime.now().millisecondsSinceEpoch,
    }, id: widget.rec?.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final vi = isVi(context);
    final count = _count;
    final warns = <String>[];
    for (final e in [
      (tl, vi ? 'Gạch dài' : 'Tile L'),
      (tw, vi ? 'Gạch rộng' : 'Tile W')
    ]) {
      final v = _p(e.$1);
      if (v != null && tileSideSuspicious(v)) {
        warns.add(vi
            ? '${e.$2} ${fmt(v, v % 1 == 0 ? 0 : 2)} cm có vẻ sai (ngoài 5–200 cm). Bạn nhập nhầm đơn vị? Ví dụ 0,6 thay vì 60.'
            : '${e.$2} ${fmt(v, v % 1 == 0 ? 0 : 2)} cm looks wrong (outside 5–200 cm). Wrong unit? e.g. 0.6 instead of 60.');
      }
    }
    if (count != null && count > maxTiles) {
      warns.add(vi
          ? 'Số viên rất lớn (> 1.000.000). Kiểm tra lại kích thước.'
          : 'Very large tile count (> 1,000,000). Check the sizes.');
    }
    final dimV = (String? t) => numberError(vi, t, small: true);
    return Form(
      key: key,
      child: FormPage(
        title: vi
            ? (widget.rec == null ? 'Tính gạch' : 'Sửa phép tính')
            : (widget.rec == null ? 'Tiles' : 'Edit calculation'),
        saveLabel: vi ? 'Lưu phép tính' : 'Save calculation',
        onSave: _save,
        children: [
          ResultCard(
              label: vi ? 'Số viên gạch' : 'Tiles needed',
              right:
                  '+${waste.text.trim().isEmpty ? '0' : waste.text.trim()}% ${vi ? 'hao hụt' : 'waste'}',
              value: count == null ? '0' : fmt(count),
              unit: vi ? 'viên' : 'tiles',
              sub: _area == null || _p(tl) == null || _p(tw) == null
                  ? null
                  : '${fmt(_area!, 2)} m² ÷ ${fmt(_p(tl)! * _p(tw)! / 10000, 2)} m²/${vi ? 'viên' : 'tile'}'),
          for (final w in warns) WarnBox(w),
          gap(),
          Field(vi ? 'Khu vực' : 'Area name', name,
              validator: (t) => requiredText(vi, t)),
          gap(),
          Wrap(spacing: 8, children: [
            ChoiceChip(
                label: Text(vi ? 'Dài × rộng' : 'Length × width'),
                selected: !byArea,
                onSelected: (_) => setState(() => byArea = false)),
            ChoiceChip(
                label: Text(vi ? 'Diện tích' : 'Area'),
                selected: byArea,
                onSelected: (_) => setState(() => byArea = true)),
          ]),
          gap(),
          if (byArea)
            Field(vi ? 'Diện tích' : 'Area', area,
                number: true,
                suffix: 'm²',
                onChanged: (_) => setState(() {}),
                validator: dimV)
          else
            Pair(Field(vi ? 'Dài' : 'Length', len,
                      number: true,
                      suffix: 'm',
                      onChanged: (_) => setState(() {}),
                      validator: dimV),
              Field(vi ? 'Rộng' : 'Width', wid,
                      number: true,
                      suffix: 'm',
                      onChanged: (_) => setState(() {}),
                      validator: dimV)),
          gap(),
          OutlinedButton(
              onPressed: _pick,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.straighten, size: 18),
                const SizedBox(width: 8),
                Flexible(
                    child: Text(
                        vi
                            ? 'Dùng diện tích từ Đo & Ghi'
                            : 'Use area from Measure',
                        textAlign: TextAlign.center)),
              ])),
          gap(),
          Pair(Field(vi ? 'Gạch dài' : 'Tile L', tl,
                    number: true,
                    suffix: 'cm',
                    onChanged: (_) => setState(() {}),
                    validator: dimV),
              Field(vi ? 'Gạch rộng' : 'Tile W', tw,
                    number: true,
                    suffix: 'cm',
                    onChanged: (_) => setState(() {}),
                    validator: dimV)),
          gap(),
          Field(vi ? 'Hao hụt' : 'Waste', waste,
              number: true,
              suffix: '%',
              onChanged: (_) => setState(() {}),
              validator: (t) =>
                  numberError(vi, t, small: true, zeroOk: true, max: 100)),
        ],
      ),
    );
  }
}
