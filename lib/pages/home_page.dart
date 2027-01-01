import 'package:cupertino_ui/cupertino_ui.dart';

import '../l10n/strings.dart';
import '../widgets/palette.dart';
import '../widgets/system_bars.dart';
import 'month_page.dart';
import 'settings_page.dart';
import 'week_page.dart';

/// 底部三個分頁：課表、月曆、設定。
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _week = GlobalKey<WeekPageState>();
  final _month = GlobalKey<MonthPageState>();
  late final AppLifecycleListener _lifecycle;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    // app 在背景放過夜後再打開，「今天」要跟著更新。
    _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _tapped(int tab) {
    // 再點一次目前的分頁，就回到今天。
    if (tab == _tab) {
      _week.currentState?.showTodayIf(tab == 0);
      _month.currentState?.showTodayIf(tab == 1);
    }
    _tab = tab;
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    return SystemBars(
      protectNavigation: false,
      child: CupertinoTabScaffold(
        tabBar: CupertinoTabBar(
          onTap: _tapped,
          activeColor: Palette.link,
          inactiveColor: Palette.secondaryLabel,
          iconSize: 26,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(CupertinoIcons.square_grid_2x2_fill),
              label: strings.timetableTab,
            ),
            BottomNavigationBarItem(
              icon: const Icon(CupertinoIcons.calendar),
              label: strings.monthTab,
            ),
            BottomNavigationBarItem(
              icon: const Icon(CupertinoIcons.gear_alt_fill),
              label: strings.settingsTab,
            ),
          ],
        ),
        tabBuilder: (context, index) => switch (index) {
          0 => WeekPage(key: _week),
          1 => MonthPage(key: _month),
          _ => const SettingsPage(),
        },
      ),
    );
  }
}
