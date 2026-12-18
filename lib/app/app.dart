import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../shared/ui/theme.dart';
import '../shared/ui/widgets.dart';
import '../shared/util/lang.dart';
import '../features/cut/screens/cut_list_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/measure/screens/measure_list_screen.dart';
import '../features/tiles/screens/tiles_list_screen.dart';

class ThoApp extends StatelessWidget {
  const ThoApp({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String>(
        valueListenable: langNotifier,
        builder: (_, lang, __) => MaterialApp(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (c) => tr(c, 'Thợ', 'Tho Toolkit'),
          theme: buildTheme(),
          locale: Locale(lang),
          supportedLocales: const [Locale('vi'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const Shell(),
        ),
      );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final vi = isVi(context);
    final items = [
      (Icons.dashboard_outlined, vi ? 'Bảng điều khiển' : 'Dashboard'),
      (Icons.straighten, vi ? 'Đo & Ghi' : 'Measure'),
      (Icons.grid_view, vi ? 'Tính gạch' : 'Tiles'),
      (Icons.content_cut, vi ? 'Cắt' : 'Cut'),
    ];
    return Scaffold(
      body: GridBg(
        child: IndexedStack(index: tab, children: [
          DashboardScreen(onGoto: (i) => setState(() => tab = i)),
          MeasureListScreen(),
          TilesListScreen(),
          CutListScreen(),
        ]),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
            color: C.panel, border: Border(top: BorderSide(color: C.line))),
        child: SafeArea(
          child: Row(children: [
            for (var i = 0; i < 4; i++)
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => tab = i),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                    child: MediaQuery(
                      data: MediaQuery.of(context)
                          .copyWith(textScaler: TextScaler.noScaling),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(items[i].$1, color: tab == i ? C.yellow : C.dim),
                        const SizedBox(height: 2),
                        FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(items[i].$2,
                                maxLines: 1,
                                style: TextStyle(
                                    fontSize: 11,
                                    color: tab == i ? C.yellow : C.dim))),
                      ]),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
