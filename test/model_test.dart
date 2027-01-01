import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:schedule/model/calendar.dart';
import 'package:schedule/model/course.dart';
import 'package:schedule/model/periods.dart';
import 'package:schedule/store/app_store.dart';
import 'package:schedule/store/storage.dart';

import 'samples.dart';

void main() {
  group('日期', () {
    test('開學那一週是第 1 週，即使開學日是星期三', () {
      final start = DateTime(2026, 9, 2);
      expect(weekNumber(start, DateTime(2026, 8, 31)), 1);
      expect(weekNumber(start, DateTime(2026, 9, 6, 23, 59)), 1);
      expect(weekNumber(start, DateTime(2026, 9, 7)), 2);
      expect(weekNumber(start, DateTime(2026, 8, 30)), 0);
    });

    test('一週的七天會跨年', () {
      final days = sampleStore().daysOfWeek(3);
      expect(days.first, DateTime(2026, 12, 28));
      expect(days.last, DateTime(2027, 1, 3));
    });

    test('學期外沒有目前週次', () {
      final store = sampleStore();
      expect(store.currentWeek, 3);
      store.setSemesterStart(DateTime(2027, 2, 22));
      expect(store.currentWeek, isNull);
    });
  });

  group('節次', () {
    test('依時間分成上午、下午、晚上', () {
      final parts = dayPartsOf(defaultPeriods);
      expect(
        [for (final p in parts) (p.kind, p.firstPeriod, p.lastPeriod)],
        [
          (DayPartKind.morning, 1, 4),
          (DayPartKind.afternoon, 5, 8),
          (DayPartKind.evening, 9, 12),
        ],
      );
    });

    test('自動推算會保留每段的開始時間', () {
      final filled = autoFillPeriods(
        defaultPeriods,
        classMinutes: 50,
        breakMinutes: 10,
      )!;
      expect('${filled[0]}', '08:00-08:50');
      expect('${filled[3]}', '11:00-11:50');
      expect('${filled[4]}', '14:00-14:50');
    });

    test('排不下時不套用', () {
      expect(
        autoFillPeriods(defaultPeriods, classMinutes: 90, breakMinutes: 10),
        isNull,
      );
    });

    test('時間顛倒或重疊都不行', () {
      expect(periodsAreValid(const [Period(60, 50)]), isFalse);
      expect(
        periodsAreValid(const [Period(60, 100), Period(90, 120)]),
        isFalse,
      );
      expect(
        periodsAreValid(const [Period(60, 100), Period(100, 120)]),
        isTrue,
      );
    });

    test('增減節數', () {
      expect(resizePeriods(defaultPeriods, 11), hasLength(11));
      expect(resizePeriods(defaultPeriods.sublist(0, 4), 6), hasLength(6));
      // 排到午夜就停，不會產生隔天的節次。
      expect(periodsAreValid(resizePeriods(defaultPeriods, 16)), isTrue);
    });
  });

  group('課程', () {
    test('單週和雙週的課不算衝堂', () {
      final odd = course('甲', '', 1, 1, 2, CourseColor.blue, onWeeks: [1, 3]);
      final even = course('乙', '', 1, 2, 3, CourseColor.blue, onWeeks: [2, 4]);
      final all = course('丙', '', 1, 2, 2, CourseColor.blue);
      expect(odd.conflictsWith(even), isFalse);
      expect(odd.conflictsWith(all), isTrue);
    });

    test('撞在一起的課會並排，其他的維持全寬', () {
      final a = course('甲', '', 1, 1, 2, CourseColor.blue);
      final b = course('乙', '', 1, 2, 3, CourseColor.blue);
      final c = course('丙', '', 1, 5, 6, CourseColor.blue);
      expect(assignLanes([c, a, b]), {a: (0, 2), b: (1, 2), c: (0, 1)});
    });

    test('改一堂課的顏色，同名的課會一起換', () {
      final store = sampleStore();
      const gold = CourseColor.custom(0xFFC800);
      store.saveCourse(
        store.courses.firstWhere((c) => c.name == '微積分').copyWith(color: gold),
      );
      final calculus = store.courses.where((c) => c.name == '微積分');
      expect(calculus, hasLength(2));
      expect(calculus.every((c) => c.color == gold), isTrue);
    });

    test('匯入時同名同色，節數和週數會自動增加', () {
      final store = AppStore(MemoryStorage(), now: friday)
        ..importCourses([
          course('甲', '', 1, 1, 2, CourseColor.blue, onWeeks: [1, 22], id: '1'),
          course('甲', '', 2, 13, 13, CourseColor.blue, id: '2'),
          course('乙', '', 3, 1, 2, CourseColor.blue, id: '3'),
        ], replace: true);
      expect(store.periods.length, 13);
      expect(store.weekCount, 22);
      expect(store.courses[0].color, store.courses[1].color);
      expect(store.courses[0].color, isNot(store.courses[2].color));
    });
  });

  group('儲存', () {
    late Directory root;
    setUp(() => root = Directory.systemTemp.createTempSync('schedule'));
    tearDown(() => root.deleteSync(recursive: true));
    File file(String folder) => File('${root.path}/$folder/schedule.json');

    test('重開後資料都還在', () async {
      final store = sampleStore(storage: FileStorage(root))
        ..setTheme(ThemeChoice.dark)
        ..setWeekCount(18);
      await store.flush();

      final reopened = AppStore(FileStorage(root), now: friday);
      await reopened.load();
      expect(
        jsonEncode([for (final c in reopened.courses) c.toJson()]),
        jsonEncode([for (final c in store.courses) c.toJson()]),
      );
      expect(reopened.theme, ThemeChoice.dark);
      expect(reopened.weekCount, 18);
      expect(reopened.semesterStart, semesterStart);
    });

    test('預設不放進雲端資料夾', () async {
      await sampleStore(storage: FileStorage(root)).flush();
      expect(file('local').existsSync(), isTrue);
      expect(file('cloud').existsSync(), isFalse);
    });

    test('開啟備份才放進雲端資料夾，關閉後裡面不留課表', () async {
      final store = sampleStore(storage: FileStorage(root))
        ..setCloudBackup(true);
      await store.flush();
      expect(file('cloud').readAsStringSync(), contains('微積分'));
      expect(file('local').existsSync(), isFalse);

      store.setCloudBackup(false);
      await store.flush();
      expect(file('cloud').readAsStringSync(), '{}');
      expect(file('local').readAsStringSync(), contains('微積分'));
    });

    test('檔案壞掉時從頭開始，但保留原檔', () async {
      file('local')
        ..createSync(recursive: true)
        ..writeAsStringSync('{"courses": [');
      final store = AppStore(FileStorage(root), now: friday);
      await store.load();
      expect(store.courses, isEmpty);
      expect(File('${file('local').path}.broken').existsSync(), isTrue);
    });
  });
}
