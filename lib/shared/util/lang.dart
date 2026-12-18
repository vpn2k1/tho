import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

final langNotifier = ValueNotifier<String>('vi');

Future<void> loadLang() async {
  final p = await SharedPreferences.getInstance();
  langNotifier.value = p.getString('lang') == 'en' ? 'en' : 'vi';
}

Future<void> setLang(String code) async {
  langNotifier.value = code;
  await (await SharedPreferences.getInstance()).setString('lang', code);
}

bool isVi(BuildContext c) => Localizations.localeOf(c).languageCode == 'vi';
String tr(BuildContext c, String vi, String en) => isVi(c) ? vi : en;

/// 1234567.8 -> "1 234 568" (dec=0) with NBSP grouping.
String fmt(num v, [int dec = 0]) {
  final s = v.toStringAsFixed(dec);
  final i = s.indexOf('.');
  final ip = i < 0 ? s : s.substring(0, i);
  final g = ip.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ' ');
  return i < 0 ? g : '$g${s.substring(i)}';
}
