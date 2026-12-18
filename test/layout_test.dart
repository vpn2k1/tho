import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tho/features/cut/screens/cut_form_screen.dart';
import 'package:tho/features/cut/screens/cut_list_screen.dart';
import 'package:tho/features/dashboard/screens/dashboard_screen.dart';
import 'package:tho/features/measure/screens/measure_form_screen.dart';
import 'package:tho/features/measure/screens/measure_list_screen.dart';
import 'package:tho/features/settings/screens/settings_screen.dart';
import 'package:tho/features/tiles/screens/tiles_form_screen.dart';
import 'package:tho/features/tiles/screens/tiles_list_screen.dart';
import 'package:tho/shared/ui/theme.dart';
import 'helpers.dart';

const long =
    'Phòng khách rất dài tên để thử cắt chữ tràn dòng ở màn hình nhỏ nhất';
final measure = MemStore([
  {
    'name': long,
    'w': 4200,
    'h': 5600,
    'area': 23.52,
    'note': 'Ghi chú dài $long',
    'ts': 1
  },
  {'name': 'Bếp', 'w': 3000, 'h': 2000, 'area': 6.0, 'note': '', 'ts': 2},
]);
final tiles = MemStore([
  {
    'name': long,
    'mode': 'dim',
    'len': 5.0,
    'wid': 4.0,
    'area': 20.0,
    'tl': 60,
    'tw': 60,
    'waste': 10,
    'count': 123456,
    'ts': 3
  },
]);
final cut = MemStore([
  {
    'name': long,
    'stock': 6000,
    'kerf': 3,
    'list': '2400x2, 1800x3, 6500x1, abc',
    'bars': 3,
    'pieces': 6,
    'ts': 4
  },
]);

Future<void> pumpAt(WidgetTester t, Widget child, Size size, double scale,
    TargetPlatform p) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(const SizedBox());
  await t.pumpWidget(MaterialApp(
    theme: buildTheme().copyWith(platform: p),
    locale: const Locale('vi'),
    supportedLocales: const [Locale('vi'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (c, w) => MediaQuery(
        data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
        child: w!),
    home: child,
  ));
  await t.pump(const Duration(milliseconds: 300));
  await t.pump(const Duration(milliseconds: 300));
}

void main() {
  final screens = <String, Widget Function()>{
    'dashboard': () => Scaffold(
        body: DashboardScreen(
            onGoto: (_) {}, measure: measure, tiles: tiles, cut: cut)),
    'measure list': () => Scaffold(body: MeasureListScreen(store: measure)),
    'tiles list': () =>
        Scaffold(body: TilesListScreen(store: tiles, measures: measure)),
    'cut list': () => Scaffold(body: CutListScreen(store: cut)),
    'measure form': () => MeasureFormScreen(store: measure, rec: null),
    'tiles form': () => TilesFormScreen(store: tiles, measures: measure),
    'cut form': () => CutFormScreen(store: cut),
    'settings': () => SettingsScreen(
        stores: {'measure': measure, 'tiles': tiles, 'cut': cut}),
  };
  for (final size in const [Size(320, 568), Size(390, 844), Size(768, 1024)]) {
    for (final scale in const [1.0, 1.5, 2.0]) {
      for (final p in const [TargetPlatform.android, TargetPlatform.iOS]) {
        screens.forEach((name, build) {
          testWidgets('$name $size x$scale $p', (t) async {
            await pumpAt(t, build(), size, scale, p);
            expect(t.takeException(), isNull);
          });
        });
        // Forms opened on a record with long data (edit mode) + validation errors shown.
        testWidgets('forms edit/errors $size x$scale $p', (t) async {
          final m = (await measure.all()).first,
              ti = (await tiles.all()).first,
              c = (await cut.all()).first;
          for (final w in [
            MeasureFormScreen(store: measure, rec: m),
            TilesFormScreen(store: tiles, measures: measure, rec: ti),
            CutFormScreen(store: cut, rec: c),
          ]) {
            await pumpAt(t, w, size, scale, p);
            expect(t.takeException(), isNull);
          }
          await pumpAt(t, CutFormScreen(store: MemStore()), size, scale, p);
          final lf = find.byType(TextFormField).last;
          await t.ensureVisible(lf);
          await t.pump();
          await t.enterText(lf, '2400x2, abc, 6500');
          await t.pump();
          await t.tap(find.byIcon(Icons.check).last);
          await t.pump(const Duration(milliseconds: 300));
          expect(find.textContaining('Không hiểu'), findsOneWidget);
          expect(t.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('edit updates instead of creating', (t) async {
    final store = MemStore([
      {'name': 'Bếp', 'w': 3000, 'h': 2000, 'area': 6.0, 'note': '', 'ts': 7}
    ]);
    final r = (await store.all()).first;
    await pumpAt(t, MeasureFormScreen(store: store, rec: r),
        const Size(390, 844), 1, TargetPlatform.android);
    await t.enterText(find.byType(TextFormField).at(1), '4000');
    await t.tap(find.byIcon(Icons.check).last);
    await t.pumpAndSettle();
    final all = await store.all();
    expect(all.length, 1);
    expect(all.first.data['w'], 4000);
    expect(all.first.data['area'], 8.0);
    expect(all.first.ts, 7);
  });

  testWidgets('measure form blocks empty / zero input', (t) async {
    final store = MemStore();
    await pumpAt(t, MeasureFormScreen(store: store), const Size(390, 844), 1,
        TargetPlatform.android);
    await t.tap(find.byIcon(Icons.check).last);
    await t.pump();
    expect((await store.all()), isEmpty);
    expect(find.text('Bắt buộc nhập'), findsNWidgets(3));
  });
}
