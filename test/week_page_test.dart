import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:schedule/main.dart';
import 'package:schedule/week.dart';
import 'package:schedule/week_page.dart';

void main() {
  testWidgets('app 打開後顯示空白的週課表', (tester) async {
    await tester.pumpWidget(const ScheduleApp());
    expect(find.text('課程表'), findsOneWidget);
    expect(find.text('還沒有課程'), findsOneWidget);
    for (final name in weekdayNames) {
      expect(find.text(name), findsOneWidget);
    }
  });

  testWidgets('小螢幕加上放大字體時不會超出畫面', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 568),
            textScaler: TextScaler.linear(1.3),
          ),
          child: WeekPage(today: DateTime(2027, 1, 1)),
        ),
      ),
    );

    // 版面超出時 Flutter 會丟出例外，測試就會失敗。
    expect(tester.takeException(), isNull);
    expect(find.text('12/28 – 1/3'), findsOneWidget);
  });
}
