import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schedule/import/timetable_parser.dart';
import 'package:schedule/l10n/strings.dart';
import 'package:schedule/model/periods.dart';
import 'package:schedule/pages/import_page.dart';
import 'package:schedule/pages/import_review_page.dart';
import 'package:schedule/store/app_store.dart';
import 'package:schedule/widgets/day_part_card.dart';

import 'samples.dart';

Finder semantics(String pattern) => find.bySemanticsLabel(RegExp(pattern));

void main() {
  group('週課表', () {
    testWidgets('目前這一週標示本週，滑動後只顯示第幾週', (tester) async {
      await openApp(tester, sampleStore());
      expect(find.text('第 3 週（本週）'), findsOneWidget);
      expect(semantics('今天, 1月1日'), findsOneWidget);
      expect(find.text('今天'), findsNothing);

      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('第 4 週'), findsOneWidget);
      expect(semantics('今天, '), findsNothing);
      expect(semantics('1月4日'), findsOneWidget);

      await tester.tap(find.text('今天'));
      await tester.pumpAndSettle();
      expect(find.text('第 3 週（本週）'), findsOneWidget);
    });

    testWidgets('只在單週上的課，雙週不會出現', (tester) async {
      await openApp(tester, sampleStore());
      expect(semantics('體育, 體育館'), findsOneWidget);
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
      expect(semantics('體育, 體育館'), findsNothing);
    });

    testWidgets('長按節數會跳出那一節的時間，點一下就關閉', (tester) async {
      await openApp(tester, sampleStore());
      await tester.longPressAt(
        tester.getCenter(semantics('第 2 節, 08:55 – 09:40')),
      );
      await tester.pumpAndSettle();
      expect(find.text('08:55 – 09:40'), findsOneWidget);
      await tester.tapAt(const Offset(200, 700));
      await tester.pumpAndSettle();
      expect(find.text('08:55 – 09:40'), findsNothing);
    });

    testWidgets('放過夜再打開，今天會更新', (tester) async {
      var now = DateTime(2027, 1, 1, 23);
      final store = AppStore(sampleStorage(), now: () => now);
      await store.load();
      await openApp(tester, store);
      expect(semantics('今天, 1月1日'), findsOneWidget);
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
      await tester.pumpAndSettle();
      expect(semantics('今天, 1月2日'), findsOneWidget);
    });

    test('只有四個漢字的名稱會兩字一組', () {
      expect(keepPairs('線性代數'), '線\u2060性代\u2060數');
      for (final name in ['體育', '微積分', '程式設計實習', '理教 201', 'C++ 1']) {
        expect(keepPairs(name), name);
      }
    });
  });

  group('手動排課', () {
    testWidgets('新增課程', (tester) async {
      final store = sampleStore(empty: true);
      await openApp(tester, store);
      await tester.tap(find.text('手動排課'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, '經濟學');
      await tester.pump();
      await tester.tap(find.text('儲存'));
      await tester.pumpAndSettle();

      final added = store.courses.single;
      expect(added.name, '經濟學');
      expect((added.weekday, added.firstPeriod, added.lastPeriod), (5, 1, 2));
      expect(added.weeks, weeks(1, 20));
      expect(semantics('經濟學'), findsOneWidget);
    });

    testWidgets('點空格會帶入那個時段', (tester) async {
      final store = sampleStore();
      await openApp(tester, store);
      // 星期五第 1 節是空的。
      final number = tester.getCenter(semantics('第 1 節, '));
      final day = tester.getCenter(semantics('今天, 1月1日'));
      await tester.tapAt(Offset(day.dx, number.dy));
      await tester.pumpAndSettle();
      expect(find.text('新增課程'), findsOneWidget);
      expect(find.text('第 1–2 節'), findsOneWidget);
      expect(find.text('08:00 – 09:40'), findsOneWidget);
    });

    testWidgets('衝堂時會先提醒', (tester) async {
      final store = sampleStore();
      await openApp(tester, store);
      final count = store.courses.length;
      await tester.tap(semantics('班會'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('節次'));
      await tester.pumpAndSettle();
      await tester.drag(
        find.byType(ListWheelScrollView).last,
        const Offset(0, -40),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('完成'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('儲存'));
      await tester.pumpAndSettle();
      expect(find.text('和「程式設計實習」衝堂'), findsOneWidget);
      await tester.tap(find.text('仍要儲存'));
      await tester.pumpAndSettle();
      expect(store.courses.length, count);
      expect(store.courses.last.lastPeriod, 5);
    });

    testWidgets('自訂顏色', (tester) async {
      final store = sampleStore();
      await openApp(tester, store, size: const Size(393, 1200));
      await tester.tap(semantics('班會'));
      await tester.pumpAndSettle();
      await tester.tap(semantics('^自訂顏色'));
      await tester.pumpAndSettle();
      await tester.tapAt(tester.getCenter(semantics('^色相')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('完成'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('儲存'));
      await tester.pumpAndSettle();
      expect(
        store.courses.firstWhere((c) => c.name == '班會').color.isCustom,
        isTrue,
      );
    });

    testWidgets('刪除前會先確認', (tester) async {
      final store = sampleStore();
      await openApp(tester, store, size: const Size(393, 1400));
      await tester.tap(semantics('班會'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('刪除課程'));
      await tester.pumpAndSettle();
      expect(store.courses.any((c) => c.name == '班會'), isTrue);
      await tester.tap(find.text('刪除'));
      await tester.pumpAndSettle();
      expect(store.courses.any((c) => c.name == '班會'), isFalse);
    });
  });

  group('月曆', () {
    testWidgets('列出選到那天的課，也能換月', (tester) async {
      await openApp(tester, sampleStore(), size: const Size(393, 1200));
      await tester.tap(find.text('月曆'));
      await tester.pumpAndSettle();
      expect(find.text('2027年1月'), findsWidgets);
      expect(find.text('1月1日 星期五 · 第 3 週'), findsOneWidget);
      expect(find.text('程式設計實習'), findsOneWidget);

      await tester.tap(semantics('1月4日 星期一'));
      await tester.pumpAndSettle();
      expect(find.text('大學英文'), findsOneWidget);
      expect(find.text('14:00 – 15:40 · 第 5–6 節 · 文館 305'), findsOneWidget);

      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('2027年2月'), findsWidgets);
      await tester.tap(find.text('今天').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('2027年1月'), findsWidgets);
    });
  });

  group('設定', () {
    testWidgets('三種主題', (tester) async {
      final store = sampleStore();
      await openApp(tester, store, size: const Size(393, 1400));
      await tester.tap(find.text('設定'));
      await tester.pumpAndSettle();
      Brightness shown() =>
          CupertinoTheme.brightnessOf(tester.element(find.text('外觀')));
      expect(shown(), Brightness.light);
      await tester.tap(find.text('深色'));
      await tester.pumpAndSettle();
      expect(shown(), Brightness.dark);
      await tester.tap(find.text('跟隨系統'));
      await tester.pumpAndSettle();
      expect(shown(), Brightness.light);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(shown(), Brightness.dark);
    });

    testWidgets('雲端備份預設關閉，由使用者決定', (tester) async {
      final store = sampleStore();
      await openApp(tester, store, size: const Size(393, 1400));
      await tester.tap(find.text('設定'));
      await tester.pumpAndSettle();
      expect(store.cloudBackup, isFalse);
      await tester.tap(find.byType(CupertinoSwitch));
      await tester.pumpAndSettle();
      expect(store.cloudBackup, isTrue);
    });

    testWidgets('自動推算每節時間', (tester) async {
      final store = sampleStore();
      await openApp(tester, store, size: const Size(393, 1800));
      await tester.tap(find.text('設定'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('每節上課時間'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('每節長度'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListWheelScrollView), const Offset(0, -40));
      await tester.pumpAndSettle();
      await tester.tap(find.text('完成'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('套用到所有節次'));
      await tester.pumpAndSettle();
      expect(store.periods.first, const Period(480, 530));
      expect(find.text('08:00 – 08:50'), findsOneWidget);
    });

    testWidgets('節次時間重疊時不能按完成', (tester) async {
      final store = sampleStore();
      await openApp(tester, store, size: const Size(393, 1800));
      await tester.tap(find.text('設定'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('每節上課時間'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('第 1 節'));
      await tester.pumpAndSettle();
      // 把結束時間往後撥一小時，會撞到第 2 節。
      await tester.drag(
        find.byType(ListWheelScrollView).at(2),
        const Offset(0, -40),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('完成'));
      await tester.pumpAndSettle();
      expect(find.text('結束要晚於開始，也不能和前後節重疊。'), findsOneWidget);
      expect(store.periods, defaultPeriods);
    });
  });

  group('匯入', () {
    test('網址', () {
      expect('${schoolUri(' jw.example.edu ')}', 'https://jw.example.edu');
      expect('${schoolUri('http://10.0.0.1/jw')}', 'http://10.0.0.1/jw');
      for (final bad in ['', 'a b', 'javascript://alert(1)', 'file:///etc']) {
        expect(schoolUri(bad), isNull, reason: bad);
      }
    });

    test('解開網頁傳回的內容', () {
      expect(decodePages(r'"[\"<p>\\\"甲\\\"</p>\"]"'), ['<p>"甲"</p>']);
      expect(decodePages('["<p></p>"]'), ['<p></p>']);
    });

    testWidgets('先確認再取代現有課表', (tester) async {
      final store = sampleStore();
      await openApp(tester, store, size: const Size(393, 900));
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(
            CupertinoPageRoute<bool>(
              builder: (_) => const ImportReviewPage(
                found: [
                  ParsedCourse(
                    name: '高等數學',
                    place: '教1-101',
                    weekday: 1,
                    firstPeriod: 1,
                    lastPeriod: 2,
                    weeks: [1, 3, 5],
                  ),
                  ParsedCourse(
                    name: '體育',
                    weekday: 2,
                    firstPeriod: 3,
                    lastPeriod: 4,
                  ),
                ],
              ),
            ),
          );
      await tester.pumpAndSettle();
      expect(find.text('找到 2 堂課'), findsOneWidget);
      expect(find.textContaining('1–5 週（單週）'), findsOneWidget);
      expect(store.courses.length, sampleCourses.length);
      await tester.tap(find.text('取代現有課表'));
      await tester.pumpAndSettle();
      expect([for (final c in store.courses) c.name], ['高等數學', '體育']);
      expect(store.courses.last.weeks, weeks(1, 20));
    });
  });

  group('語言', () {
    test('依系統語言選擇', () {
      String pick(List<Locale> preferred) =>
          '${Strings.resolve(preferred, Strings.supportedLocales)}';
      expect(pick([const Locale('zh', 'TW')]), 'zh_Hant');
      expect(pick([const Locale('zh', 'HK')]), 'zh_Hant');
      expect(pick([traditional]), 'zh_Hant');
      expect(pick([const Locale('zh', 'CN')]), 'zh_Hans');
      expect(pick([const Locale('en', 'GB')]), 'en');
      expect(pick([const Locale('fr'), const Locale('zh', 'CN')]), 'zh_Hans');
      expect(pick([const Locale('fr')]), 'en');
    });

    testWidgets('簡體中文和英文', (tester) async {
      await openApp(tester, sampleStore(), locale: const Locale('zh', 'CN'));
      expect(find.text('第 3 周（本周）'), findsOneWidget);
      tester.platformDispatcher.localesTestValue = [const Locale('en', 'US')];
      await tester.pumpAndSettle();
      expect(find.text('Week 3 (This Week)'), findsOneWidget);
    });
  });

  // 版面超出時 Flutter 會丟出例外，測試就會失敗。
  for (final (name, size, scale, locale) in [
    ('小螢幕', const Size(320, 568), 1.0, traditional),
    ('小螢幕加最大字體', const Size(320, 568), 2.0, traditional),
    ('小螢幕英文大字', const Size(320, 568), 1.5, const Locale('en')),
    ('橫向', const Size(852, 393), 1.3, traditional),
  ]) {
    testWidgets('$name時每個畫面都不會超出', (tester) async {
      final store = sampleStore();
      await openApp(
        tester,
        store,
        size: size,
        textScale: scale,
        locale: locale,
      );
      final tabs = find.descendant(
        of: find.byType(CupertinoTabBar),
        matching: find.byType(Icon),
      );
      await tester.drag(find.byType(ListView).first, const Offset(0, -3000));
      await tester.pumpAndSettle();
      for (final tab in [1, 2]) {
        await tester.tap(tabs.at(tab));
        await tester.pumpAndSettle();
        await tester.drag(
          find.byType(CustomScrollView).hitTestable().first,
          const Offset(0, -3000),
        );
        await tester.pumpAndSettle();
      }
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      final strings = Strings.of(tester.element(find.byType(CupertinoTabBar)));
      await tester.tap(tabs.at(0));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(CupertinoIcons.add));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.addManually));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).last, const Offset(0, -3000));
      await tester.pumpAndSettle();
      navigator.pop();
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(CupertinoIcons.add));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.importFromSchool));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
