import 'dart:math' as math;

import 'package:html/dom.dart';
import 'package:html/parser.dart' as html;

import '../model/weeks.dart';

/// 從網頁讀出來的一個上課時段。
class ParsedCourse {
  const ParsedCourse({
    required this.name,
    this.place = '',
    this.teacher = '',
    required this.weekday,
    required this.firstPeriod,
    required this.lastPeriod,
    this.weeks = const [],
  });

  final String name;
  final String place;
  final String teacher;
  final int weekday;
  final int firstPeriod;
  final int lastPeriod;

  /// 網頁沒寫週次時是空的。
  final List<int> weeks;

  ParsedCourse _until(int last) => ParsedCourse(
    name: name,
    place: place,
    teacher: teacher,
    weekday: weekday,
    firstPeriod: firstPeriod,
    lastPeriod: last,
    weeks: weeks,
  );

  /// 除了節次以外都一樣。
  bool _sameClass(ParsedCourse o) =>
      name == o.name &&
      place == o.place &&
      teacher == o.teacher &&
      weekday == o.weekday &&
      weeks.join(',') == o.weeks.join(',');

  @override
  String toString() =>
      '$name|$place|$teacher|$weekday|$firstPeriod-$lastPeriod|'
      '${formatWeekRanges(weeks)}';
}

/// 從教務系統的網頁找出課表。[pages] 是網頁本身和裡面每個框架的 HTML。
///
/// 依序嘗試正方新版、強智、正方舊版，最後才把它當成一般的課表表格。
List<ParsedCourse> parseTimetable(List<String> pages) {
  final documents = [for (final page in pages) html.parse(page)];
  for (final parse in [
    _parseZhengfangGrid,
    _parseZhengfangList,
    _parseQiangzhi,
    _parseZhengfangClassic,
    _parseGenericTable,
  ]) {
    final found = [for (final d in documents) ...parse(d)];
    if (found.isNotEmpty) return _tidy(found);
  }
  return const [];
}

/// 去掉重複的課，並把上下相連的同一門課合併。
List<ParsedCourse> _tidy(List<ParsedCourse> found) {
  final sorted = [...found]
    ..sort((a, b) {
      final day = a.weekday.compareTo(b.weekday);
      return day != 0 ? day : a.firstPeriod.compareTo(b.firstPeriod);
    });
  final result = <ParsedCourse>[];
  for (final c in sorted) {
    final i = result.indexWhere(
      (r) => r._sameClass(c) && c.firstPeriod <= r.lastPeriod + 1,
    );
    if (i < 0) {
      result.add(c);
    } else {
      result[i] = result[i]._until(
        math.max(result[i].lastPeriod, c.lastPeriod),
      );
    }
  }
  return result;
}

// ---------------------------------------------------------------- 共用工具

const _blockTags = {'p', 'div', 'li', 'tr', 'ul', 'table'};

/// 取出文字並保留換行。空白行也會保留，用來分隔同一格裡的不同課程。
List<String> _lines(Node node) {
  final buffer = StringBuffer();
  void visit(Node n) {
    if (n is Text) {
      buffer.write(n.text.replaceAll(RegExp(r'[\s\u00a0]+'), ' '));
    } else if (n is Element) {
      if (n.localName == 'script' || n.localName == 'style') return;
      if (n.localName == 'br') {
        buffer.write('\n');
        return;
      }
      final block = _blockTags.contains(n.localName);
      if (block) buffer.write('\n');
      n.nodes.forEach(visit);
      if (block) buffer.write('\n');
    } else {
      n.nodes.forEach(visit);
    }
  }

  visit(node);
  return [for (final l in buffer.toString().split('\n')) l.trim()];
}

List<String> _filledLines(Node node) => [
  for (final l in _lines(node))
    if (l.isNotEmpty) l,
];

String _text(Element? e) =>
    e == null ? '' : e.text.replaceAll(RegExp(r'[\s\u00a0]+'), ' ').trim();

/// 課名後面的 ★、○、● 是正方用來標示課程類型的記號。
String _cleanName(String name) =>
    name.replaceAll(RegExp(r'[★☆○●◆◇▲△※*]+\s*$'), '').trim();

final _weekText = RegExp(
  r'\d[\d\s,，、\-–~～至]*'
  r'(?:[(（]?[单單双雙][)）]?)?'
  r'\s*[(（]?[周週][)）]?'
  r'(?:\s*[|(（]?\s*[单單双雙][周週]?\s*[)）]?)?',
);

List<int> _weeksIn(String text) =>
    parseWeeks(_weekText.allMatches(text).map((m) => m[0]).join(','));

final _periodText = RegExp(r'(\d{1,2})(?:\s*[-–~～,，、至]\s*(\d{1,2}))*\s*[节節]');

