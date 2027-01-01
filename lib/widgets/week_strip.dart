import 'package:cupertino_ui/cupertino_ui.dart';

import '../l10n/strings.dart';
import '../model/calendar.dart';
import 'layout.dart';
import 'palette.dart';

/// 固定在頂部的日期列：月份、星期和日期，今天用藍色圓圈標示。
class WeekStrip extends StatelessWidget {
  const WeekStrip({super.key, required this.days, required this.today});

  final List<DateTime> days;
  final DateTime today;

  /// 七欄的寬度固定，字再大就擠不下，所以這一列最多放大到 1.3 倍。
  static double scaleOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(100).clamp(80, 130) / 100;

  static double heightOf(BuildContext context) => 58 * scaleOf(context);

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final scale = scaleOf(context);
    final caption = TextStyle(
      fontSize: 12,
      height: 4 / 3,
      letterSpacing: 0,
      color: Palette.secondaryLabel.resolveFrom(context),
    );
    return MediaQuery.withClampedTextScaling(
      minScaleFactor: scale,
      maxScaleFactor: scale,
      child: SizedBox(
        height: heightOf(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: pageMargin),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: periodColumnWidth,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    strings.monthShort(days.first.month),
                    style: caption,
                  ),
                ),
              ),
              for (final day in days)
                Expanded(
                  child: _Day(
                    day: day,
                    isToday: isSameDay(day, today),
                    diameter: 32 * scale,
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
    final strings = Strings.of(context);
    return Semantics(
      container: true,
      label: '${isToday ? '${strings.today}, ' : ''}${strings.fullDate(day)}',
      excludeSemantics: true,
      child: Column(
        children: [
          Text(strings.weekdays[day.weekday - 1], style: caption, maxLines: 1),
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
