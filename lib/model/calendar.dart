/// 只留下日期，去掉時間。
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// 加減天數。用「日」來算而不是 24 小時，遇到夏令時間才不會算錯。
DateTime addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

/// 所在那一週的星期一。
DateTime mondayOf(DateTime d) => addDays(d, DateTime.monday - d.weekday);

/// 從 [from] 到 [to] 相差幾天。
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// [date] 是學期的第幾週。開學那一週是第 1 週，開學前會是 0 或負數。
int weekNumber(DateTime semesterStart, DateTime date) =>
    daysBetween(mondayOf(semesterStart), mondayOf(date)) ~/ 7 + 1;
