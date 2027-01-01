/// 一學期最多幾週。
const maxWeeks = 30;

final _range = RegExp(r'(\d+)(?:\s*[-–—~～至]\s*(\d+))?');
final _odd = RegExp('[单單]');
final _even = RegExp('[双雙]');

/// 讀懂教務系統常見的週次寫法，例如 `1-16周`、`1-15周(单)`、`1,3,5-9周`。
///
/// 看不懂時回傳空的清單。
List<int> parseWeeks(String text) {
  final weeks = <int>{};
  for (final piece in text.split(RegExp('[,，、;；]'))) {
    final odd = _odd.hasMatch(piece);
    final even = _even.hasMatch(piece);
    for (final match in _range.allMatches(piece)) {
      final from = int.parse(match[1]!);
      final to = int.parse(match[2] ?? match[1]!);
      for (var w = from; w <= to && w <= maxWeeks; w++) {
        if (w < 1 || (odd && w.isEven) || (even && w.isOdd)) continue;
        weeks.add(w);
      }
    }
  }
  return weeks.toList()..sort();
}

/// 每隔幾週上一次課。1 是每週，2 是單週或雙週，null 是不規則。
int? weekStep(List<int> weeks) {
  if (weeks.length < 2) return weeks.isEmpty ? null : 1;
  final step = weeks[1] - weeks[0];
  if (step > 2) return null;
  for (var i = 1; i < weeks.length; i++) {
    if (weeks[i] - weeks[i - 1] != step) return null;
  }
  return step;
}

/// 把週次寫成簡短的範圍，例如 `1–8, 10–16`。
String formatWeekRanges(List<int> weeks) {
  final parts = <String>[];
  for (var i = 0; i < weeks.length; i++) {
    final from = weeks[i];
    while (i + 1 < weeks.length && weeks[i + 1] == weeks[i] + 1) {
      i++;
    }
    parts.add(from == weeks[i] ? '$from' : '$from–${weeks[i]}');
  }
  return parts.join(', ');
}
