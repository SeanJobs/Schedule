import 'dart:math' as math;

/// 一天最多幾節。
const maxPeriods = 16;
const _minutesPerDay = 24 * 60;

/// 一節課的起訖時間，單位是從午夜起算的分鐘。
class Period {
  const Period(this.start, this.end);

  final int start;
  final int end;

  int get minutes => end - start;

  String get startText => formatTime(start);
  String get endText => formatTime(end);

  @override
  bool operator ==(Object other) =>
      other is Period && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => '$startText-$endText';
}

String formatTime(int minutes) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(minutes ~/ 60)}:${two(minutes % 60)}';
}

/// 預設的節次時間，可以在設定裡修改。
const defaultPeriods = [
  Period(8 * 60, 8 * 60 + 45),
  Period(8 * 60 + 55, 9 * 60 + 40),
  Period(10 * 60, 10 * 60 + 45),
  Period(10 * 60 + 55, 11 * 60 + 40),
  Period(14 * 60, 14 * 60 + 45),
  Period(14 * 60 + 55, 15 * 60 + 40),
  Period(16 * 60, 16 * 60 + 45),
  Period(16 * 60 + 55, 17 * 60 + 40),
  Period(19 * 60, 19 * 60 + 45),
  Period(19 * 60 + 55, 20 * 60 + 40),
  Period(20 * 60 + 50, 21 * 60 + 35),
  Period(21 * 60 + 45, 22 * 60 + 30),
];

enum DayPartKind { morning, afternoon, evening }

/// 一天裡的一段，例如上午的第 1 到 4 節。
class DayPart {
  const DayPart(this.kind, this.firstPeriod, this.lastPeriod);

  final DayPartKind kind;
  final int firstPeriod;
  final int lastPeriod;

  int get length => lastPeriod - firstPeriod + 1;
}

DayPartKind _kindOf(Period p) => p.start < 12 * 60
    ? DayPartKind.morning
    : p.start < 18 * 60
    ? DayPartKind.afternoon
    : DayPartKind.evening;

/// 依上課時間把節次分成上午、下午、晚上。
List<DayPart> dayPartsOf(List<Period> periods) {
  final parts = <DayPart>[];
  for (var i = 0; i < periods.length; i++) {
    final kind = _kindOf(periods[i]);
    if (parts.isNotEmpty && parts.last.kind == kind) {
      parts.last = DayPart(kind, parts.last.firstPeriod, i + 1);
    } else {
      parts.add(DayPart(kind, i + 1, i + 1));
    }
  }
  return parts;
}

/// 保留上午、下午、晚上各自第一節的開始時間，其餘依課長和休息時間推算。
///
/// 排不下（會撞到下一段或超過午夜）時回傳 null。
List<Period>? autoFillPeriods(
  List<Period> periods, {
  required int classMinutes,
  required int breakMinutes,
}) {
  final result = <Period>[];
  for (final part in dayPartsOf(periods)) {
    var start = periods[part.firstPeriod - 1].start;
    for (var i = 0; i < part.length; i++) {
      result.add(Period(start, start + classMinutes));
      start += classMinutes + breakMinutes;
    }
  }
  return periodsAreValid(result) ? result : null;
}

/// 每節都要先開始再結束，而且不能和前一節重疊。
bool periodsAreValid(List<Period> periods) {
  var previousEnd = 0;
  for (final p in periods) {
    if (p.start < previousEnd || p.end <= p.start || p.end >= _minutesPerDay) {
      return false;
    }
    previousEnd = p.end;
  }
  return periods.isNotEmpty;
}

/// 增加或減少節數。新的節次接在最後一節後面，排不下就停止增加。
List<Period> resizePeriods(List<Period> periods, int count) {
  final target = count.clamp(1, maxPeriods);
  final result = periods.take(target).toList();
  while (result.length < target) {
    final last = result.last;
    final start = last.end + 10;
    final end = math.min(start + last.minutes, _minutesPerDay - 1);
    if (end - start < 5) break;
    result.add(Period(start, end));
  }
  return result;
}
