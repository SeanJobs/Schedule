import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import 'course.dart';
import 'day_part_card.dart';
import 'layout.dart';
import 'palette.dart';
import 'week.dart';
import 'week_strip.dart';

class WeekPage extends StatefulWidget {
  const WeekPage({super.key, this.now = DateTime.now});

  /// 取得現在時間，測試時可以換成固定的日期。
  final DateTime Function() now;

  @override
  State<WeekPage> createState() => _WeekPageState();
}

class _WeekPageState extends State<WeekPage> {
  late DateTime _today = widget.now();
  List<Course> _courses = const [];
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // app 在背景放過夜後再打開，「今天」要跟著更新。
    _lifecycle = AppLifecycleListener(
      onResume: () => setState(() => _today = widget.now()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final background = Palette.background.resolveFrom(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // 頂部狀態列由導覽列處理，這裡只管底部的系統導覽列。
      value: SystemUiOverlayStyle(
        systemNavigationBarColor: const Color(0x00000000),
        // 用三個按鍵導覽時，系統會加上半透明底，按鍵才不會和課表混在一起。
        systemNavigationBarContrastEnforced: true,
        systemNavigationBarIconBrightness: dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: CupertinoPageScaffold(
        backgroundColor: background,
        child: CustomScrollView(
          slivers: [
            CupertinoSliverNavigationBar(
              largeTitle: const Text('本週'),
              border: null,
              backgroundColor: background.withValues(alpha: 0.8),
              trailing: _courses.isEmpty
                  ? null
                  : CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => setState(() => _courses = const []),
                      child: const Text('清除範例'),
                    ),
              bottom: WeekStrip(
                days: weekOf(_today),
                today: _today,
                textScaler: MediaQuery.textScalerOf(context),
              ),
              bottomMode: NavigationBarBottomMode.always,
            ),
            SliverSafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 24),
              sliver: SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: pageMargin),
                sliver: SliverList.list(
                  children: [
                    if (_courses.isEmpty)
                      _EmptyCard(
                        onLoadSamples: () =>
                            setState(() => _courses = sampleCourses),
                      ),
                    for (final part in dayParts)
                      DayPartCard(
                        part: part,
                        courses: _courses,
                        todayWeekday: _today.weekday,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.onLoadSamples});

  final VoidCallback onLoadSamples;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(20),
      decoration: ShapeDecoration(
        color: Palette.card.resolveFrom(context),
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(cardRadius)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '還沒有課程',
            style: TextStyle(
              fontSize: 20,
              height: 1.25,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
              color: Palette.label.resolveFrom(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '新增課程的功能還在開發。先載入範例，看看排滿課的一週。',
            style: TextStyle(
              fontSize: 15,
              height: 1.4,
              letterSpacing: 0,
              color: Palette.secondaryLabel.resolveFrom(context),
            ),
          ),
          const SizedBox(height: 16),
          CupertinoButton(
            color: Palette.buttonFill,
            borderRadius: const BorderRadius.all(Radius.circular(100)),
            onPressed: onLoadSamples,
            child: const Text(
              '載入範例',
              style: TextStyle(
                color: Palette.onFill,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