/// 找出 `1-2节`、`01-02-03节`、`第1,2节` 這類寫法。
(int, int)? _periodsIn(String text) {
  final match = _periodText.firstMatch(text);
  if (match == null) return null;
  return _span(match[0]!);
}

(int, int)? _span(String digits) {
  final numbers = [
    for (final m in RegExp(r'\d+').allMatches(digits)) int.parse(m[0]!),
  ];
  if (numbers.isEmpty) return null;
  final first = numbers.reduce(math.min);
  final last = numbers.reduce(math.max);
  return first >= 1 && last <= 20 ? (first, last) : null;
}

const _chineseDigits = {
  '十一': 11, '十二': 12, '十三': 13, '十四': 14, //
  '一': 1, '二': 2, '三': 3, '四': 4, '五': 5, //
  '六': 6, '七': 7, '八': 8, '九': 9, '十': 10,
};
final _chineseDigit = RegExp('十[一二三四]|[一二三四五六七八九十]');

/// 讀出每一列左邊標的節次，例如 `第1节`、`第一二节`、`3-4`、`0102`。
(int, int)? _periodsOfLabel(String label) {
  final text = label.replaceAll(RegExp(r'\d{1,2}\s*[:：]\s*\d{2}'), ' ');
  final packed = RegExp(r'(?<!\d)((?:0\d|1[0-6]){2,})(?!\d)').firstMatch(text);
  if (packed != null) {
    final pairs = RegExp(r'\d{2}').allMatches(packed[1]!);
    return _span([for (final p in pairs) p[0]].join(' '));
  }
  final digits = _span(text);
  if (digits != null) return digits;
  final chinese = [
    for (final m in _chineseDigit.allMatches(text)) _chineseDigits[m[0]]!,
  ];
  if (chinese.isEmpty) return null;
  return (chinese.reduce(math.min), chinese.reduce(math.max));
}

// ---------------------------------------------------------- 正方新版（格子）

/// 每格的 id 是「星期-節次」，每門課放在 `.timetable_con` 裡。
Iterable<ParsedCourse> _parseZhengfangGrid(Document document) sync* {
  final cellId = RegExp(r'^([1-7])-(\d{1,2})$');
  for (final cell in document.querySelectorAll('td[id]')) {
    final match = cellId.firstMatch(cell.id);
    if (match == null) continue;
    for (final box in cell.querySelectorAll('.timetable_con')) {
      final course = _zhengfangBox(
        box,
        weekday: int.parse(match[1]!),
        fallback: (
          int.parse(match[2]!),
          int.parse(match[2]!) +
              (int.tryParse(cell.attributes['rowspan'] ?? '') ?? 1) -
              1,
        ),
      );
      if (course != null) yield course;
    }
  }
}

// ---------------------------------------------------------- 正方新版（列表）

/// 每天是一個 `tbody#xq_星期`，節次寫在 `.festival` 裡。
Iterable<ParsedCourse> _parseZhengfangList(Document document) sync* {
  for (final body in document.querySelectorAll('tbody[id^="xq_"]')) {
    final weekday = int.tryParse(body.id.substring(3));
    if (weekday == null || weekday < 1 || weekday > 7) continue;
    (int, int)? periods;
    for (final row in body.querySelectorAll('tr')) {
      final label = row.querySelector('.festival');
      if (label != null) periods = _span(_text(label)) ?? periods;
      if (periods == null) continue;
      for (final box in row.querySelectorAll('.timetable_con')) {
        final course = _zhengfangBox(box, weekday: weekday, fallback: periods);
        if (course != null) yield course;
      }
    }
  }
}

ParsedCourse? _zhengfangBox(
  Element box, {
  required int weekday,
  required (int, int) fallback,
}) {
  final name = _cleanName(_text(box.querySelector('.title')));
  if (name.isEmpty) return null;
  var place = '';
  var teacher = '';
  final text = StringBuffer();
  for (final p in box.querySelectorAll('p')) {
    final line = _text(p);
    text.writeln(line);
    final hint = [
      for (final e in p.querySelectorAll('[title]')) e.attributes['title'],
    ].join();
    final value = line.replaceFirst(RegExp(r'^[^:：]{1,6}[:：]\s*'), '');
    if (hint.contains('地点') || hint.contains('地點')) {
      place = value;
    } else if (hint.contains('教师') || hint.contains('教師')) {
      teacher = value;
    }
  }
  final all = text.toString();
  if (place.isEmpty) place = _labelled(all, '(?:上课)?地点|场地|教室');
  if (teacher.isEmpty) teacher = _labelled(all, '教师|老师');
  final (first, last) = _periodsIn(all) ?? fallback;
  return ParsedCourse(
    name: name,
    place: place,
    teacher: teacher,
    weekday: weekday,
    firstPeriod: first,
    lastPeriod: last,
    weeks: _weeksIn(all),
  );
}

