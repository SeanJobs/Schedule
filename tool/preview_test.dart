// 把畫面算成圖片，不用編譯 APK 就能檢查設計。在 GitHub 上執行：
//   PREVIEW_FONT=字型.ttf flutter test --update-goldens tool/preview_test.dart
// 圖片會放在 tool/previews/。字型和手機上的略有不同，最後仍以模擬器截圖為準。
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schedule/app.dart';
import 'package:schedule/store/app_store.dart';

import '../test/samples.dart';

typedef Steps = Future<void> Function(WidgetTester tester);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder.hitTestable().first);
  await tester.pumpAndSettle();
}

Steps _tab(String name, {double scroll = 0}) => (tester) async {
  await _tap(tester, find.text(name));
  if (scroll > 0) {
    await tester.drag(
      find.byType(CustomScrollView).hitTestable().first,
      Offset(0, -scroll),
    );
    await tester.pumpAndSettle();
  }
};

Future<void> _edit(WidgetTester tester) =>
    _tap(tester, find.bySemanticsLabel(RegExp('設計思考')));

final _screens = <String, (Steps?, {bool dark, bool empty, Locale locale})>{
  'week': (null, dark: false, empty: false, locale: traditional),
  'week-dark': (null, dark: true, empty: false, locale: traditional),
  'week-empty': (null, dark: false, empty: true, locale: traditional),
  'week-hans': (
    null,
    dark: false,
    empty: false,
    locale: const Locale('zh', 'CN'),
  ),
  'week-en': (null, dark: false, empty: false, locale: const Locale('en')),
  'week-next': (
    (tester) async {
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
    },
    dark: false,
    empty: false,
    locale: traditional,
  ),
  'period-bubble': (
    (tester) async {
      await tester.longPress(find.bySemanticsLabel(RegExp('^第 3 節, ')));
      await tester.pumpAndSettle();
    },
    dark: false,
    empty: false,
    locale: traditional,
  ),
  'month': (_tab('月曆'), dark: false, empty: false, locale: traditional),
  'month-dark': (_tab('月曆'), dark: true, empty: false, locale: traditional),
  'settings': (_tab('設定'), dark: false, empty: false, locale: traditional),
  'settings-dark': (
    _tab('設定', scroll: 500),
    dark: true,
    empty: false,
    locale: traditional,
  ),
  'periods': (
    (tester) async {
      await _tab('設定')(tester);
      await _tap(tester, find.text('每節上課時間'));
    },
    dark: false,
    empty: false,
    locale: traditional,
  ),
  'period-time': (
    (tester) async {
      await _tab('設定')(tester);
      await _tap(tester, find.text('每節上課時間'));
      await _tap(tester, find.text('第 2 節'));
    },
    dark: false,
    empty: false,
    locale: traditional,
  ),
  'editor': (_edit, dark: false, empty: false, locale: traditional),
  'editor-dark': (_edit, dark: true, empty: false, locale: traditional),
  'color': (
    (tester) async {
      await _edit(tester);
      await tester.drag(find.byType(ListView).last, const Offset(0, -500));
      await tester.pumpAndSettle();
      await _tap(tester, find.bySemanticsLabel('自訂顏色'));
    },
    dark: false,
    empty: false,
    locale: traditional,
  ),
  'import': (
    (tester) => _tap(tester, find.text('從教務系統匯入')),
    dark: false,
    empty: true,
    locale: traditional,
  ),
};

void main() {
  setUpAll(() async {
    Future<void> load(String family, ByteData font) =>
        (FontLoader(family)..addFont(Future.value(font))).load();
    final bytes = File(Platform.environment['PREVIEW_FONT']!).readAsBytesSync();
    for (final family in ['CupertinoSystemText', 'CupertinoSystemDisplay']) {
      await load(family, ByteData.sublistView(bytes));
    }
    await load(
      'packages/cupertino_icons/CupertinoIcons',
      await rootBundle.load(
        'packages/cupertino_icons/assets/CupertinoIcons.ttf',
      ),
    );
  });

  _screens.forEach((name, screen) {
    testWidgets(name, (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = screen.dark
          ? Brightness.dark
          : Brightness.light;
      final AppStore store = sampleStore(empty: screen.empty);
      await openApp(tester, store, locale: screen.locale);
      tester.view
        ..devicePixelRatio = 2
        ..physicalSize = const Size(393, 852) * 2
        ..padding = const FakeViewPadding(top: 94, bottom: 48)
        ..viewPadding = const FakeViewPadding(top: 94, bottom: 48);
      await tester.pumpAndSettle();
      await screen.$1?.call(tester);
      await expectLater(
        find.byType(ScheduleApp),
        matchesGoldenFile('previews/$name.png'),
      );
    });
  });
}
