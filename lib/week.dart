/// 一週從星期一開始。
const weekdayNames = ['一', '二', '三', '四', '五', '六', '日'];

/// 回傳 [date] 所在那一週的七天，從星期一到星期日。
List<DateTime> weekOf(DateTime date) {
  // 用「日」來加減，而不是加減 24 小時，遇到夏令時間才不會算錯。
  final monday = date.day - (date.weekday - DateTime.monday);
  return [
    for (var i = 0; i < 7; i++) DateTime(date.year, date.month, monday + i),
  ];
}
