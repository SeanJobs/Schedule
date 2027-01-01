import 'package:cupertino_ui/cupertino_ui.dart';

import '../import/timetable_parser.dart';
import '../l10n/strings.dart';
import '../model/course.dart';
import '../model/periods.dart';
import '../store/app_store.dart';
import '../widgets/cards.dart';
import '../widgets/palette.dart';

/// 匯入前先讓使用者看過找到的課程。
class ImportReviewPage extends StatelessWidget {
  const ImportReviewPage({super.key, required this.found});

  final List<ParsedCourse> found;

  void _import(BuildContext context, {required bool replace}) {
    final store = AppScope.of(context);
    final everyWeek = [for (var w = 1; w <= store.weekCount; w++) w];
    store.importCourses([
      for (final c in found)
        if (c.firstPeriod <= maxPeriods)
          Course(
            id: store.newId(),
            name: c.name,
            place: c.place,
            teacher: c.teacher,
            weekday: c.weekday,
            firstPeriod: c.firstPeriod,
            lastPeriod: c.lastPeriod.clamp(c.firstPeriod, maxPeriods),
            weeks: c.weeks.isEmpty ? everyWeek : c.weeks,
            color: CourseColor.blue,
          ),
    ], replace: replace);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final strings = Strings.of(context);
    final hasCourses = store.courses.isNotEmpty;
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        transitionBetweenRoutes: false,
        middle: Text(strings.reviewTitle),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  CupertinoListSection.insetGrouped(
                    hasLeading: false,
                    header: Text(strings.foundCourses(found.length)),
                    footer: found.any((c) => c.weeks.isEmpty)
                        ? Text(
                            strings.noWeeksNote,
                            style: TextStyle(
                              fontSize: 13,
                              letterSpacing: 0,
                              color: Palette.secondaryLabel.resolveFrom(
                                context,
                              ),
                            ),
                          )
                        : null,
                    children: [
                      for (final c in found)
                        CupertinoListTile.notched(
                          title: Text(c.name, maxLines: 2),
                          subtitle: Text(
                            [
                              '${strings.weekdayName(c.weekday)} '
                                  '${strings.periodRange(c.firstPeriod, c.lastPeriod)}',
                              strings.weeksSummary(c.weeks),
                              if (c.place.isNotEmpty) c.place,
                              if (c.teacher.isNotEmpty) c.teacher,
                            ].join(' · '),
                            maxLines: 3,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PillButton(
                    label: hasCourses
                        ? strings.replaceAll
                        : strings.addToTimetable,
                    onPressed: () => _import(context, replace: true),
                  ),
                  if (hasCourses) ...[
                    const SizedBox(height: 8),
                    PillButton(
                      label: strings.addToExisting,
                      filled: false,
                      onPressed: () => _import(context, replace: false),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
