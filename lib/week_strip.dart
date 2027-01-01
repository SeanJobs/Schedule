import 'package:cupertino_ui/cupertino_ui.dart';

import 'layout.dart';
import 'palette.dart';
import 'week.dart';

/// 固定在頂部的日期列：月份、星期和日期，今天用紅色圓圈標示。
class WeekStrip extends StatelessWidget implements PreferredSizeWidget {
  WeekStrip({
    super.key,
    required this.days,
    required this.today,
    required TextScaler textScaler,
    // 七欄的寬度固定，字再大就擠不下，所以這一列最多放大到 1.3 倍。
  }) : _scale = textScaler.scale(100).clamp(80, 130) / 100;

  final List<DateTime> days;
  final DateTime today;
  final double _scale;

  @override
  Size get preferredSize => Size.fromHeight(54 * _scale);

  @override
  Widget build(BuildContext context) {
    final secondary = Palette.secondaryLabel.resolveFrom(context);
    final caption = TextStyle(
      fontSize: 12,
      height: 4 / 3,
      letterSpacing: 0,
      color: secondary,
    );
    return MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(_scale)),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: pageMargin),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: periodColumnWidth,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('${today.month}月', style: caption),
                ),
              ),
              for (final day in days)
                Expanded(
                  child: _Day(
                    day: day,
                    isToday: day.weekday == today.weekday,
                    diameter: 32 * _scale,
                    caption: caption,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.isToday,
    required this.diameter,
    required this.caption,
  });

  final DateTime day;
  final bool isToday;
  final double diameter;
  final TextStyle caption;

  @override
  Widget build(BuildContext context) {
    final name = weekdayNames[day.weekday - 1];
    return Semantics(
      container: true,
      label: '${isToday ? '今天，' : ''}${day.month}月${day.day}日，星期$name',
      excludeSemantics: true,
      child: Column(
        children: [
          Text(name, style: caption),
          const SizedBox(height: 2),
          Container(
            width: diameter,
            height: diameter,
            alignment: Alignment.center,
            decoration: isToday
                ? BoxDecoration(
                    color: Palette.today.resolveFrom(context),
                    shape: BoxShape.circle,
                  )
                : null,
            child: Text(
              '${day.day}',
              style: TextStyle(
                fontSize: 17,
                height: 1.2,
                letterSpacing: 0,
                fontWeight: isToday ? FontWeight.w600 : FontWeight.w400,
                color: isToday
                    ? Palette.onFill
                    : Palette.label.resolveFrom(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
