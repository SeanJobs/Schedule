import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../model/course.dart';
import '../model/periods.dart';
import '../model/weeks.dart';

/// 畫面上的所有文字。新增文字時，三種語言都要寫，不然無法編譯。
abstract class Strings {
  const Strings();

  static const supportedLocales = [
    Locale('en'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  static const LocalizationsDelegate<Strings> delegate = _StringsDelegate();

  static Strings of(BuildContext context) =>
      Localizations.of<Strings>(context, Strings)!;

  /// 依系統的語言順序，挑第一個有支援的語言；都沒有就用英文。
  static Locale resolve(List<Locale>? preferred, Iterable<Locale> supported) {
    for (final locale in preferred ?? const <Locale>[]) {
      if (locale.languageCode == 'en') return supportedLocales[0];
      if (locale.languageCode != 'zh') continue;
      final traditional =
          locale.scriptCode == 'Hant' ||
          (locale.scriptCode == null &&
              const {'TW', 'HK', 'MO'}.contains(locale.countryCode));
      return supportedLocales[traditional ? 2 : 1];
    }
    return supportedLocales[0];
  }

  String get appName;
  String get done;
  String get cancel;
  String get save;
  String get ok;
  String get close;
  String get back;
  String get today;

  // 分頁
  String get timetableTab;
  String get monthTab;
  String get settingsTab;

  // 週課表
  String weekTitle(int week, {required bool isCurrent});
  List<String> get weekdays;
  String weekdayName(int weekday);
  String monthShort(int month);
  String fullDate(DateTime date);
  String dayPart(DayPartKind kind);
  String period(int number);
  String periodRange(int first, int last);
  String get showPeriodTimeHint;
  String get addCourse;
  String get emptyTitle;
  String get emptyBody;
  String get addManually;
  String get importFromSchool;
  String get semesterNotSet;
  String get semesterNotSetBody;

  // 月曆
  String monthTitle(DateTime month);
  String get noCoursesToday;
  String courseCount(int count);
  String weekLabel(int week);

  // 編輯課程
  String get newCourse;
  String get editCourse;
  String get name;
  String get namePlaceholder;
  String get place;
  String get teacher;
  String get optional;
  String get weekday;
  String get periods;
  String get weeks;
  String get allWeeks;
  String get oddWeeks;
  String get evenWeeks;
  String get color;
  String colorName(CourseColor color);
  String get customColor;
  String get hue;
  String get saturation;
  String get brightness;
  String get deleteCourse;
  String deleteCourseConfirm(String name);
  String get delete;
  String conflict(String other);
  String get conflictBody;
  String get saveAnyway;

  // 設定
  String get semester;
  String get semesterStart;
  String get notSet;
  String get semesterLength;
  String weekCount(int count);
  String get semesterEnd;
  String get classTimes;
  String get appearance;
  String get followSystem;
  String get light;
  String get dark;
  String get courses;
  String get clearCourses;
  String get clearCoursesConfirm;
  String get clear;
  String get cloud;
  String get cloudBackup;
  String get cloudBackupNote;

  // 節次時間
  String get periodsPerDay;
  String get autoFill;
  String get classLength;
  String get breakLength;
  String minutes(int count);
  String get applyToAll;
  String get autoFillNote;
  String get autoFillFailed;
  String get autoFillFailedBody;
  String get invalidTime;
  String get addPeriod;
  String get removePeriod;

  // 匯入
  String get importTitle;
  String get importSteps;
  String get schoolUrl;
  String get open;
  String get importPrivacy;
  String get importThisPage;
  String get insecure;
  String get invalidUrl;
  String get pageFailed;
  String get nothingFound;
  String get nothingFoundBody;
  String get reviewTitle;
  String foundCourses(int count);
  String get noWeeksNote;
  String get replaceAll;
  String get addToExisting;
  String get addToTimetable;

  /// 週次的簡短說法，例如「1–16 週」「1–15 週（單）」。
  String weeksSummary(List<int> weeks) {
    if (weeks.isEmpty) return allWeeks;
    if (weekStep(weeks) == 2) {
      return weeksRange(
        '${weeks.first}–${weeks.last}',
        weeks.first.isOdd ? oddWeeks : evenWeeks,
      );
    }
    return weeksRange(formatWeekRanges(weeks), null);
  }

  String weeksRange(String range, String? parity);
}

class _StringsDelegate extends LocalizationsDelegate<Strings> {
  const _StringsDelegate();

  @override
  bool isSupported(Locale locale) =>
      const {'en', 'zh'}.contains(locale.languageCode);

  @override
  Future<Strings> load(Locale locale) => SynchronousFuture(
    locale.languageCode != 'zh'
        ? const EnglishStrings()
        : locale.scriptCode == 'Hant'
        ? const TraditionalStrings()
        : const SimplifiedStrings(),
  );

  @override
  bool shouldReload(_StringsDelegate old) => false;
}

class TraditionalStrings extends Strings {
  const TraditionalStrings();

  @override
  String get appName => '課程表';
  @override
  String get done => '完成';
  @override
  String get cancel => '取消';
  @override
  String get save => '儲存';
  @override
  String get ok => '好';
  @override
  String get close => '關閉';
  @override
  String get back => '返回';
  @override
  String get today => '今天';

  @override
  String get timetableTab => '課表';
  @override
  String get monthTab => '月曆';
  @override
  String get settingsTab => '設定';

  @override
  String weekTitle(int week, {required bool isCurrent}) =>
      isCurrent ? '第 $week 週（本週）' : '第 $week 週';
  @override
  List<String> get weekdays => const ['一', '二', '三', '四', '五', '六', '日'];
  @override
  String weekdayName(int weekday) => '星期${weekdays[weekday - 1]}';
  @override
  String monthShort(int month) => '$month月';
  @override
  String fullDate(DateTime d) =>
      '${d.month}月${d.day}日 星期${weekdays[d.weekday - 1]}';
  @override
  String dayPart(DayPartKind kind) => switch (kind) {
    DayPartKind.morning => '上午',
    DayPartKind.afternoon => '下午',
    DayPartKind.evening => '晚上',
  };
  @override
  String period(int number) => '第 $number 節';
  @override
  String periodRange(int first, int last) =>
      first == last ? '第 $first 節' : '第 $first–$last 節';
  @override
  String get showPeriodTimeHint => '顯示上課時間';
  @override
  String get addCourse => '新增課程';
  @override
  String get emptyTitle => '還沒有課程';
  @override
  String get emptyBody => '自己排，或從學校的教務系統匯入。也可以直接點課表上的空格。';
  @override
  String get addManually => '手動排課';
  @override
  String get importFromSchool => '從教務系統匯入';
  @override
  String get semesterNotSet => '設定開學日期';
  @override
  String get semesterNotSetBody => '目前先把這一週當成第 1 週。';

  @override
  String monthTitle(DateTime m) => '${m.year}年${m.month}月';
  @override
  String get noCoursesToday => '這天沒有課';
  @override
  String courseCount(int count) => '$count 堂課';
  @override
  String weekLabel(int week) => '第 $week 週';

  @override
  String get newCourse => '新增課程';
  @override
  String get editCourse => '編輯課程';
  @override
  String get name => '課名';
  @override
  String get namePlaceholder => '例如：微積分';
  @override
  String get place => '教室';
  @override
  String get teacher => '老師';
  @override
  String get optional => '選填';
  @override
  String get weekday => '星期';
  @override
  String get periods => '節次';
  @override
  String get weeks => '上課週次';
  @override
  String get allWeeks => '每週';
  @override
  String get oddWeeks => '單週';
  @override
  String get evenWeeks => '雙週';
  @override
  String get color => '顏色';
  @override
  String colorName(CourseColor color) => switch (color.preset) {
    PresetColor.blue => '藍色',
    PresetColor.orange => '橙色',
    PresetColor.green => '綠色',
    PresetColor.purple => '紫色',
    PresetColor.pink => '粉紅色',
    PresetColor.teal => '青色',
    PresetColor.indigo => '靛色',
    null => customColor,
  };
  @override
  String get customColor => '自訂顏色';
  @override
  String get hue => '色相';
  @override
  String get saturation => '飽和度';
  @override
  String get brightness => '亮度';
  @override
  String get deleteCourse => '刪除課程';
  @override
  String deleteCourseConfirm(String name) => '要刪除這堂「$name」嗎？';
  @override
  String get delete => '刪除';
  @override
  String conflict(String other) => '和「$other」衝堂';
  @override
  String get conflictBody => '這兩堂課的時間重疊。';
  @override
  String get saveAnyway => '仍要儲存';

  @override
  String get semester => '學期';
  @override
  String get semesterStart => '開學日期';
  @override
  String get notSet => '未設定';
  @override
  String get semesterLength => '學期長度';
  @override
  String weekCount(int count) => '$count 週';
  @override
  String get semesterEnd => '結束日期';
  @override
  String get classTimes => '每節上課時間';
  @override
  String get appearance => '外觀';
  @override
  String get followSystem => '跟隨系統';
  @override
  String get light => '淺色';
  @override
  String get dark => '深色';
  @override
  String get courses => '課程';
  @override
  String get clearCourses => '清除所有課程';
  @override
  String get clearCoursesConfirm => '要清除所有課程嗎？這個動作無法復原。';
  @override
  String get clear => '清除';
  @override
  String get cloud => '雲端';
  @override
  String get cloudBackup => '備份到系統雲端';
  @override
  String get cloudBackupNote =>
      '開啟後，課表會隨 Android 的系統備份存到你的 Google 帳號，換手機或重裝時自動還原。'
      '手機的系統設定也要開啟備份。關閉時，課表只存在這支手機裡。';

  @override
  String get periodsPerDay => '一天幾節';
  @override
  String get autoFill => '自動推算';
  @override
  String get classLength => '每節長度';
  @override
  String get breakLength => '下課時間';
  @override
  String minutes(int count) => '$count 分鐘';
  @override
  String get applyToAll => '套用到所有節次';
  @override
  String get autoFillNote => '上午、下午、晚上各從第一節的開始時間往後排。';
  @override
  String get autoFillFailed => '排不下';
  @override
  String get autoFillFailedBody => '這樣會和下一個時段重疊，請縮短每節長度或下課時間。';
  @override
  String get invalidTime => '結束要晚於開始，也不能和前後節重疊。';
  @override
  String get addPeriod => '增加一節';
  @override
  String get removePeriod => '減少一節';

  @override
  String get importTitle => '從教務系統匯入';
  @override
  String get importSteps =>
      '1. 輸入學校教務系統的網址並打開。\n'
      '2. 在網頁上登入，打開「我的課表」。\n'
      '3. 看到課表後，按下方的「匯入這一頁」。';
  @override
  String get schoolUrl => '教務系統網址';
  @override
  String get open => '打開';
  @override
  String get importPrivacy => '你直接在學校的網頁上登入，app 不會讀取或儲存你的帳號密碼。離開這個畫面就會清除登入狀態。';
  @override
  String get importThisPage => '匯入這一頁';
  @override
  String get insecure => '這個網站沒有加密，請避免在公共 Wi-Fi 上登入。';
  @override
  String get invalidUrl => '網址不正確';
  @override
  String get pageFailed => '網頁打不開。有些教務系統只能在校園網路或 VPN 裡使用。';
  @override
  String get nothingFound => '這一頁找不到課表';
  @override
  String get nothingFoundBody => '請先打開顯示整週課表的頁面，等課表出現後再匯入。';
  @override
  String get reviewTitle => '確認課程';
  @override
  String foundCourses(int count) => '找到 $count 堂課';
  @override
  String get noWeeksNote => '有些課沒有標示週次，會先排在每一週。';
  @override
  String get replaceAll => '取代現有課表';
  @override
  String get addToExisting => '加到現有課表';
  @override
  String get addToTimetable => '加入課表';

  @override
  String weeksRange(String range, String? parity) =>
      parity == null ? '$range 週' : '$range 週（$parity）';
}

class SimplifiedStrings extends Strings {
  const SimplifiedStrings();

  @override
  String get appName => '课程表';
  @override
  String get done => '完成';
  @override
  String get cancel => '取消';
  @override
  String get save => '保存';
  @override
  String get ok => '好';
  @override
  String get close => '关闭';
  @override
  String get back => '返回';
  @override
  String get today => '今天';

  @override
  String get timetableTab => '课表';
  @override
  String get monthTab => '日历';
  @override
  String get settingsTab => '设置';

  @override
  String weekTitle(int week, {required bool isCurrent}) =>
      isCurrent ? '第 $week 周（本周）' : '第 $week 周';
  @override
  List<String> get weekdays => const ['一', '二', '三', '四', '五', '六', '日'];
  @override
  String weekdayName(int weekday) => '星期${weekdays[weekday - 1]}';
  @override
  String monthShort(int month) => '$month月';
  @override
  String fullDate(DateTime d) =>
      '${d.month}月${d.day}日 星期${weekdays[d.weekday - 1]}';
  @override
  String dayPart(DayPartKind kind) => switch (kind) {
    DayPartKind.morning => '上午',
    DayPartKind.afternoon => '下午',
    DayPartKind.evening => '晚上',
  };
  @override
  String period(int number) => '第 $number 节';
  @override
  String periodRange(int first, int last) =>
      first == last ? '第 $first 节' : '第 $first–$last 节';
  @override
  String get showPeriodTimeHint => '显示上课时间';
  @override
  String get addCourse => '添加课程';
  @override
  String get emptyTitle => '还没有课程';
  @override
  String get emptyBody => '自己排，或从学校的教务系统导入。也可以直接点课表上的空格。';
  @override
  String get addManually => '手动排课';
  @override
  String get importFromSchool => '从教务系统导入';
  @override
  String get semesterNotSet => '设置开学日期';
  @override
  String get semesterNotSetBody => '目前先把这一周当成第 1 周。';

  @override
  String monthTitle(DateTime m) => '${m.year}年${m.month}月';
  @override
  String get noCoursesToday => '这天没有课';
  @override
  String courseCount(int count) => '$count 节课';
  @override
  String weekLabel(int week) => '第 $week 周';

  @override
  String get newCourse => '添加课程';
  @override
  String get editCourse => '编辑课程';
  @override
  String get name => '课名';
  @override
  String get namePlaceholder => '例如：高等数学';
  @override
  String get place => '教室';
  @override
  String get teacher => '老师';
  @override
  String get optional => '选填';
  @override
  String get weekday => '星期';
  @override
  String get periods => '节次';
  @override
  String get weeks => '上课周次';
  @override
  String get allWeeks => '每周';
  @override
  String get oddWeeks => '单周';
  @override
  String get evenWeeks => '双周';
  @override
  String get color => '颜色';
  @override
  String colorName(CourseColor color) => switch (color.preset) {
    PresetColor.blue => '蓝色',
    PresetColor.orange => '橙色',
    PresetColor.green => '绿色',
    PresetColor.purple => '紫色',
    PresetColor.pink => '粉色',
    PresetColor.teal => '青色',
    PresetColor.indigo => '靛色',
    null => customColor,
  };
  @override
  String get customColor => '自定义颜色';
  @override
  String get hue => '色相';
  @override
  String get saturation => '饱和度';
  @override
  String get brightness => '亮度';
  @override
  String get deleteCourse => '删除课程';
  @override
  String deleteCourseConfirm(String name) => '要删除这节“$name”吗？';
  @override
  String get delete => '删除';
  @override
  String conflict(String other) => '与“$other”冲突';
  @override
  String get conflictBody => '这两节课的时间重叠。';
  @override
  String get saveAnyway => '仍要保存';

  @override
  String get semester => '学期';
  @override
  String get semesterStart => '开学日期';
  @override
  String get notSet => '未设置';
  @override
  String get semesterLength => '学期长度';
  @override
  String weekCount(int count) => '$count 周';
  @override
  String get semesterEnd => '结束日期';
  @override
  String get classTimes => '每节上课时间';
  @override
  String get appearance => '外观';
  @override
  String get followSystem => '跟随系统';
  @override
  String get light => '浅色';
  @override
  String get dark => '深色';
  @override
  String get courses => '课程';
  @override
  String get clearCourses => '清除所有课程';
  @override
  String get clearCoursesConfirm => '要清除所有课程吗？此操作无法撤销。';
  @override
  String get clear => '清除';
  @override
  String get cloud => '云端';
  @override
  String get cloudBackup => '备份到系统云端';
  @override
  String get cloudBackupNote =>
      '开启后，课表会随 Android 的系统备份存到你的 Google 账号，换手机或重装时自动还原。'
      '手机的系统设置也要开启备份。关闭时，课表只存在这部手机里。';

  @override
  String get periodsPerDay => '一天几节';
  @override
  String get autoFill => '自动推算';
  @override
  String get classLength => '每节时长';
  @override
  String get breakLength => '课间休息';
  @override
  String minutes(int count) => '$count 分钟';
  @override
  String get applyToAll => '应用到所有节次';
  @override
  String get autoFillNote => '上午、下午、晚上各从第一节的开始时间往后排。';
  @override
  String get autoFillFailed => '排不下';
  @override
  String get autoFillFailedBody => '这样会和下一个时段重叠，请缩短每节时长或课间休息。';
  @override
  String get invalidTime => '结束要晚于开始，也不能和前后节重叠。';
  @override
  String get addPeriod => '增加一节';
  @override
  String get removePeriod => '减少一节';

  @override
  String get importTitle => '从教务系统导入';
  @override
  String get importSteps =>
      '1. 输入学校教务系统的网址并打开。\n'
      '2. 在网页上登录，打开“我的课表”。\n'
      '3. 看到课表后，按下方的“导入这一页”。';
  @override
  String get schoolUrl => '教务系统网址';
  @override
  String get open => '打开';
  @override
  String get importPrivacy => '你直接在学校的网页上登录，app 不会读取或保存你的账号密码。离开这个页面就会清除登录状态。';
  @override
  String get importThisPage => '导入这一页';
  @override
  String get insecure => '这个网站没有加密，请避免在公共 Wi-Fi 上登录。';
  @override
  String get invalidUrl => '网址不正确';
  @override
  String get pageFailed => '网页打不开。有些教务系统只能在校园网或 VPN 里使用。';
  @override
  String get nothingFound => '这一页找不到课表';
  @override
  String get nothingFoundBody => '请先打开显示整周课表的页面，等课表出现后再导入。';
  @override
  String get reviewTitle => '确认课程';
  @override
  String foundCourses(int count) => '找到 $count 节课';
  @override
  String get noWeeksNote => '有些课没有标明周次，会先排在每一周。';
  @override
  String get replaceAll => '替换现有课表';
  @override
  String get addToExisting => '添加到现有课表';
  @override
  String get addToTimetable => '加入课表';

  @override
  String weeksRange(String range, String? parity) =>
      parity == null ? '$range 周' : '$range 周（$parity）';
}

class EnglishStrings extends Strings {
  const EnglishStrings();

  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July', //
    'August', 'September', 'October', 'November', 'December',
  ];

  @override
  String get appName => 'Timetable';
  @override
  String get done => 'Done';
  @override
  String get cancel => 'Cancel';
  @override
  String get save => 'Save';
  @override
  String get ok => 'OK';
  @override
  String get close => 'Close';
  @override
  String get back => 'Back';
  @override
  String get today => 'Today';

  @override
  String get timetableTab => 'Timetable';
  @override
  String get monthTab => 'Calendar';
  @override
  String get settingsTab => 'Settings';

  @override
  String weekTitle(int week, {required bool isCurrent}) =>
      isCurrent ? 'Week $week (This Week)' : 'Week $week';
  @override
  List<String> get weekdays => const [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun', //
  ];
  @override
  String weekdayName(int weekday) => weekdays[weekday - 1];
  @override
  String monthShort(int month) => _months[month - 1].substring(0, 3);
  @override
  String fullDate(DateTime d) =>
      '${weekdays[d.weekday - 1]}, ${monthShort(d.month)} ${d.day}';
  @override
  String dayPart(DayPartKind kind) => switch (kind) {
    DayPartKind.morning => 'Morning',
    DayPartKind.afternoon => 'Afternoon',
    DayPartKind.evening => 'Evening',
  };
  @override
  String period(int number) => 'Period $number';
  @override
  String periodRange(int first, int last) =>
      first == last ? 'Period $first' : 'Periods $first–$last';
  @override
  String get showPeriodTimeHint => 'Show class time';
  @override
  String get addCourse => 'Add Course';
  @override
  String get emptyTitle => 'No Courses Yet';
  @override
  String get emptyBody =>
      'Add them yourself or import them from your school’s website. You can '
      'also tap an empty slot in the timetable.';
  @override
  String get addManually => 'Add Manually';
  @override
  String get importFromSchool => 'Import from School';
  @override
  String get semesterNotSet => 'Set Semester Start';
  @override
  String get semesterNotSetBody => 'This week is counted as Week 1 for now.';

  @override
  String monthTitle(DateTime m) => '${_months[m.month - 1]} ${m.year}';
  @override
  String get noCoursesToday => 'No classes on this day';
  @override
  String courseCount(int count) => count == 1 ? '1 class' : '$count classes';
  @override
  String weekLabel(int week) => 'Week $week';

  @override
  String get newCourse => 'New Course';
  @override
  String get editCourse => 'Edit Course';
  @override
  String get name => 'Name';
  @override
  String get namePlaceholder => 'Calculus';
  @override
  String get place => 'Room';
  @override
  String get teacher => 'Teacher';
  @override
  String get optional => 'Optional';
  @override
  String get weekday => 'Day';
  @override
  String get periods => 'Periods';
  @override
  String get weeks => 'Weeks';
  @override
  String get allWeeks => 'Every Week';
  @override
  String get oddWeeks => 'Odd';
  @override
  String get evenWeeks => 'Even';
  @override
  String get color => 'Color';
  @override
  String colorName(CourseColor color) => switch (color.preset) {
    PresetColor.blue => 'Blue',
    PresetColor.orange => 'Orange',
    PresetColor.green => 'Green',
    PresetColor.purple => 'Purple',
    PresetColor.pink => 'Pink',
    PresetColor.teal => 'Teal',
    PresetColor.indigo => 'Indigo',
    null => customColor,
  };
  @override
  String get customColor => 'Custom Color';
  @override
  String get hue => 'Hue';
  @override
  String get saturation => 'Saturation';
  @override
  String get brightness => 'Brightness';
  @override
  String get deleteCourse => 'Delete Course';
  @override
  String deleteCourseConfirm(String name) => 'Delete this “$name” class?';
  @override
  String get delete => 'Delete';
  @override
  String conflict(String other) => 'Conflicts with “$other”';
  @override
  String get conflictBody => 'These two classes overlap.';
  @override
  String get saveAnyway => 'Save Anyway';

  @override
  String get semester => 'Semester';
  @override
  String get semesterStart => 'Start Date';
  @override
  String get notSet => 'Not Set';
  @override
  String get semesterLength => 'Length';
  @override
  String weekCount(int count) => count == 1 ? '1 week' : '$count weeks';
  @override
  String get semesterEnd => 'End Date';
  @override
  String get classTimes => 'Class Times';
  @override
  String get appearance => 'Appearance';
  @override
  String get followSystem => 'Use System Setting';
  @override
  String get light => 'Light';
  @override
  String get dark => 'Dark';
  @override
  String get courses => 'Courses';
  @override
  String get clearCourses => 'Remove All Courses';
  @override
  String get clearCoursesConfirm =>
      'Remove all courses? You can’t undo this action.';
  @override
  String get clear => 'Remove';
  @override
  String get cloud => 'Cloud';
  @override
  String get cloudBackup => 'Back Up to System Cloud';
  @override
  String get cloudBackupNote =>
      'When on, Android’s system backup saves your timetable to your Google '
      'Account and restores it on a new phone. Backup must also be on in the '
      'phone’s settings. When off, it stays on this phone only.';

  @override
  String get periodsPerDay => 'Periods per Day';
  @override
  String get autoFill => 'Fill In Automatically';
  @override
  String get classLength => 'Class Length';
  @override
  String get breakLength => 'Break';
  @override
  String minutes(int count) => '$count min';
  @override
  String get applyToAll => 'Apply to All Periods';
  @override
  String get autoFillNote =>
      'Morning, afternoon, and evening each start from their first period.';
  @override
  String get autoFillFailed => 'Doesn’t Fit';
  @override
  String get autoFillFailedBody =>
      'This would overlap the next part of the day. Choose a shorter class '
      'length or break.';
  @override
  String get invalidTime =>
      'The end must be after the start and can’t overlap other periods.';
  @override
  String get addPeriod => 'Add a period';
  @override
  String get removePeriod => 'Remove a period';

  @override
  String get importTitle => 'Import from School';
  @override
  String get importSteps =>
      '1. Enter your school system’s address and open it.\n'
      '2. Sign in on the page and open your timetable.\n'
      '3. When you see it, tap Import This Page below.';
  @override
  String get schoolUrl => 'School website address';
  @override
  String get open => 'Open';
  @override
  String get importPrivacy =>
      'You sign in on your school’s own page. This app never reads or stores '
      'your password, and it signs you out when you leave this screen.';
  @override
  String get importThisPage => 'Import This Page';
  @override
  String get insecure =>
      'This site isn’t encrypted. Avoid signing in on public Wi-Fi.';
  @override
  String get invalidUrl => 'Invalid Address';
  @override
  String get pageFailed =>
      'The page can’t be opened. Some school systems only work on the campus '
      'network or VPN.';
  @override
  String get nothingFound => 'No Timetable on This Page';
  @override
  String get nothingFoundBody =>
      'Open the page that shows your whole week, wait for it to load, then '
      'import it.';
  @override
  String get reviewTitle => 'Review Courses';
  @override
  String foundCourses(int count) =>
      count == 1 ? '1 class found' : '$count classes found';
  @override
  String get noWeeksNote =>
      'Some classes don’t list their weeks. They’ll be added to every week.';
  @override
  String get replaceAll => 'Replace Current Timetable';
  @override
  String get addToExisting => 'Add to Current Timetable';
  @override
  String get addToTimetable => 'Add to Timetable';

  @override
  String weeksRange(String range, String? parity) =>
      parity == null ? 'Weeks $range' : 'Weeks $range ($parity)';
}
