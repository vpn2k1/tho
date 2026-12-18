import 'package:flutter/widgets.dart';
import 'app/app.dart';
import 'shared/util/lang.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadLang();
  runApp(const ThoApp());
}
