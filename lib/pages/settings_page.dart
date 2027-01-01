import 'package:cupertino_ui/cupertino_ui.dart';

import '../l10n/strings.dart';
import '../model/weeks.dart';
import '../store/app_store.dart';
import '../widgets/info_tile.dart';
import '../widgets/palette.dart';
import '../widgets/picker_sheet.dart';
import 'course_editor_page.dart';
import 'import_page.dart';
import 'periods_page.dart';
import 'week_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _pickWeekCount(BuildContext context, AppStore store) async {
    final strings = Strings.of(context);
    final picked = await pickOne(
      context,
      title: strings.semesterLength,
      options: [for (var w = 1; w <= maxWeeks; w++) strings.weekCount(w)],
      initial: store.weekCount - 1,
    );
    if (picked != null) store.setWeekCount(picked + 1);
  }

  Future<void> _clear(BuildContext context, AppStore store) async {
    final strings = Strings.of(context);
    final confirmed = await confirmDestructive(
      context,
      message: strings.clearCoursesConfirm,
      action: strings.clear,
    );
    if (confirmed) store.clearCourses();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final strings = Strings.of(context);
    String date(DateTime d) => '${d.year}/${d.month}/${d.day}';
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            transitionBetweenRoutes: false,
            heroTag: 'settings',
            largeTitle: Text(strings.settingsTab),
            border: null,
            backgroundColor: Palette.background
                .resolveFrom(context)
                .withValues(alpha: 0.82),
          ),
          SliverSafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: 16),
            sliver: SliverList.list(
              children: [
                CupertinoListSection.insetGrouped(
                  hasLeading: false,
                  header: Text(strings.semester),
                  children: [
                    InfoTile(
                      title: strings.semesterStart,
                      info: store.hasSemesterStart
                          ? date(store.semesterStart)
                          : strings.notSet,
                      onTap: () => editSemesterStart(context),
                    ),
                    InfoTile(
                      title: strings.semesterLength,
                      info: strings.weekCount(store.weekCount),
                      onTap: () => _pickWeekCount(context, store),
                    ),
                    if (store.hasSemesterStart)
                      InfoTile(
                        title: strings.semesterEnd,
                        info: date(store.semesterEnd),
                        trailing: null,
                      ),
                    InfoTile(
                      title: strings.classTimes,
                      info:
                          '${store.periods.first.startText} – '
                          '${store.periods.last.endText}',
                      onTap: () =>
                          Navigator.of(context, rootNavigator: true).push(
                            CupertinoPageRoute<void>(
                              builder: (_) => const PeriodsPage(),
                            ),
                          ),
                    ),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  hasLeading: false,
                  header: Text(strings.appearance),
                  children: [
                    for (final (choice, label) in [
                      (ThemeChoice.system, strings.followSystem),
                      (ThemeChoice.light, strings.light),
                      (ThemeChoice.dark, strings.dark),
                    ])
                      Semantics(
                        selected: store.theme == choice,
                        child: CupertinoListTile(
                          title: Text(label),
                          trailing: store.theme == choice
                              ? Icon(
                                  CupertinoIcons.check_mark,
                                  size: 20,
                                  color: Palette.link.resolveFrom(context),
                                )
                              : null,
                          onTap: () => store.setTheme(choice),
                        ),
                      ),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  hasLeading: false,
                  header: Text(strings.cloud),
                  footer: Text(
                    strings.cloudBackupNote,
                    style: TextStyle(
                      fontSize: 13,
                      letterSpacing: 0,
                      color: Palette.secondaryLabel.resolveFrom(context),
                    ),
                  ),
                  children: [
                    MergeSemantics(
                      child: CupertinoListTile(
                        title: Text(strings.cloudBackup),
                        trailing: CupertinoSwitch(
                          value: store.cloudBackup,
                          onChanged: store.setCloudBackup,
                        ),
                      ),
                    ),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  hasLeading: false,
                  header: Text(strings.courses),
                  children: [
                    CupertinoListTile(
                      title: Text(strings.importFromSchool),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => openImportPage(context),
                    ),
                    if (store.courses.isNotEmpty)
                      CupertinoListTile(
                        title: Text(
                          strings.clearCourses,
                          style: TextStyle(
                            color: Palette.destructive.resolveFrom(context),
                          ),
                        ),
                        onTap: () => _clear(context, store),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
