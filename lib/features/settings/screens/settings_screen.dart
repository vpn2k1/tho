import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../shared/data/db.dart';
import '../../../shared/ui/widgets.dart';
import '../../../shared/util/lang.dart';
import '../services/backup.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.stores});
  final Map<String, RecordStore> stores;
  @override
  State<SettingsScreen> createState() => _State();
}

class _State extends State<SettingsScreen> {
  final paste = TextEditingController();

  void _msg(String s) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  Future<void> _export() async {
    final vi = isVi(context);
    await Clipboard.setData(
        ClipboardData(text: await exportBackup(widget.stores)));
    _msg(vi
        ? 'Đã chép dữ liệu (JSON) vào clipboard. Hãy dán vào ghi chú để lưu.'
        : 'Data (JSON) copied to clipboard. Paste it into a note to keep it.');
  }

  Future<void> _import() async {
    final vi = isVi(context);
    final Map<String, List<Map<String, dynamic>>> data;
    try {
      data = parseBackup(paste.text);
    } on FormatException {
      _msg(vi
          ? 'Dữ liệu dán vào không đúng định dạng sao lưu của Thợ.'
          : 'The pasted text is not a valid Tho backup.');
      return;
    }
    final n = data.values.fold<int>(0, (a, l) => a + l.length);
    final ok = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
              title: Text(vi ? 'Ghi đè dữ liệu?' : 'Overwrite data?'),
              content: Text(vi
                  ? 'Toàn bộ dữ liệu hiện tại sẽ bị thay bằng $n bản ghi trong bản sao lưu.'
                  : 'All current data will be replaced by $n records from the backup.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(d, false),
                    child: Text(vi ? 'Huỷ' : 'Cancel')),
                TextButton(
                    onPressed: () => Navigator.pop(d, true),
                    child: Text(vi ? 'Khôi phục' : 'Restore')),
              ],
            ));
    if (ok != true) return;
    await importBackup(paste.text, widget.stores);
    paste.clear();
    _msg(vi ? 'Đã khôi phục $n bản ghi.' : 'Restored $n records.');
  }

  Future<void> _fromClipboard() async {
    final t = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    if (t != null) setState(() => paste.text = t);
  }

  @override
  Widget build(BuildContext context) {
    final vi = isVi(context);
    return Scaffold(
      appBar: AppBar(
          title: Text(vi ? 'Cài đặt' : 'Settings',
              style: const TextStyle(fontSize: 16))),
      body: GridBg(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Cap(vi ? 'Ngôn ngữ' : 'Language'),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            ChoiceChip(
                label: const Text('Tiếng Việt'),
                selected: vi,
                onSelected: (_) => setLang('vi')),
            ChoiceChip(
                label: const Text('English'),
                selected: !vi,
                onSelected: (_) => setLang('en')),
          ]),
          gap(28),
          Cap(vi ? 'Sao lưu' : 'Backup'),
          const SizedBox(height: 8),
          OutlinedButton.icon(
              onPressed: _export,
              icon: const Icon(Icons.copy, size: 18),
              label: Text(
                  vi
                      ? 'Sao chép toàn bộ dữ liệu (JSON)'
                      : 'Copy all data (JSON)',
                  textAlign: TextAlign.center)),
          gap(28),
          Cap(vi ? 'Khôi phục' : 'Restore'),
          const SizedBox(height: 8),
          TextField(
              controller: paste,
              minLines: 4,
              maxLines: 8,
              decoration: InputDecoration(
                  hintText: vi
                      ? 'Dán JSON sao lưu vào đây'
                      : 'Paste backup JSON here')),
          gap(8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton(
                onPressed: _fromClipboard,
                child: Text(vi ? 'Dán từ clipboard' : 'Paste from clipboard')),
            FilledButton(
                onPressed: _import, child: Text(vi ? 'Khôi phục' : 'Restore')),
          ]),
        ]),
      ),
    );
  }
}
