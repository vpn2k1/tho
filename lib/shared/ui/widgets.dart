import 'package:flutter/material.dart';
import 'theme.dart';

/// Blueprint grid behind a screen.
class GridBg extends StatelessWidget {
  const GridBg({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _Grid(), child: child);
}

class _Grid extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = const Color(0x14FFFFFF)
      ..strokeWidth = 1;
    for (double x = 0; x < s.width; x += 24) {
      c.drawLine(Offset(x, 0), Offset(x, s.height), p);
    }
    for (double y = 0; y < s.height; y += 24) {
      c.drawLine(Offset(0, y), Offset(s.width, y), p);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

class Cap extends StatelessWidget {
  const Cap(this.text, {super.key, this.color = C.dim});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: mono(10, color: color, w: FontWeight.w400));
}

/// Large live-result box at the top of a form.
class ResultCard extends StatelessWidget {
  const ResultCard(
      {super.key,
      required this.label,
      required this.value,
      required this.unit,
      this.right,
      this.sub});
  final String label, value, unit;
  final String? right, sub;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: C.panel,
            border: Border.all(color: C.line),
            borderRadius: BorderRadius.circular(4)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: 12, runSpacing: 2, children: [
            Cap(label),
            if (right != null) Cap(right!),
          ]),
          const SizedBox(height: 8),
          FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(value, style: mono(44, color: C.yellow)),
                    const SizedBox(width: 8),
                    Text(unit,
                        style: mono(16, color: C.dim, w: FontWeight.w400)),
                  ])),
          if (sub != null) ...[
            const SizedBox(height: 6),
            Text(sub!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: mono(11, color: C.dim, w: FontWeight.w400)),
          ],
        ]),
      );
}

class WarnBox extends StatelessWidget {
  const WarnBox(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: const Color(0x22FF6B6B),
            border: Border.all(color: C.red),
            borderRadius: BorderRadius.circular(4)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.warning_amber_rounded, color: C.red, size: 18),
          const SizedBox(width: 8),
          Expanded(
              child: Text(text,
                  style: const TextStyle(color: C.red, fontSize: 13))),
        ]),
      );
}

class Field extends StatelessWidget {
  const Field(this.label, this.controller,
      {super.key,
      this.validator,
      this.suffix,
      this.number = false,
      this.lines = 1,
      this.onChanged,
      this.hint});
  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final String? suffix, hint;
  final bool number;
  final int lines;
  final ValueChanged<String>? onChanged;
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Cap(label),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          validator: validator,
          onChanged: onChanged,
          minLines: lines,
          maxLines: lines == 1 ? 1 : lines + 3,
          keyboardType: number
              ? const TextInputType.numberWithOptions(decimal: true)
              : (lines > 1 ? TextInputType.multiline : TextInputType.text),
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(suffixText: suffix, hintText: hint),
        ),
      ]);
}

class EmptyState extends StatelessWidget {
  const EmptyState(
      {super.key, required this.icon, required this.title, required this.desc});
  final IconData icon;
  final String title, desc;
  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                    border: Border.all(color: C.line),
                    borderRadius: BorderRadius.circular(4)),
                child: Icon(icon, color: C.yellow, size: 40)),
            const SizedBox(height: 16),
            Text(title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(desc,
                textAlign: TextAlign.center,
                style: const TextStyle(color: C.dim)),
          ]),
        ),
      );
}

class RowData {
  const RowData(this.title, this.subtitle, this.value, this.unit);
  final String title, subtitle, value, unit;
}

/// Shared list screen: header, search by name, rows, add button.
class RecordListPage extends StatefulWidget {
  const RecordListPage(
      {super.key,
      required this.title,
      required this.rows,
      required this.searchHint,
      required this.emptyIcon,
      required this.emptyTitle,
      required this.emptyDesc,
      required this.addLabel,
      required this.deleteTitle,
      required this.cancelLabel,
      required this.deleteLabel,
      required this.onAdd,
      required this.onOpen,
      required this.onDelete});
  final String title,
      searchHint,
      emptyTitle,
      emptyDesc,
      addLabel,
      deleteTitle,
      cancelLabel,
      deleteLabel;
  final IconData emptyIcon;
  final List<RowData> rows;
  final VoidCallback onAdd;
  final void Function(int index) onOpen, onDelete;
  @override
  State<RecordListPage> createState() => _RecordListPageState();
}