/// 從 `教师：王五 教室：A101` 這種寫法取出其中一項。
String _labelled(String text, String label) =>
    RegExp('(?:$label)\\s*[:：]\\s*([^\\s:：]+)').firstMatch(text)?[1] ?? '';

// -------------------------------------------------------------------- 強智

/// 每格是 `div.kbcontent`，同一格的多門課用一長串減號隔開。
Iterable<ParsedCourse> _parseQiangzhi(Document document) sync* {
  final selector = document.querySelector('.kbcontent') != null
      ? '.kbcontent'
      : '.kbcontent1';
  for (final box in document.querySelectorAll(selector)) {
    Element? cell = box.parent;
    while (cell != null && cell.localName != 'td') {
      cell = cell.parent;
    }
    final row = cell?.parent;
    if (cell == null || row == null) continue;
    final cells = row.children;
    final weekday = cells.indexOf(cell) - (cells.length - 7) + 1;
    if (weekday < 1 || weekday > 7) continue;
    final rowPeriods = _periodsOfLabel(
      cells.length > 7 ? _text(cells.first) : '',
    );

    for (final part in box.innerHtml.split(RegExp('-{5,}'))) {
      final fragment = html.parseFragment(part);
      String titled(String words) => [
        for (final e in fragment.querySelectorAll('[title]'))
          if (RegExp(words).hasMatch(e.attributes['title']!)) _text(e),
      ].join(' ').trim();

      final lines = _filledLines(fragment);
      if (lines.isEmpty) continue;
      final time = titled('周次|節次|节次|週次');
      final source = time.isEmpty ? lines.join(' ') : time;
      final bracket = RegExp(r'\[([\d\s\-,，]+)[节節]?\]').firstMatch(source);
      final periods =
          (bracket == null ? _periodsIn(source) : _span(bracket[1]!)) ??
          rowPeriods;
      if (periods == null) continue;
      yield ParsedCourse(
        name: _cleanName(lines.first),
        place: titled('教室|地点|地點'),
        teacher: titled('老师|老師|教师|教師'),
        weekday: weekday,
        firstPeriod: periods.$1,
        lastPeriod: periods.$2,
        weeks: _weeksIn(source.split('[').first),
      );
    }
  }
}

// ---------------------------------------------------------------- 正方舊版

const _weekdayOfChar = {
  '一': 1, '二': 2, '三': 3, '四': 4, '五': 5, '六': 6, '日': 7, '天': 7, //
};

/// 每格直接寫成 `周一第1,2节{第1-16周|单周}`，下面依序是老師和教室。
Iterable<ParsedCourse> _parseZhengfangClassic(Document document) sync* {
  final time = RegExp(r'周([一二三四五六日天])第([\d,，]+)节\s*\{([^}]*)\}');
  for (final cell in document.querySelectorAll('td')) {
    if (cell.querySelector('td') != null) continue;
    for (final group in _groups(_lines(cell))) {
      final i = group.indexWhere(time.hasMatch);
      if (i < 1) continue;
      final match = time.firstMatch(group[i])!;
      final periods = _span(match[2]!);
      if (periods == null) continue;
      yield ParsedCourse(
        name: _cleanName(group.first),
        teacher: i + 1 < group.length ? group[i + 1] : '',
        place: i + 2 < group.length ? group[i + 2] : '',
        weekday: _weekdayOfChar[match[1]]!,
        firstPeriod: periods.$1,
        lastPeriod: periods.$2,
        weeks: _weeksIn(match[3]!),
      );
    }
  }
}

/// 用空白行把文字分組。
List<List<String>> _groups(List<String> lines) {
  final groups = <List<String>>[[]];
  for (final line in lines) {
    if (line.isNotEmpty) {
      groups.last.add(line);
    } else if (groups.last.isNotEmpty) {
      groups.add([]);
    }
  }
  return [
    for (final g in groups)
      if (g.isNotEmpty) g,
  ];
}

// ---------------------------------------------------------------- 一般表格

final _weekdayHeader = RegExp(
  r'^(?:星期|周|週|禮拜|礼拜)?\s*([一二三四五六日天])(?![\u4e00-\u9fff])'
  r'|^(mon|tue|wed|thu|fri|sat|sun)',
  caseSensitive: false,
);
const _englishDays = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

int? _weekdayOf(String header) {
  final match = _weekdayHeader.firstMatch(header);
  if (match == null) return null;
  return match[1] != null
      ? _weekdayOfChar[match[1]]
      : _englishDays.indexOf(match[2]!.toLowerCase()) + 1;
}

