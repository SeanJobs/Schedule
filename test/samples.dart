import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schedule/app.dart';
import 'package:schedule/model/course.dart';
import 'package:schedule/store/app_store.dart';
import 'package:schedule/store/storage.dart';

/// 測試用的「今天」：第 3 週的星期五。
DateTime friday() => DateTime(2027, 1, 1, 9);
final semesterStart = DateTime(2026, 12, 14);

List<int> weeks(int from, int to, [int step = 1]) => [
  for (var w = from; w <= to; w += step) w,
];

Course course(
  String name,
  String place,
  int weekday,
  int first,
  int last,
  CourseColor color, {
  List<int>? onWeeks,
  String? id,
}) => Course(
  id: id ?? '$name-$weekday-$first',
  name: name,
  place: place,
  weekday: weekday,
  firstPeriod: first,
  lastPeriod: last,
  weeks: onWeeks ?? weeks(1, 20),
  color: color,
);

final sampleCourses = [
  course('微積分', '理教 201', 1, 1, 2, CourseColor.blue),
  course('大學英文', '文館 305', 1, 5, 6, CourseColor.orange),
  course('程式設計', '資工 102', 2, 3, 4, CourseColor.indigo),
  course('普通物理', '理教 110', 2, 6, 7, CourseColor.green),
  course('微積分', '理教 201', 3, 1, 2, CourseColor.blue),
  course('體育', '體育館', 3, 7, 8, CourseColor.teal, onWeeks: weeks(1, 19, 2)),
  course('線性代數', '理教 203', 4, 2, 4, CourseColor.purple),
  course('設計思考', '通識 401', 4, 9, 10, const CourseColor.custom(0xB8860B)),
  course('程式設計實習', '電腦教室', 5, 5, 7, CourseColor.indigo),
  course('班會', '資工 102', 5, 4, 4, CourseColor.orange),
];

AppStore sampleStore({Storage? storage, bool empty = false}) {
  final store = AppStore(storage ?? MemoryStorage(), now: friday);
  if (!empty) {
    store.setSemesterStart(semesterStart);
    for (final c in sampleCourses) {
      store.saveCourse(c);
    }
  }
  return store;
}

const traditional = Locale.fromSubtags(
  languageCode: 'zh',
  scriptCode: 'Hant',
  countryCode: 'TW',
);

Future<void> openApp(
  WidgetTester tester,
  AppStore store, {
  Size size = const Size(393, 852),
  double textScale = 1,
  Locale locale = traditional,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(ScheduleApp(store: store));
  await tester.pumpAndSettle();
}

/// 已經存有範例課表的儲存空間。
MemoryStorage sampleStorage() {
  final storage = MemoryStorage();
  sampleStore(storage: storage);
  return storage;
}
