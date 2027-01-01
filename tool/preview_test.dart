// 把畫面算成圖片，不用編譯 APK 就能檢查設計。在 GitHub 上執行：
//   PREVIEW_FONT=字型.ttf flutter test --update-goldens tool/preview_test.dart
// 圖片會放在 tool/previews/。字型和手機上的略有不同，最後仍以模擬器截圖為準。
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schedule/main.dart';

void main() {
  setUpAll(() async {
    final bytes = File(Platform.environment['PREVIEW_FONT']!).readAsBytesSync();
    for (final family in ['CupertinoSystemText', 'CupertinoSystemDisplay']) {
      final loader = FontLoader(family)
        ..addFont(Future.value(ByteData.sublistView(bytes)));
      await loader.load();
    }
  });

  for (final (name, size, dark, samples, scroll, scale) in [
    ('empty-light', const Size(393, 852), false, false, 0.0, 1.0),
    ('empty-dark', const Size(393, 852), true, false, 0.0, 1.0),
    ('week-light', const Size(393, 852), false, true, 0.0, 1.0),
    ('week-dark', const Size(393, 852), true, true, 0.0, 1.0),
    ('week-scrolled', const Size(393, 852), false, true, 150.0, 1.0),
    ('small-phone', const Size(320, 640), false, true, 0.0, 1.0),
    ('large-text', const Size(393, 852), false, true, 0.0, 1.6),
  ]) {
    testWidgets(name, (tester) async {
      tester.view
        ..devicePixelRatio = 2
        ..physicalSize = size * 2
        ..padding = const FakeViewPadding(top: 94, bottom: 48)
        ..viewPadding = const FakeViewPadding(top: 94, bottom: 48);
      tester.platformDispatcher
        ..platformBrightnessTestValue = dark
            ? Brightness.dark
            : Brightness.light
        ..textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await tester.pumpWidget(const ScheduleApp());
      if (samples) {
        await tester.tap(find.text('載入範例'));
        await tester.pumpAndSettle();
      }
      if (scroll > 0) {
        await tester.drag(find.byType(CustomScrollView), Offset(0, -scroll));
        await tester.pumpAndSettle();
      }
      await expectLater(
        find.byType(ScheduleApp),
        matchesGoldenFile('previews/$name.png'),
      );
    });
  }
}
