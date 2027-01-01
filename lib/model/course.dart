enum PresetColor { blue, orange, green, purple, pink, teal, indigo }

/// 課程的顏色：七種預設色之一，或使用者自選的任何顏色。
///
/// 畫面上的底色和文字色在 `widgets/palette.dart` 決定。
class CourseColor {
  const CourseColor.preset(PresetColor this.preset) : rgb = null;
  const CourseColor.custom(int this.rgb) : preset = null;

  static const blue = CourseColor.preset(PresetColor.blue);
  static const orange = CourseColor.preset(PresetColor.orange);
  static const green = CourseColor.preset(PresetColor.green);
  static const purple = CourseColor.preset(PresetColor.purple);
  static const pink = CourseColor.preset(PresetColor.pink);
  static const teal = CourseColor.preset(PresetColor.teal);
  static const indigo = CourseColor.preset(PresetColor.indigo);

  static const presets = [blue, orange, green, purple, pink, teal, indigo];

  final PresetColor? preset;

  /// 自選的顏色，格式是 0xRRGGBB。
  final int? rgb;

  bool get isCustom => rgb != null;

  /// 預設色存成名稱，自選色存成 `#rrggbb`。
  String toJson() =>
      preset?.name ?? '#${rgb!.toRadixString(16).padLeft(6, '0')}';

  static CourseColor fromJson(Object? json) {
    if (json is! String) return blue;
    if (json.startsWith('#')) {
      final rgb = int.tryParse(json.substring(1), radix: 16);
      return rgb == null ? blue : CourseColor.custom(rgb & 0xFFFFFF);
    }
    final preset = PresetColor.values.asNameMap()[json];
    return preset == null ? blue : CourseColor.preset(preset);
  }

  @override
  bool operator ==(Object other) =>
      other is CourseColor && other.preset == preset && other.rgb == rgb;

  @override
  int get hashCode => Object.hash(preset, rgb);
}

/// 一門課在一週裡的一個時段。同一門課一週上兩次，就是兩筆。
class Course {
  const Course({
    required this.id,
    required this.name,
    this.place = '',
    this.teacher = '',
    required this.weekday,
    required this.firstPeriod,
    required this.lastPeriod,
    required this.weeks,
    required this.color,
  }) : assert(weekday >= 1 && weekday <= 7),
       assert(firstPeriod >= 1 && firstPeriod <= lastPeriod);

  final String id;
  final String name;
  final String place;
  final String teacher;

  /// 1 是星期一，7 是星期日。
  final int weekday;
  final int firstPeriod;
  final int lastPeriod;

  /// 在學期的哪幾週上課，由小到大。
  final List<int> weeks;
  final CourseColor color;

  /// 兩門課是否會在同一週的同一節撞在一起。
  bool conflictsWith(Course other) =>
      weekday == other.weekday &&
      firstPeriod <= other.lastPeriod &&
      other.firstPeriod <= lastPeriod &&
      weeks.any(other.weeks.contains);

  Course copyWith({CourseColor? color}) => Course(
    id: id,
    name: name,
    place: place,
    teacher: teacher,
    weekday: weekday,
    firstPeriod: firstPeriod,
    lastPeriod: lastPeriod,
    weeks: weeks,
    color: color ?? this.color,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'place': place,
    'teacher': teacher,
    'weekday': weekday,
    'first': firstPeriod,
    'last': lastPeriod,
    'weeks': weeks,
    'color': color.toJson(),
  };

  static Course fromJson(Map<String, Object?> json) => Course(
    id: json['id']! as String,
    name: json['name']! as String,
    place: json['place']! as String,
    teacher: json['teacher']! as String,
    weekday: json['weekday']! as int,
    firstPeriod: json['first']! as int,
    lastPeriod: json['last']! as int,
    weeks: (json['weeks']! as List).cast<int>(),
    color: CourseColor.fromJson(json['color']),
  );
}

/// 把同一天的課分到左右幾欄，撞在一起的課才不會互相蓋住。
///
/// 回傳每門課的（第幾欄，共幾欄）。
Map<Course, (int, int)> assignLanes(Iterable<Course> sameDay) {
  final sorted = sameDay.toList()
    ..sort((a, b) => a.firstPeriod.compareTo(b.firstPeriod));
  final result = <Course, (int, int)>{};
  var group = <Course>[];
  var laneEnds = <int>[];
  final lanes = <Course, int>{};

  void finishGroup() {
    for (final course in group) {
      result[course] = (lanes[course]!, laneEnds.length);
    }
    group = [];
    laneEnds = [];
  }

  for (final course in sorted) {
    if (laneEnds.every((end) => end < course.firstPeriod)) finishGroup();
    var lane = laneEnds.indexWhere((end) => end < course.firstPeriod);
    if (lane < 0) {
      lane = laneEnds.length;
      laneEnds.add(course.lastPeriod);
    } else {
      laneEnds[lane] = course.lastPeriod;
    }
    lanes[course] = lane;
    group.add(course);
  }
  finishGroup();
  return result;
}
