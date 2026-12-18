import 'package:flutter/material.dart';
import '../../../shared/data/db.dart';
import '../../../shared/ui/widgets.dart';
import '../../../shared/util/lang.dart';
import '../../../shared/util/parse_number.dart';
import '../../../shared/util/validate.dart';
import '../services/measure_calc.dart';

class MeasureFormScreen extends StatefulWidget {
  const MeasureFormScreen({super.key, required this.store, this.rec});
  final RecordStore store;
  final Rec? rec;
  @override
  State<MeasureFormScreen> createState() => _State();
}

class _State extends State<MeasureFormScreen> {
  final key = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.rec?.name);
  late final w = TextEditingController(text: _n('w'));
  late final h = TextEditingController(text: _n('h'));
  late final note =
      TextEditingController(text: widget.rec?.data['note']?.toString());

  String? _n(String k) =>
      widget.rec == null ? null : fmt(widget.rec!.num_(k)).replaceAll(' ', '');

  double? get _area {
    final a = parseNumber(w.text), b = parseNumber(h.text);
    return (a != null && b != null && a > 0 && b > 0) ? areaM2(a, b) : null;
  }

  Future<void> _save() async {
    if (!key.currentState!.validate()) return;
    final a = parseNumber(w.text)!, b = parseNumber(h.text)!;
    await widget.store.save({
      'name': name.text.trim(),
      'w': a,
      'h': b,
      'area': areaM2(a, b),
      'note': note.text.trim(),
      'ts': widget.rec?.ts ?? DateTime.now().millisecondsSinceEpoch,
    }, id: widget.rec?.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final vi = isVi(context);
    return Form(
      key: key,
      child: FormPage(
        title: vi
            ? (widget.rec == null ? 'Thêm số đo' : 'Sửa số đo')
            : (widget.rec == null ? 'Add measurement' : 'Edit measurement'),
        saveLabel: vi ? 'Lưu số đo' : 'Save measurement',
        onSave: _save,
        children: [
          ResultCard(
              label: vi ? 'Diện tích' : 'Area',
              right: vi ? 'rộng × cao' : 'width × height',
              value: _area == null ? '0' : fmt(_area!, 2),
              unit: 'm²'),
          gap(),
          Field(vi ? 'Vị trí' : 'Location', name,
              validator: (t) => requiredText(vi, t)),
          gap(),
          Pair(Field(vi ? 'Rộng' : 'Width', w,
                    number: true,
                    suffix: 'mm',
                    onChanged: (_) => setState(() {}),
                    validator: (t) => numberError(vi, t)),
          Field(vi ? 'Cao' : 'Height', h,
                    number: true,
                    suffix: 'mm',
                    onChanged: (_) => setState(() {}),
                    validator: (t) => numberError(vi, t))),
          gap(),
          Field(vi ? 'Ghi chú' : 'Note', note, lines: 2),
        ],
      ),
    );
  }
}
