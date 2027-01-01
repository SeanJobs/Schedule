import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../model/calendar.dart';
import '../model/course.dart';
import '../model/periods.dart';
import '../model/weeks.dart';
import 'storage.dart';

enum ThemeChoice { system, light, dark }

/// 整個 app 的資料：課程、節次、學期和設定。每次修改都會自動存檔。
class AppStore extends ChangeNotifier {
  AppStore(this._storage, {this.now = DateTime.now});

  final Storage _storage;

  /// 取得現在時間，測試時可以換成固定的日期。
  final DateTime Function() now;

  List<Course> _courses = const [];
  List<Period> _periods = defaultPeriods;
  DateTime? _semesterStart;
  int _weekCount = 20;
  ThemeChoice _theme = ThemeChoice.system;
  bool _cloudBackup = false;
  String _importUrl = '';
  Future<void> _pendingSave = Future.value();
  int _nextId = 0;

  List<Course> get courses => _courses;
  List<Period> get periods => _periods;
  int get weekCount => _weekCount;
  ThemeChoice get theme => _theme;
  bool get cloudBackup => _cloudBackup;

  /// 上次匯入時用的教務系統網址。
  String get importUrl => _importUrl;

  bool get hasSemesterStart => _semesterStart != null;

  /// 開學日期。還沒設定時，先把這一週當成第 1 週。
  DateTime get semesterStart => _semesterStart ?? mondayOf(now());

  DateTime get semesterEnd =>
      addDays(mondayOf(semesterStart), _weekCount * 7 - 1);

  /// 今天是第幾週；不在學期內則是 null。
  int? get currentWeek {
    final week = weekNumber(semesterStart, now());
    return week >= 1 && week <= _weekCount ? week : null;
  }

  /// 第 [week] 週的七天，從星期一到星期日。
  List<DateTime> daysOfWeek(int week) {
    final monday = addDays(mondayOf(semesterStart), (week - 1) * 7);
    return [for (var i = 0; i < 7; i++) addDays(monday, i)];
  }

  List<Course> coursesInWeek(int week) => [
    for (final c in _courses)
      if (c.weeks.contains(week)) c,
  ];

  /// 某一天要上的課，依節次排序。
  List<Course> coursesOn(DateTime date) {
    final week = weekNumber(semesterStart, date);
    if (week < 1 || week > _weekCount) return const [];
    return [
      for (final c in _courses)
        if (c.weekday == date.weekday && c.weeks.contains(week)) c,
    ]..sort((a, b) => a.firstPeriod.compareTo(b.firstPeriod));
  }

  /// 已經排了課的最後一節。節數不能設得比它少，不然課會消失。
  int get lastUsedPeriod =>
      _courses.fold(1, (last, c) => math.max(last, c.lastPeriod));

  String newId() => '${now().microsecondsSinceEpoch}-${_nextId++}';

  /// 同名的課用同一個顏色，新的課用最少人用的顏色。
  CourseColor colorFor(String name, [List<Course>? among]) {
    final courses = among ?? _courses;
    for (final c in courses) {
      if (c.name == name) return c.color;
    }
    final uses = {for (final color in CourseColor.presets) color: 0};
    for (final name in {for (final c in courses) c.name}) {
      final color = courses.firstWhere((c) => c.name == name).color;
      uses[color] = (uses[color] ?? 0) + 1;
    }
    return CourseColor.presets.reduce((a, b) => uses[b]! < uses[a]! ? b : a);
  }

  /// 新增課程，或取代 id 相同的課程。同名的課會一起換成同一個顏色。
  void saveCourse(Course course) => _update(() {
    _courses = [
      for (final c in _courses)
        if (c.id != course.id)
          c.name == course.name ? c.copyWith(color: course.color) : c,
      course,
    ];
  });

  void deleteCourse(String id) => _update(() {
    _courses = [
      for (final c in _courses)
        if (c.id != id) c,
    ];
  });

  void clearCourses() => _update(() => _courses = const []);

  /// 加入匯入的課程。節數或週數不夠時會自動增加。
  void importCourses(List<Course> imported, {required bool replace}) =>
      _update(() {
        final result = replace ? <Course>[] : [..._courses];
        for (final c in imported) {
          result.add(c.copyWith(color: colorFor(c.name, result)));
        }
        _courses = result;
        if (lastUsedPeriod > _periods.length) {
          _periods = resizePeriods(_periods, lastUsedPeriod);
        }
        for (final c in imported) {
          if (c.weeks.isNotEmpty) {
            _weekCount = math.max(_weekCount, c.weeks.last);
          }
        }
      });

  void setPeriods(List<Period> periods) {
    assert(periodsAreValid(periods));
    _update(() => _periods = List.unmodifiable(periods));
  }

  void setSemesterStart(DateTime date) =>
      _update(() => _semesterStart = dateOnly(date));

  void setWeekCount(int count) =>
      _update(() => _weekCount = count.clamp(1, maxWeeks));

  void setTheme(ThemeChoice theme) => _update(() => _theme = theme);

  void setCloudBackup(bool on) => _update(() => _cloudBackup = on);

  void setImportUrl(String url) => _update(() => _importUrl = url);

  void _update(VoidCallback change) {
    change();
    notifyListeners();
    final data = _toJson();
    final cloud = _cloudBackup;
    // 排隊依序存檔，連續修改時才不會互相覆蓋。
    _pendingSave = _pendingSave
        .then((_) => _storage.save(data, cloud: cloud))
        .onError((error, stack) {
          FlutterError.reportError(
            FlutterErrorDetails(exception: error!, stack: stack),
          );
        });
  }

  /// 等到目前的修改都存好。
  Future<void> flush() => _pendingSave;

  Map<String, Object?> _toJson() => {
    'version': 1,
    'courses': [for (final c in _courses) c.toJson()],
    'periods': [
      for (final p in _periods) [p.start, p.end],
    ],
    'semesterStart': _semesterStart?.toIso8601String(),
    'weekCount': _weekCount,
    'theme': _theme.name,
    'cloudBackup': _cloudBackup,
    'importUrl': _importUrl,
  };

  Future<void> load() async {
    final json = await _storage.load();
    if (json.isEmpty) return;
    _courses = [
      for (final c in json['courses']! as List)
        Course.fromJson((c as Map).cast<String, Object?>()),
    ];
    _periods = [
      for (final p in json['periods']! as List)
        Period((p as List)[0] as int, p[1] as int),
    ];
    final start = json['semesterStart'] as String?;
    _semesterStart = start == null ? null : DateTime.parse(start);
    _weekCount = json['weekCount']! as int;
    _theme =
        ThemeChoice.values.asNameMap()[json['theme']] ?? ThemeChoice.system;
    _cloudBackup = json['cloudBackup']! as bool;
    _importUrl = json['importUrl']! as String;
    notifyListeners();
  }
}

/// 讓底下的畫面都能用 `AppScope.of(context)` 取得資料，資料變動時自動重畫。
class AppScope extends InheritedNotifier<AppStore> {
  const AppScope({super.key, required AppStore store, required super.child})
    : super(notifier: store);

  static AppStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
