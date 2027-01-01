import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schedule/course.dart';
import 'package:schedule/day_part_card.dart';
import 'package:schedule/main.dart';
import 'package:schedule/week_page.dart';

DateTime _friday() => DateTime(2027, 1, 1);

void _setPhone(WidgetTester tester, Size size, {double textScale = 1}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
}

void main() {
  testWidgets('一開始是空白課表，並說明下一步', (tester) async {
    _setPhone(tester, const Size(393, 1400));
    await tester.pumpWidget(const ScheduleApp());
    expect(find.text('還沒有課程'), findsOneWidget);
    for (final part in dayParts) {
      expect(find.text(part.name), findsOneWidget);
    }
  });

  testWidgets('可以載入範例，也可以清除', (tester) async {
    _setPhone(tester, const Size(393, 1400));
    await tester.pumpWidget(const ScheduleApp());

    await tester.tap(find.text('載入範例'));
    await tester.pumpAndSettle();
    expect(find.text('還沒有課程'), findsNothing);
    expect(
      find.bySemanticsLabel(RegExp('微積分')),
      findsNWidgets(sampleCourses.where((c) => c.name == '微積分').length),
    );

    await tester.tap(find.text('清除範例').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('還沒有課程'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('微積分')), findsNothing);
  });

  test('只有四個漢字的名稱會兩字一組', () {
    expect(keepPairs('線性代數'), '線\u2060性代\u2060數');
    for (final name in ['體育', '微積分', '程式設計實習', '理教 201', 'C++ 1']) {
      expect(keepPairs(name), name);
    }
  });

  testWidgets('只有今天會標示成今天', (tester) async {
    _setPhone(tester, const Size(393, 852));
    await tester.pumpWidget(const CupertinoApp(home: WeekPage(now: _friday)));
    expect(find.bySemanticsLabel(RegExp('今天')), findsOneWidget);
    expect(find.bySemanticsLabel('今天，1月1日，星期五'), findsOneWidget);
    expect(find.bySemanticsLabel('12月28日，星期一'), findsOneWidget);
  });

  testWidgets('放過夜再打開，今天會更新', (tester) async {
    _setPhone(tester, const Size(393, 852));
    var now = DateTime(2027, 1, 1, 23);
    await tester.pumpWidget(CupertinoApp(home: WeekPage(now: () => now)));

    now = DateTime(2027, 1, 2, 8);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(find.bySemanticsLabel('今天，1月2日，星期六'), findsOneWidget);
  });

  // 版面超出時 Flutter 會丟出例外，測試就會失敗。
  for (final (name, size, scale) in [
    ('小螢幕', const Size(320, 568), 1.0),
    ('小螢幕加最大字體', const Size(320, 568), 2.0),
    ('橫向', const Size(852, 393), 1.3),
  ]) {
    testWidgets('$name時不會超出畫面', (tester) async {
      _setPhone(tester, size, textScale: scale);
      await tester.pumpWidget(const CupertinoApp(home: WeekPage(now: _friday)));
      await tester.ensureVisible(find.text('載入範例'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('載入範例'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('晚上'), findsOneWidget);
    });
  }
}
