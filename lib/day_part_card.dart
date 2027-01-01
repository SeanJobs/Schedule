import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';

import 'course.dart';
import 'layout.dart';
import 'palette.dart';
import 'week.dart';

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
    required this.courses,
    required this.todayWeekday,
  });

  final DayPart part;
  final List<Course> courses;
  final int todayWeekday;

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
          child: Semantics(
            header: true,
            child: Text(
              part.name,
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
                      Positioned(
                        left: left(todayWeekday),
                        width: dayWidth,
                        top: 0,
                        bottom: 0,
                        child: ColoredBox(
                          color: Palette.todayColumn.resolveFrom(context),
                        ),
                      ),
                      for (var i = 0; i < part.length; i++) ...[
                        Positioned(
                          left: 0,
                          width: periodColumnWidth,
                          top: rowHeight * i,
                          height: rowHeight,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '${part.firstPeriod + i}',
                                semanticsLabel: '第${part.firstPeriod + i}節',
                                style: TextStyle(
                                  fontSize: 12,
                                  letterSpacing: 0,
                                  color: secondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (i > 0)
                          Positioned(
                            left: periodColumnWidth,
                            right: 0,
                            top: rowHeight * i,
                            height: 0.5,
                            child: ColoredBox(color: separator),
                          ),
                      ],
                      for (final course in courses)
                        if (course.firstPeriod <= part.lastPeriod &&
                            course.lastPeriod >= part.firstPeriod)
                          _positioned(course, left, dayWidth, rowHeight),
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
    double Function(int weekday) left,
    double dayWidth,
    double rowHeight,
  ) {
    final first = math.max(course.firstPeriod, part.firstPeriod);
    final last = math.min(course.lastPeriod, part.lastPeriod);
    return Positioned(
      left: left(course.weekday),
      width: dayWidth,
      top: rowHeight * (first - part.firstPeriod),
      height: rowHeight * (last - first + 1),
      child: _CourseBlock(course: course, showPlace: last > first),
    );
  }
}

class _CourseBlock extends StatelessWidget {
  const _CourseBlock({required this.course, required this.showPlace});

  final Course course;

  /// 只有一節的課放不下教室，不過螢幕閱讀器還是會唸出來。
  final bool showPlace;

  @override
  Widget build(BuildContext context) {
    final periods = course.firstPeriod == course.lastPeriod
        ? '第${course.firstPeriod}節'
        : '第${course.firstPeriod}到${course.lastPeriod}節';
    return Semantics(
      container: true,
      label:
          '星期${weekdayNames[course.weekday - 1]}$periods，'
          '${course.name}，${course.place}',
      excludeSemantics: true,
      child: Container(
        margin: const EdgeInsets.all(2),
        padding: const EdgeInsets.fromLTRB(4, 6, 4, 4),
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
              if (showPlace)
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
    );
  }
}