/// 橫排是星期、直排是節次的表格，每格第一行當成課名。
Iterable<ParsedCourse> _parseGenericTable(Document document) sync* {
  for (final table in document.querySelectorAll('table')) {
    final grid = _expand(table);
    final header = grid.indexWhere(
      (row) => {for (final c in row) ?_weekdayOf(_text(c))}.length >= 5,
    );
    if (header < 0) continue;
    final weekdays = [for (final c in grid[header]) _weekdayOf(_text(c))];
    final firstDay = weekdays.indexWhere((d) => d != null);

    final seen = <Element>{};
    for (var y = header + 1; y < grid.length; y++) {
      for (var x = firstDay; x < grid[y].length; x++) {
        final cell = grid[y][x];
        final weekday = x < weekdays.length ? weekdays[x] : null;
        if (cell == null || weekday == null || !seen.add(cell)) continue;
        // 一格可能跨好幾列，從第一列和最後一列的標示算出節次。
        var bottom = y;
        while (bottom + 1 < grid.length &&
            x < grid[bottom + 1].length &&
            identical(grid[bottom + 1][x], cell)) {
          bottom++;
        }
        final top = _rowPeriods(grid[y], firstDay);
        final end = _rowPeriods(grid[bottom], firstDay);
        final rowSpan = top == null ? null : (top.$1, (end ?? top).$2);
        yield* _genericCell(cell, weekday, rowSpan);
      }
    }
  }
}

(int, int)? _rowPeriods(List<Element?> row, int labels) {
  // 最靠近課表的那一欄最可能是節次，更左邊常是「上午、下午」。
  for (var x = math.min(labels, row.length) - 1; x >= 0; x--) {
    final periods = _periodsOfLabel(_text(row[x]));
    if (periods != null) return periods;
  }
  return null;
}

Iterable<ParsedCourse> _genericCell(
  Element cell,
  int weekday,
  (int, int)? rowPeriods,
) sync* {
  final lines = _lines(cell);
  var groups = _groups(lines);
  // 每一組都有自己的週次，才是同一格裡的不同課程。
  if (!groups.every((g) => g.length > 1 && _weeksIn(g.join(' ')).isNotEmpty)) {
    groups = [groups.expand((g) => g).toList()];
  }
  for (final group in groups) {
    if (group.isEmpty) continue;
    final text = group.join('\n');
    final periods = _periodsIn(text) ?? rowPeriods;
    final name = _cleanName(group.first);
    if (periods == null || name.isEmpty || _periodsIn(name) != null) continue;
    var place = _labelled(text, '(?:上[课課])?地[点點]|教室');
    var teacher = _labelled(text, '(?:授[课課])?教[师師]|老[师師]');
    for (final line in group.skip(1)) {
      if (_weekText.hasMatch(line) || _periodText.hasMatch(line)) continue;
      if (line.contains(RegExp('[:：]'))) continue;
      final looksLikePlace = RegExp(r'\d{2,}|[楼樓室馆館场場]|机房|機房|教[一二三四五六七八九十]')
          .hasMatch(line);
      if (looksLikePlace && place.isEmpty) {
        place = line;
      } else if (!looksLikePlace && teacher.isEmpty && line.length <= 20) {
        teacher = line;
      }
    }
    yield ParsedCourse(
      name: name,
      place: place,
      teacher: teacher,
      weekday: weekday,
      firstPeriod: periods.$1,
      lastPeriod: periods.$2,
      weeks: _weeksIn(text),
    );
  }
}

/// 把 rowspan 和 colspan 展開，讓每格都落在正確的列和欄。
List<List<Element?>> _expand(Element table) {
  final rows = [
    for (final row in table.querySelectorAll('tr'))
      if (_owner(row) == table) row,
  ];
  final grid = [for (final _ in rows) <Element?>[]];
  int span(Element e, String name) =>
      (int.tryParse(e.attributes[name] ?? '') ?? 1).clamp(1, 50);

  for (var y = 0; y < rows.length; y++) {
    var x = 0;
    for (final cell in rows[y].children) {
      while (x < grid[y].length && grid[y][x] != null) {
        x++;
      }
      for (
        var dy = 0;
        dy < span(cell, 'rowspan') && y + dy < rows.length;
        dy++
      ) {
        for (var dx = 0; dx < span(cell, 'colspan'); dx++) {
          final row = grid[y + dy];
          while (row.length <= x + dx) {
            row.add(null);
          }
          row[x + dx] = cell;
        }
      }
    }
  }
  return grid;
}

Element? _owner(Element row) {
  Element? e = row.parent;
  while (e != null && e.localName != 'table') {
    e = e.parent;
  }
  return e;
}