class _RecordListPageState extends State<RecordListPage> {
  String q = '';
  @override
  Widget build(BuildContext context) {
    final r = widget.rows;
    final shown = [
      for (var i = 0; i < r.length; i++)
        if (r[i].title.toLowerCase().contains(q.trim().toLowerCase())) i
    ];
    return SafeArea(
      bottom: false,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Expanded(
                child: Text(widget.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.w800))),
            const SizedBox(width: 8),
            Text(r.isEmpty ? '000' : '${r.length}',
                style: mono(20, color: r.isEmpty ? C.line : C.yellow)),
          ]),
        ),
        if (r.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
                onChanged: (v) => setState(() => q = v),
                decoration: InputDecoration(
                    hintText: widget.searchHint,
                    prefixIcon: const Icon(Icons.search, size: 20),
                    isDense: true)),
          ),
        Expanded(
          child: r.isEmpty
              ? EmptyState(
                  icon: widget.emptyIcon,
                  title: widget.emptyTitle,
                  desc: widget.emptyDesc)
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: shown.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: C.line),
                  itemBuilder: (c, k) {
                    final i = shown[k];
                    return Dismissible(
                      key: ObjectKey(r[i]),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (_) async =>
                          await showDialog<bool>(
                              context: c,
                              builder: (d) => AlertDialog(
                                    title: Text(widget.deleteTitle),
                                    content: Text(r[i].title),
                                    actions: [
                                      TextButton(
                                          onPressed: () =>
                                              Navigator.pop(d, false),
                                          child: Text(widget.cancelLabel)),
                                      TextButton(
                                          onPressed: () =>
                                              Navigator.pop(d, true),
                                          child: Text(widget.deleteLabel)),
                                    ],
                                  )) ??
                          false,
                      onDismissed: (_) => widget.onDelete(i),
                      background: Container(
                          color: C.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 16),
                          child: const Icon(Icons.delete, color: Colors.black)),
                      child: _Row(i + 1, r[i], () => widget.onOpen(i)),
                    );
                  }),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
              onPressed: widget.onAdd,
              icon: const Icon(Icons.add),
              label: Text(widget.addLabel, textAlign: TextAlign.center)),
        ),
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.n, this.d, this.onTap);
  final int n;
  final RowData d;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
                width: 26,
                child: Text(n.toString().padLeft(2, '0'),
                    style: mono(10, color: C.yellow, w: FontWeight.w400))),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(d.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    if (d.subtitle.isNotEmpty)
                      Text(d.subtitle,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: mono(11, color: C.dim, w: FontWeight.w400)),
                  ]),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 110),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(d.value, style: mono(20)),
                      Text(d.unit,
                          style: mono(10, color: C.dim, w: FontWeight.w400)),
                    ]),
              ),
            ),
          ]),
        ),
      );
}

/// Form page chrome: close button, title, save in header and at the bottom.
class FormPage extends StatelessWidget {
  const FormPage(
      {super.key,
      required this.title,
      required this.saveLabel,
      required this.onSave,
      required this.children});
  final String title, saveLabel;
  final VoidCallback onSave;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context)),
          title: Text(title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16)),
          actions: [
            IconButton(
                tooltip: saveLabel,
                onPressed: onSave,
                icon: const Icon(Icons.check, color: C.yellow))
          ],
        ),
        body: GridBg(
          child: SafeArea(
            child: Column(children: [
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: ListView(
                        cacheExtent: 3000,
                        padding: const EdgeInsets.all(16),
                        children: children),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                    onPressed: onSave,
                    icon: const Icon(Icons.check),
                    label: Text(saveLabel, textAlign: TextAlign.center)),
              ),
            ]),
          ),
        ),
      );
}

Widget gap([double h = 14]) => SizedBox(height: h);

/// Two fields side by side; stacked when the screen is narrow and text is large.
class Pair extends StatelessWidget {
  const Pair(this.a, this.b, {super.key});
  final Widget a, b;
  @override
  Widget build(BuildContext context) {
    final stack = MediaQuery.sizeOf(context).width < 400 &&
        MediaQuery.textScalerOf(context).scale(10) > 14;
    return stack
        ? Column(children: [a, gap(), b])
        : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: a),
            const SizedBox(width: 12),
            Expanded(child: b)
          ]);
  }
}
