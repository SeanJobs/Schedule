import 'package:material_ui/material_ui.dart';

import 'week.dart';

/// 一天的節數。第 2 階段會改成可以自己設定。
const periodsPerDay = 12;

const _periodColumnWidth = 36.0;
const _rowHeight = 60.0;

/// 週課表畫面，目前只有空白的格子。
class WeekPage extends StatelessWidget {
  const WeekPage({super.key, required this.today});

  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final days = weekOf(today);
    return Scaffold(
      appBar: AppBar(
        title: const Text('課程表'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Text('${_monthDay(days.first)} – ${_monthDay(days.last)}'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _DayHeader(days: days, today: today),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: periodsPerDay,
                itemExtent: _rowHeight,
                itemBuilder: (context, index) =>
                    _PeriodRow(period: index + 1, todayColumn: today.weekday),
              ),
            ),
            const Divider(height: 1),
            const Padding(padding: EdgeInsets.all(16), child: Text('還沒有課程')),
          ],
        ),
      ),
    );
  }

  static String _monthDay(DateTime d) => '${d.month}/${d.day}';
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.days, required this.today});

  final List<DateTime> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const SizedBox(width: _periodColumnWidth),
          for (final day in days)
            Expanded(
              child: Semantics(
                selected: day.weekday == today.weekday,
                child: Column(
                  children: [
                    Text(
                      weekdayNames[day.weekday - 1],
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: day.weekday == today.weekday
                          ? ShapeDecoration(
                              color: colors.primary,
                              shape: const StadiumBorder(),
                            )
                          : null,
                      child: Text(
                        '${day.day}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: day.weekday == today.weekday
                              ? colors.onPrimary
                              : colors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PeriodRow extends StatelessWidget {
  const _PeriodRow({required this.period, required this.todayColumn});

  final int period;

  /// 今天是星期幾，1 是星期一。
  final int todayColumn;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final line = BorderSide(color: colors.outlineVariant, width: 0.5);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: _periodColumnWidth,
          child: Center(
            child: Text(
              '$period',
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ),
        ),
        for (var weekday = 1; weekday <= 7; weekday++)
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: weekday == todayColumn
                    ? colors.primary.withValues(alpha: 0.06)
                    : null,
                border: Border(left: line, bottom: line),
              ),
            ),
          ),
      ],
    );
  }
}
