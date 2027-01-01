import 'package:cupertino_ui/cupertino_ui.dart';

import '../l10n/strings.dart';
import '../model/calendar.dart';
import '../model/course.dart';
import '../model/weeks.dart';
import '../store/app_store.dart';
import '../widgets/layout.dart';
import '../widgets/palette.dart';
import 'course_editor_page.dart';

/// 月曆中間那一頁，往前往後各能滑一百年。
const _middlePage = 1200;

/// 月曆。點一天，下面會列出那天的課。
class MonthPage extends StatefulWidget {
  const MonthPage({super.key});

  @override
  State<MonthPage> createState() => MonthPageState();
}

class MonthPageState extends State<MonthPage> {
  final _controller = PageController(initialPage: _middlePage);
  late DateTime _base;
  late DateTime _month;
  late DateTime _selected;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final now = AppScope.of(context).now();
    _base = DateTime(now.year, now.month);
    _month = _base;
    _selected = dateOnly(now);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  DateTime _monthAt(int page) =>
      DateTime(_base.year, _base.month + page - _middlePage);

  void showTodayIf(bool condition) {
    if (condition) showToday();
  }

  void showToday() {
    final now = AppScope.of(context).now();
    setState(() => _selected = dateOnly(now));
    if (!_controller.hasClients) return;
    final page =
        _middlePage + (now.year - _base.year) * 12 + now.month - _base.month;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(page);
    } else {
      _controller.animateToPage(
        page,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _monthChanged(int page) {
    final month = _monthAt(page);
    final now = AppScope.of(context).now();
    setState(() {
      _month = month;
      // 換月時選到那個月的今天，沒有的話就選 1 日。
      if (_selected.year != month.year || _selected.month != month.month) {
        _selected = now.year == month.year && now.month == month.month
            ? dateOnly(now)
            : month;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final strings = Strings.of(context);
    final padding = MediaQuery.paddingOf(context);
    final scale =
        MediaQuery.textScalerOf(context).scale(100).clamp(100, 130) / 100;
    final rowHeight = 50.0 * scale;
    final caption = TextStyle(
      fontSize: 12,
      letterSpacing: 0,
      color: Palette.secondaryLabel.resolveFrom(context),
    );
    final now = store.now();
    final showsToday =
        isSameDay(_selected, now) &&
        _month.year == now.year &&
        _month.month == now.month;

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            transitionBetweenRoutes: false,
            heroTag: 'month',
            largeTitle: Text(strings.monthTitle(_month)),
            border: null,
            backgroundColor: Palette.background
                .resolveFrom(context)
                .withValues(alpha: 0.82),
            trailing: showsToday
                ? null
                : CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: showToday,
                    child: Text(strings.today),
                  ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              pageMargin + padding.left,
              8,
              pageMargin + padding.right,
              padding.bottom + 16,
            ),
            sliver: SliverList.list(
              children: [
                MediaQuery.withClampedTextScaling(
                  minScaleFactor: 1,
                  maxScaleFactor: 1.3,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: Palette.card.resolveFrom(context),
                      shape: const RoundedSuperellipseBorder(
                        borderRadius: BorderRadius.all(
                          Radius.circular(cardRadius),
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
                      child: Column(
                        children: [
                          ExcludeSemantics(
                            child: Row(
                              children: [
                                for (final name in strings.weekdays)
                                  Expanded(
                                    child: Text(
                                      name,
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      style: caption,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            height: rowHeight * 6,
                            child: PageView.builder(
                              controller: _controller,
                              onPageChanged: _monthChanged,
                              itemBuilder: (context, page) => _MonthGrid(
                                month: _monthAt(page),
                                selected: _selected,
                                rowHeight: rowHeight,
                                circle: 32 * scale,
                                onSelect: (day) =>
                                    setState(() => _selected = day),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                _DayList(day: _selected),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.selected,
    required this.rowHeight,
    required this.circle,
    required this.onSelect,
  });

  final DateTime month;
  final DateTime selected;
  final double rowHeight;
  final double circle;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final first = mondayOf(month);
    return Column(
      children: [
        for (var row = 0; row < 6; row++)
          Row(
            children: [
              for (var column = 0; column < 7; column++)
                Expanded(child: _cell(store, addDays(first, row * 7 + column))),
            ],
          ),
      ],
    );
  }

  Widget _cell(AppStore store, DateTime day) {
    if (day.month != month.month) return SizedBox(height: rowHeight);
    return _DayCell(
      day: day,
      courses: store.coursesOn(day),
      isToday: isSameDay(day, store.now()),
      isSelected: isSameDay(day, selected),
      height: rowHeight,
      circle: circle,
      onTap: () => onSelect(day),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.courses,
    required this.isToday,
    required this.isSelected,
    required this.height,
    required this.circle,
    required this.onTap,
  });

  final DateTime day;
  final List<Course> courses;
  final bool isToday;
  final bool isSelected;
  final double height;
  final double circle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final label = Palette.label.resolveFrom(context);
    // 選到今天是藍底，選到其他天是黑底（深色模式是白底），和 iOS 行事曆一樣。
    final fill = !isSelected
        ? null
        : isToday
        ? Palette.today.resolveFrom(context)
        : label;
    final textColor = isSelected
        ? (isToday ? Palette.onFill : Palette.card.resolveFrom(context))
        : isToday
        ? Palette.link.resolveFrom(context)
        : label;
    final colors = {for (final c in courses) c.color}.take(4);
    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      label: [
        if (isToday) strings.today,
        strings.fullDate(day),
        if (courses.isNotEmpty) strings.courseCount(courses.length),
      ].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: height,
          child: Column(
            children: [
              const SizedBox(height: 2),
              Container(
                width: circle,
                height: circle,
                alignment: Alignment.center,
                decoration: fill == null
                    ? null
                    : BoxDecoration(color: fill, shape: BoxShape.circle),
                child: Text(
                  '${day.day}',
                  style: TextStyle(
                    fontSize: 17,
                    height: 1.2,
                    letterSpacing: 0,
                    fontWeight: isToday || isSelected
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: textColor,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final color in colors)
                    Container(
                      width: 5,
                      height: 5,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color: color.text.resolveFrom(context),
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 選到那一天的課。
class _DayList extends StatelessWidget {
  const _DayList({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final strings = Strings.of(context);
    final courses = store.coursesOn(day);
    final week = weekNumber(store.semesterStart, day);
    final inSemester = week >= 1 && week <= store.weekCount;
    final secondary = Palette.secondaryLabel.resolveFrom(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
          child: Text(
            [
              strings.fullDate(day),
              if (inSemester && week <= maxWeeks) strings.weekLabel(week),
            ].join(' · '),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
              color: secondary,
            ),
          ),
        ),
        DecoratedBox(
          decoration: ShapeDecoration(
            color: Palette.card.resolveFrom(context),
            shape: const RoundedSuperellipseBorder(
              borderRadius: BorderRadius.all(Radius.circular(cardRadius)),
            ),
          ),
          child: courses.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    strings.noCoursesToday,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      letterSpacing: 0,
                      color: secondary,
                    ),
                  ),
                )
              : Column(
                  children: [
                    for (final (i, course) in courses.indexed) ...[
                      if (i > 0)
                        Container(
                          height: 0.5,
                          margin: const EdgeInsets.only(left: 32),
                          color: Palette.separator.resolveFrom(context),
                        ),
                      _CourseRow(course: course),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _CourseRow extends StatelessWidget {
  const _CourseRow({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final strings = Strings.of(context);
    final secondary = Palette.secondaryLabel.resolveFrom(context);
    final last = course.lastPeriod.clamp(1, store.periods.length);
    final first = course.firstPeriod.clamp(1, last);
    final time =
        '${store.periods[first - 1].startText} – '
        '${store.periods[last - 1].endText}';
    final detail = TextStyle(fontSize: 15, letterSpacing: 0, color: secondary);
    return Semantics(
      container: true,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => openCourseEditor(context, course: course),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: course.color.text.resolveFrom(context),
                    borderRadius: const BorderRadius.all(Radius.circular(2)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course.name,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0,
                          color: Palette.label.resolveFrom(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          time,
                          strings.periodRange(
                            course.firstPeriod,
                            course.lastPeriod,
                          ),
                          if (course.place.isNotEmpty) course.place,
                        ].join(' · '),
                        style: detail,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
