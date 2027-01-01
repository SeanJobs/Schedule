import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../l10n/strings.dart';
import '../model/calendar.dart';
import '../model/periods.dart';
import '../store/app_store.dart';
import '../widgets/cards.dart';
import '../widgets/day_part_card.dart';
import '../widgets/layout.dart';
import '../widgets/palette.dart';
import '../widgets/picker_sheet.dart';
import '../widgets/week_strip.dart';
import 'course_editor_page.dart';
import 'import_page.dart';

/// 週課表。左右滑動切換週次。
class WeekPage extends StatefulWidget {
  const WeekPage({super.key});

  @override
  State<WeekPage> createState() => WeekPageState();
}

class WeekPageState extends State<WeekPage> {
  PageController? _controller;
  late AppStore _store;
  int _week = 1;
  (DateTime, int)? _semester;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _store = AppScope.of(context);
    // 學期改了，頁數和每一頁的日期都會變，所以重新從目前這一週開始。
    final semester = (mondayOf(_store.semesterStart), _store.weekCount);
    if (semester == _semester) return;
    _semester = semester;
    _week = _nearestWeek;
    final old = _controller;
    _controller = PageController(initialPage: _week - 1);
    if (old != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  /// 今天所在的週次；還沒開學就是第 1 週，學期結束後是最後一週。
  int get _nearestWeek =>
      weekNumber(_store.semesterStart, _store.now()).clamp(1, _store.weekCount);

  void showTodayIf(bool condition) {
    if (condition) showToday();
  }

  /// 回到今天所在的那一週。
  void showToday() {
    final controller = _controller!;
    if (!controller.hasClients) return;
    final target = _nearestWeek - 1;
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.jumpToPage(target);
    } else {
      controller.animateToPage(
        target,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _add() {
    final strings = Strings.of(context);
    showCupertinoModalPopup<void>(
      context: context,
      builder: (sheet) => CupertinoActionSheet(
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(sheet);
              openCourseEditor(context);
            },
            child: Text(strings.addManually),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(sheet);
              openImportPage(context);
            },
            child: Text(strings.importFromSchool),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(sheet),
          child: Text(strings.cancel),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + _Header.heightOf(context);
    return CupertinoPageScaffold(
      child: Stack(
        children: [
          PageView.builder(
            key: ValueKey(_semester),
            controller: _controller,
            itemCount: _store.weekCount,
            onPageChanged: (page) => setState(() => _week = page + 1),
            itemBuilder: (context, page) =>
                _WeekView(week: page + 1, topPadding: top),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _Header(
              week: _week,
              onToday: _week == _nearestWeek ? null : showToday,
              onAdd: _add,
            ),
          ),
        ],
      ),
    );
  }
}

/// 頂部的週次、按鈕和日期列。課表會從後面透過去，帶模糊效果。
class _Header extends StatelessWidget {
  const _Header({
    required this.week,
    required this.onToday,
    required this.onAdd,
  });

  final int week;

  /// 已經在這一週時是 null，不顯示按鈕。
  final VoidCallback? onToday;
  final VoidCallback onAdd;

  static double _titleHeight(BuildContext context) =>
      52 * WeekStrip.scaleOf(context);

  static double heightOf(BuildContext context) =>
      _titleHeight(context) + WeekStrip.heightOf(context);

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final strings = Strings.of(context);
    final background = Palette.background.resolveFrom(context);
    final opaque = MediaQuery.highContrastOf(context);
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: ColoredBox(
          color: opaque ? background : background.withValues(alpha: 0.82),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: WeekStrip.scaleOf(context),
                  child: SizedBox(
                    height: _titleHeight(context),
                    child: Row(
                      children: [
                        const SizedBox(width: 20),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Semantics(
                                header: true,
                                liveRegion: true,
                                child: Text(
                                  strings.weekTitle(
                                    week,
                                    isCurrent: week == store.currentWeek,
                                  ),
                                  style: TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0,
                                    color: Palette.label.resolveFrom(context),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (onToday != null)
                          CupertinoButton(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            onPressed: onToday,
                            child: Text(strings.today),
                          ),
                        CupertinoButton(
                          padding: const EdgeInsets.fromLTRB(8, 0, 16, 0),
                          onPressed: onAdd,
                          child: Icon(
                            CupertinoIcons.add,
                            semanticLabel: strings.addCourse,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                WeekStrip(days: store.daysOfWeek(week), today: store.now()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WeekView extends StatelessWidget {
  const _WeekView({required this.week, required this.topPadding});

  final int week;
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final strings = Strings.of(context);
    final padding = MediaQuery.paddingOf(context);
    final courses = store.coursesInWeek(week);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        pageMargin + padding.left,
        topPadding,
        pageMargin + padding.right,
        padding.bottom + 16,
      ),
      children: [
        if (store.courses.isEmpty)
          MessageCard(
            title: strings.emptyTitle,
            body: strings.emptyBody,
            actions: [
              PillButton(
                label: strings.addManually,
                onPressed: () => openCourseEditor(context),
              ),
              PillButton(
                label: strings.importFromSchool,
                filled: false,
                onPressed: () => openImportPage(context),
              ),
            ],
          )
        else if (!store.hasSemesterStart)
          const _SemesterNotice(),
        for (final part in dayPartsOf(store.periods))
          DayPartCard(
            part: part,
            periods: store.periods,
            courses: courses,
            todayWeekday: week == store.currentWeek
                ? store.now().weekday
                : null,
            onCourseTap: (course) => openCourseEditor(context, course: course),
            onEmptyTap: (weekday, period) =>
                openCourseEditor(context, weekday: weekday, period: period),
          ),
      ],
    );
  }
}

class _SemesterNotice extends StatelessWidget {
  const _SemesterNotice();

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    return CupertinoListSection.insetGrouped(
      margin: const EdgeInsets.only(top: 12),
      topMargin: 0,
      backgroundColor: const Color(0x00000000),
      hasLeading: false,
      children: [
        CupertinoListTile(
          padding: const EdgeInsets.fromLTRB(20, 12, 14, 12),
          title: Text(strings.semesterNotSet),
          subtitle: Text(strings.semesterNotSetBody, maxLines: 3),
          trailing: const CupertinoListTileChevron(),
          onTap: () => editSemesterStart(context),
        ),
      ],
    );
  }
}

/// 讓使用者選開學日期。
Future<void> editSemesterStart(BuildContext context) async {
  final store = AppScope.of(context);
  final picked = await pickDate(
    context,
    title: Strings.of(context).semesterStart,
    initial: store.semesterStart,
  );
  if (picked != null) store.setSemesterStart(picked);
}
