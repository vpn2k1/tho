import 'package:flutter/material.dart';
import '../../../shared/data/db.dart';
import '../../../shared/ui/widgets.dart';
import '../../../shared/util/lang.dart';
import '../../../shared/util/parse_number.dart';
import '../../../shared/util/validate.dart';
import '../services/cut_calc.dart';

class CutFormScreen extends StatefulWidget {
  const CutFormScreen({super.key, required this.store, this.rec});
  final RecordStore store;
  final Rec? rec;
  @override
  State<CutFormScreen> createState() => _State();
}

class _State extends State<CutFormScreen> {
  final key = GlobalKey<FormState>();
  String? _t(String k) =>
      widget.rec == null ? null : fmt(widget.rec!.num_(k)).replaceAll(' ', '');
  late final name = TextEditingController(text: widget.rec?.name);
  late final stock = TextEditingController(text: _t('stock') ?? '6000');
  late final kerf = TextEditingController(text: _t('kerf') ?? '3');
  late final list =
      TextEditingController(text: widget.rec?.data['list']?.toString());

  double? get _stock {
    final v = parseNumber(stock.text);
    return (v != null && v > 0) ? v : null;
  }

  double? get _kerf {
    final v = parseNumber(kerf.text);
    return (v != null && v >= 0) ? v : null;
  }

  bool get _stockOk => _stock != null && _kerf != null && _stock! > _kerf!;

  CutParse get _parse => parseCutList(list.text);
  CutResult? get _result {
    final p = _parse;
    return (_stockOk && p.pieces.isNotEmpty)
        ? packCuts(p.pieces, _stock!, _kerf!)
        : null;
  }

  Future<void> _save() async {
    if (!key.currentState!.validate()) return;
    final r = _result!;
    await widget.store.save({
      'name': name.text.trim(),
      'stock': _stock,
      'kerf': _kerf,
      'list': list.text.trim(),
      'bars': r.bars,
      'pieces': r.pieces,
      'ts': widget.rec?.ts ?? DateTime.now().millisecondsSinceEpoch,
    }, id: widget.rec?.id);
    if (mounted) Navigator.pop(context);
  }

  String? _listError(bool vi, String? t) {
    if (t == null || t.trim().isEmpty) return vi ? 'Bắt buộc nhập' : 'Required';
    final p = parseCutList(t);
    if (p.bad.isNotEmpty)
      return vi
          ? 'Có mục không đọc được (xem bên dưới)'
          : 'Some items cannot be read (see below)';
    if (p.pieces.isEmpty) return vi ? 'Không có đoạn cắt nào' : 'No cuts found';
    if (_result?.tooMany ?? false)
      return vi
          ? 'Quá nhiều đoạn (tối đa $maxPieces)'
          : 'Too many pieces (max $maxPieces)';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final vi = isVi(context);
    final p = _parse, r = _result;
    final warns = <String>[
      if (list.text.trim().isNotEmpty && p.bad.isNotEmpty)
        '${vi ? 'Không hiểu' : 'Cannot read'}: ${p.bad.map((b) => '"$b"').join(', ')}',
      if (r != null)
        for (final o in r.oversize)
          vi
              ? 'Đoạn ${fmt(o, o % 1 == 0 ? 0 : 2)} mm dài hơn thanh ${fmt(_stock!)} mm — đã bỏ qua.'
              : '${fmt(o, o % 1 == 0 ? 0 : 2)} mm piece is longer than the ${fmt(_stock!)} mm bar — skipped.',
    ];
    return Form(
      key: key,
      child: FormPage(
        title: vi
            ? (widget.rec == null ? 'Cắt vật liệu' : 'Sửa dự án cắt')
            : (widget.rec == null ? 'Cut list' : 'Edit cut project'),
        saveLabel: vi ? 'Lưu dự án' : 'Save project',
        onSave: _save,
        children: [
          ResultCard(
              label: vi ? 'Số thanh dự kiến' : 'Estimated bars',
              right: _stock == null
                  ? null
                  : '${vi ? 'thanh' : 'bar'} ${fmt(_stock!)} mm',
              value: r == null ? '0' : fmt(r.bars),
              unit: vi ? 'thanh' : 'bars',
              sub: r == null
                  ? null
                  : (vi
                      ? '${fmt(r.pieces)} đoạn · ${fmt(r.usedMm)} mm · dư ${fmt(r.leftoverMm)} mm'
                      : '${fmt(r.pieces)} cuts · ${fmt(r.usedMm)} mm · ${fmt(r.leftoverMm)} mm left')),
          for (final w in warns) WarnBox(w),
          gap(),
          Field(vi ? 'Tên dự án' : 'Project name', name,
              validator: (t) => requiredText(vi, t)),
          gap(),
          Pair(Field(vi ? 'Chiều dài thanh' : 'Bar length', stock,
                    number: true,
                    suffix: 'mm',
                    onChanged: (_) => setState(() {}),
                    validator: (t) {
                      final e = numberError(vi, t);
                      if (e != null) return e;
                      final k = parseNumber(kerf.text);
                      return (k != null && parseNumber(t)! <= k)
                          ? (vi
                              ? 'Phải lớn hơn hao lưỡi'
                              : 'Must exceed blade kerf')
                          : null;
                    }),
              Field(vi ? 'Hao lưỡi' : 'Blade kerf', kerf,
                  number: true,
                  suffix: 'mm',
                  onChanged: (_) => setState(() {}),
                  validator: (t) => numberError(vi, t, zeroOk: true))),
          gap(),
          Field(vi ? 'Danh sách cắt' : 'Cut list', list,
              lines: 3,
              hint: '2400x2, 1800x3, 6500x1',
              onChanged: (_) => setState(() {}),
              validator: (t) => _listError(vi, t)),
        ],
      ),
    );
  }
}
