import 'palette.dart';

/// 一門課在一週裡的一個時段。
class Course {
  const Course({
    required this.name,
    required this.place,
    required this.weekday,
    required this.firstPeriod,
    required this.lastPeriod,
    required this.color,
  }) : assert(weekday >= 1 && weekday <= 7),
       assert(firstPeriod >= 1 && firstPeriod <= lastPeriod);

  final String name;
  final String place;

  /// 1 是星期一，7 是星期日。
  final int weekday;
  final int firstPeriod;
  final int lastPeriod;
  final CourseColor color;
}

/// 一天裡的一段，例如上午的第 1 到 4 節。
class DayPart {
  const DayPart(this.name, this.firstPeriod, this.lastPeriod);

  final String name;
  final int firstPeriod;
  final int lastPeriod;

  int get length => lastPeriod - firstPeriod + 1;
}

/// 先假設一天 12 節，上午、下午、晚上各 4 節。第 2 階段會改成可以自己設定。
const dayParts = [
  DayPart('上午', 1, 4),
  DayPart('下午', 5, 8),
  DayPart('晚上', 9, 12),
];

/// 用來預覽畫面的範例，不是使用者的資料，也不會儲存。
const sampleCourses = [
  Course(
    name: '微積分',
    place: '理教 201',
    weekday: 1,
    firstPeriod: 1,
    lastPeriod: 2,
    color: CourseColor.blue,
  ),
  Course(
    name: '大學英文',
    place: '文館 305',
    weekday: 1,
    firstPeriod: 5,
    lastPeriod: 6,
    color: CourseColor.orange,
  ),
  Course(
    name: '程式設計',
    place: '資工 102',
    weekday: 2,
    firstPeriod: 3,
    lastPeriod: 4,
    color: CourseColor.indigo,
  ),
  Course(
    name: '普通物理',
    place: '理教 110',
    weekday: 2,
    firstPeriod: 6,
    lastPeriod: 7,
    color: CourseColor.green,
  ),
  Course(
    name: '微積分',
    place: '理教 201',
    weekday: 3,
    firstPeriod: 1,
    lastPeriod: 2,
    color: CourseColor.blue,
  ),
  Course(
    name: '體育',
    place: '體育館',
    weekday: 3,
    firstPeriod: 7,
    lastPeriod: 8,
    color: CourseColor.teal,
  ),
  Course(
    name: '線性代數',
    place: '理教 203',
    weekday: 4,
    firstPeriod: 2,
    lastPeriod: 4,
    color: CourseColor.purple,
  ),
  Course(
    name: '設計思考',
    place: '通識 401',
    weekday: 4,
    firstPeriod: 9,
    lastPeriod: 10,
    color: CourseColor.pink,
  ),
  Course(
    name: '程式設計實習',
    place: '電腦教室',
    weekday: 5,
    firstPeriod: 5,
    lastPeriod: 7,
    color: CourseColor.indigo,
  ),
  Course(
    name: '班會',
    place: '資工 102',
    weekday: 5,
    firstPeriod: 4,
    lastPeriod: 4,
    color: CourseColor.orange,
  ),
];
