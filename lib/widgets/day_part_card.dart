import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/strings.dart';
import '../model/course.dart';
import '../model/periods.dart';
import 'layout.dart';
import 'palette.dart';
import 'period_bubble.dart';

const _rowHeight = 52.0;

final _fourHan = RegExp(r'^\p{Script=Han}{4}$', unicode: true);

/// 讓四個字的名稱兩字一組換行，例如「線性／代數」而不是「線性代／數」。
///
/// 做法是在每組的兩個字之間放看不見的「不換行」字元 U+2060。
String keepPairs(String text) {
  if (!_fourHan.hasMatch(text)) return text;
  const joiner = '\u2060';
  return '${text[0]}$joiner${text[1]}${text[2]}$joiner${text[3]}';
}

/// 上午、下午或晚上的課表，是一張獨立的圓角卡片。
class DayPartCard extends StatelessWidget {
  const DayPartCard({
    super.key,
    required this.part,
    required this.periods,
    required this.courses,
    required this.todayWeekday,
    required this.onCourseTap,
    required this.onEmptyTap,
  });

  final DayPart part;
  final List<Period> periods;

  /// 這一週要上的課。
  final List<Course> courses;

  /// 今天是星期幾；今天不在這一週時是 null。
  final int? todayWeekday;
  final ValueChanged<Course> onCourseTap;
  final void Function(int weekday, int period) onEmptyTap;

  @override
  Widget build(BuildContext context) {
    final secondary = Palette.secondaryLabel.resolveFrom(context);
    final separator = Palette.separator.resolveFrom(context);
    // 字放大時格子跟著變高，課名才放得下。
    final scale = math.max(
      1.0,
      MediaQuery.textScalerOf(context).scale(100) / 100,
    );
    final rowHeight = _rowHeight * scale;
    final today = todayWeekday;
    final visible = [
      for (final c in courses)
        if (c.firstPeriod <= part.lastPeriod &&
            c.lastPeriod >= part.firstPeriod)
          c,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
          child: Semantics(
            header: true,
            child: Text(
              Strings.of(context).dayPart(part.kind),
              style: TextStyle(
                fontSize: 13,
                height: 18 / 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 0,
                color: secondary,
              ),
            ),
          ),
        ),
        ClipRSuperellipse(
          borderRadius: const BorderRadius.all(Radius.circular(cardRadius)),
          child: ColoredBox(
            color: Palette.card.resolveFrom(context),
            child: SizedBox(
              height: rowHeight * part.length,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final dayWidth =
                      (constraints.maxWidth - periodColumnWidth) / 7;
                  double left(int weekday) =>
                      periodColumnWidth + dayWidth * (weekday - 1);
                  return Stack(
                    children: [
                      if (today != null)
                        Positioned(
                          left: left(today),
                          width: dayWidth,
                          top: 0,
                          bottom: 0,
                          child: ColoredBox(
                            color: Palette.todayColumn.resolveFrom(context),
                          ),
                        ),
                      for (var i = 1; i < part.length; i++)
                        Positioned(
                          left: periodColumnWidth,
                          right: 0,
                          top: rowHeight * i,
                          height: 0.5,
                          child: ColoredBox(color: separator),
                        ),
                      // 點空格就在那個時段新增課程。螢幕閱讀器改用右上角的按鈕。
                      Positioned(
                        left: periodColumnWidth,
                        right: 0,
                        top: 0,
                        bottom: 0,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          excludeFromSemantics: true,
                          onTapUp: (details) => onEmptyTap(
                            (details.localPosition.dx ~/ dayWidth + 1).clamp(
                              1,
                              7,
                            ),
                            (part.firstPeriod +
                                    details.localPosition.dy ~/ rowHeight)
                                .clamp(part.firstPeriod, part.lastPeriod),
                          ),
                        ),
                      ),
                      for (var i = 0; i < part.length; i++)
                        Positioned(
                          left: 0,
                          width: periodColumnWidth,
                          top: rowHeight * i,
                          height: rowHeight,
                          child: _PeriodNumber(
                            number: part.firstPeriod + i,
                            period: periods[part.firstPeriod + i - 1],
                          ),
                        ),
                      for (var weekday = 1; weekday <= 7; weekday++)
                        for (final MapEntry(key: course, value: (lane, count))
                            in assignLanes(
                              visible.where((c) => c.weekday == weekday),
                            ).entries)
                          _positioned(
                            course,
                            left(weekday) + dayWidth / count * lane,
                            dayWidth / count,
                            rowHeight,
                          ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 跨越兩段的課，只畫出落在這一段裡的部分。
  Widget _positioned(
    Course course,
    double left,
    double width,
    double rowHeight,
  ) {
    final first = math.max(course.firstPeriod, part.firstPeriod);
    final last = math.min(course.lastPeriod, part.lastPeriod);
    return Positioned(
      left: left,
      width: width,
      top: rowHeight * (first - part.firstPeriod),
      height: rowHeight * (last - first + 1),
      child: _CourseBlock(
        course: course,
        showPlace: last > first,
        onTap: () => onCourseTap(course),
      ),
    );
  }
}

/// 左邊灰色的節數，長按會顯示那一節的時間。
class _PeriodNumber extends StatelessWidget {
  const _PeriodNumber({required this.number, required this.period});

  final int number;
  final Period period;

  void _show(BuildContext context) {
    HapticFeedback.mediumImpact();
    final box = context.findRenderObject()! as RenderBox;
    showPeriodBubble(
      context,
      anchor: box.localToGlobal(Offset.zero) & box.size,
      number: number,
      period: period,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    return Semantics(
      container: true,
      label:
          '${strings.period(number)}, '
          '${period.startText} – ${period.endText}',
      onLongPressHint: strings.showPeriodTimeHint,
      onLongPress: () => _show(context),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPress: () => _show(context),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$number',
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 0,
                color: Palette.secondaryLabel.resolveFrom(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CourseBlock extends StatelessWidget {
  const _CourseBlock({
    required this.course,
    required this.showPlace,
    required this.onTap,
  });

  final Course course;

  /// 只有一節的課放不下教室，不過螢幕閱讀器還是會唸出來。
  final bool showPlace;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    return Semantics(
      container: true,
      button: true,
      label: [
        strings.weekdayName(course.weekday),
        strings.periodRange(course.firstPeriod, course.lastPeriod),
        course.name,
        if (course.place.isNotEmpty) course.place,
      ].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.all(2),
          padding: const EdgeInsets.fromLTRB(4, 6, 2, 4),
          clipBehavior: Clip.antiAlias,
          decoration: ShapeDecoration(
            color: course.color.fill.resolveFrom(context),
            shape: const RoundedSuperellipseBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
          ),
          child: Text.rich(
            TextSpan(
              text: keepPairs(course.name),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              children: [
                if (showPlace && course.place.isNotEmpty)
                  TextSpan(
                    text: '\n${keepPairs(course.place)}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
              ],
            ),
            style: TextStyle(
              height: 1.3,
              letterSpacing: 0,
              color: course.color.text.resolveFrom(context),
            ),
          ),
        ),
      ),
    );
  }
}
