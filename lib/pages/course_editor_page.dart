import 'package:cupertino_ui/cupertino_ui.dart';

import '../l10n/strings.dart';
import '../model/course.dart';
import '../model/periods.dart';
import '../store/app_store.dart';
import '../widgets/color_sheet.dart';
import '../widgets/info_tile.dart';
import '../widgets/palette.dart';
import '../widgets/picker_sheet.dart';

/// 打開課程編輯畫面。沒有給 [course] 就是新增。
Future<void> openCourseEditor(
  BuildContext context, {
  Course? course,
  int? weekday,
  int? period,
}) => Navigator.of(context, rootNavigator: true).push(
  CupertinoPageRoute(
    fullscreenDialog: true,
    builder: (_) =>
        CourseEditorPage(course: course, weekday: weekday, period: period),
  ),
);

class CourseEditorPage extends StatefulWidget {
  const CourseEditorPage({super.key, this.course, this.weekday, this.period});

  final Course? course;
  final int? weekday;
  final int? period;

  @override
  State<CourseEditorPage> createState() => _CourseEditorPageState();
}

class _CourseEditorPageState extends State<CourseEditorPage> {
  late final _name = TextEditingController(text: widget.course?.name);
  late final _place = TextEditingController(text: widget.course?.place);
  late final _teacher = TextEditingController(text: widget.course?.teacher);
  late int _weekday;
  late int _first;
  late int _last;
  late Set<int> _weeks;

  /// 使用者自己選的顏色；沒選的話依課名自動決定。
  CourseColor? _color;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final store = AppScope.of(context);
    final course = widget.course;
    _weekday = course?.weekday ?? widget.weekday ?? store.now().weekday;
    _first = course?.firstPeriod ?? widget.period ?? 1;
    _last = course?.lastPeriod ?? _defaultLast(store.periods, _first);
    _weeks = {
      ...course?.weeks ?? [for (var w = 1; w <= store.weekCount; w++) w],
    };
    _color = course?.color;
  }

  /// 新課程預設連上兩節，但不會跨過午休或晚餐。
  static int _defaultLast(List<Period> periods, int first) {
    final part = dayPartsOf(periods)
        .firstWhere((p) => first >= p.firstPeriod && first <= p.lastPeriod);
    return first < part.lastPeriod ? first + 1 : first;
  }

  @override
  void dispose() {
    _name.dispose();
    _place.dispose();
    _teacher.dispose();
    super.dispose();
  }

  bool get _canSave => _name.text.trim().isNotEmpty && _weeks.isNotEmpty;

  Future<void> _save() async {
    final store = AppScope.of(context);
    final strings = Strings.of(context);
    final name = _name.text.trim();
    final course = Course(
      id: widget.course?.id ?? store.newId(),
      name: name,
      place: _place.text.trim(),
      teacher: _teacher.text.trim(),
      weekday: _weekday,
      firstPeriod: _first,
      lastPeriod: _last,
      weeks: _weeks.toList()..sort(),
      color: _color ?? store.colorFor(name),
    );
    final conflict = store.courses
        .where((c) => c.id != course.id && c.conflictsWith(course))
        .firstOrNull;
    if (conflict != null) {
      final saveAnyway = await showCupertinoDialog<bool>(
        context: context,
        builder: (dialog) => CupertinoAlertDialog(
          title: Text(strings.conflict(conflict.name)),
          content: Text(strings.conflictBody),
          actions: [
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(strings.cancel),
            ),
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(strings.saveAnyway),
            ),
          ],
        ),
      );
      if (saveAnyway != true || !mounted) return;
    }
    store.saveCourse(course);
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final store = AppScope.of(context);
    final strings = Strings.of(context);
    final course = widget.course!;
    final confirmed = await confirmDestructive(
      context,
      message: strings.deleteCourseConfirm(course.name),
      action: strings.delete,
    );
    if (!confirmed || !mounted) return;
    store.deleteCourse(course.id);
    Navigator.pop(context);
  }

  Future<void> _pickWeekday() async {
    final strings = Strings.of(context);
    final picked = await pickOne(
      context,
      title: strings.weekday,
      options: [for (var d = 1; d <= 7; d++) strings.weekdayName(d)],
      initial: _weekday - 1,
    );
    if (picked != null) setState(() => _weekday = picked + 1);
  }

  Future<void> _pickPeriods() async {
    final strings = Strings.of(context);
    final store = AppScope.of(context);
    var first = _first;
    var last = _last;
    final valid = ValueNotifier(true);
    final options = [
      for (var i = 1; i <= store.periods.length; i++) strings.period(i),
    ];
    final done = await showPickerSheet(
      context,
      title: strings.periods,
      valid: valid,
      child: SizedBox(
        height: 216,
        child: Row(
          children: [
            Expanded(
              child: Wheel(
                options: options,
                initial: first - 1,
                onChanged: (i) {
                  first = i + 1;
                  valid.value = first <= last;
                },
              ),
            ),
            const Text('–'),
            Expanded(
              child: Wheel(
                options: options,
                initial: last - 1,
                onChanged: (i) {
                  last = i + 1;
                  valid.value = first <= last;
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (done) {
      setState(() {
        _first = first;
        _last = last;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final strings = Strings.of(context);
    final color = _color ?? store.colorFor(_name.text.trim());
    final time =
        '${store.periods[_first - 1].startText} – '
        '${store.periods[_last.clamp(1, store.periods.length) - 1].endText}';
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        transitionBetweenRoutes: false,
        automaticallyImplyLeading: false,
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancel),
        ),
        middle: Text(
          widget.course == null ? strings.newCourse : strings.editCourse,
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _canSave ? _save : null,
          child: Text(
            strings.save,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          CupertinoListSection.insetGrouped(
            hasLeading: false,
            children: [
              _field(
                strings.name,
                _name,
                strings.namePlaceholder,
                autofocus: widget.course == null,
              ),
              _field(strings.place, _place, strings.optional),
              _field(strings.teacher, _teacher, strings.optional),
            ],
          ),
          CupertinoListSection.insetGrouped(
            hasLeading: false,
            footer: _Footnote(time),
            children: [
              InfoTile(
                title: strings.weekday,
                info: strings.weekdayName(_weekday),
                onTap: _pickWeekday,
              ),
              InfoTile(
                title: strings.periods,
                info: strings.periodRange(_first, _last),
                onTap: _pickPeriods,
              ),
            ],
          ),
          CupertinoListSection.insetGrouped(
            hasLeading: false,
            header: Text(strings.weeks),
            children: [
              _WeekPicker(
                count: store.weekCount,
                selected: _weeks,
                onChanged: (weeks) => setState(() => _weeks = weeks),
              ),
            ],
          ),
          CupertinoListSection.insetGrouped(
            hasLeading: false,
            header: Text(strings.color),
            children: [
              _ColorPicker(
                selected: color,
                onChanged: (c) => setState(() => _color = c),
              ),
            ],
          ),
          if (widget.course != null)
            CupertinoListSection.insetGrouped(
              hasLeading: false,
              children: [
                CupertinoListTile(
                  title: Text(
                    strings.deleteCourse,
                    style: TextStyle(
                      color: Palette.destructive.resolveFrom(context),
                    ),
                  ),
                  onTap: _delete,
                ),
              ],
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller,
    String placeholder, {
    bool autofocus = false,
  }) => CupertinoTextFormFieldRow(
    controller: controller,
    autofocus: autofocus,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    prefix: SizedBox(
      width: 72 * MediaQuery.textScalerOf(context).scale(10) / 10,
      child: Text(label, maxLines: 1),
    ),
    placeholder: placeholder,
    textInputAction: TextInputAction.next,
    onChanged: (_) => setState(() {}),
  );
}

class _Footnote extends StatelessWidget {
  const _Footnote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: 13,
      letterSpacing: 0,
      color: Palette.secondaryLabel.resolveFrom(context),
    ),
  );
}

/// 選上課週次：上面三個快速選項，下面逐週點選。
class _WeekPicker extends StatelessWidget {
  const _WeekPicker({
    required this.count,
    required this.selected,
    required this.onChanged,
  });

  final int count;
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    Widget quick(String label, bool Function(int) include) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: CupertinoButton(
          color: Palette.subtleFill,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          minimumSize: const Size(0, 40),
          borderRadius: const BorderRadius.all(Radius.circular(100)),
          onPressed: () => onChanged({
            for (var w = 1; w <= count; w++)
              if (include(w)) w,
          }),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                letterSpacing: 0,
                color: Palette.link.resolveFrom(context),
              ),
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              quick(strings.allWeeks, (_) => true),
              quick(strings.oddWeeks, (w) => w.isOdd),
              quick(strings.evenWeeks, (w) => w.isEven),
            ],
          ),
          const SizedBox(height: 8),
          for (var start = 1; start <= count; start += 7)
            Row(
              children: [
                for (var w = start; w < start + 7; w++)
                  Expanded(
                    child: w > count
                        ? const SizedBox()
                        : _WeekChip(
                            week: w,
                            selected: selected.contains(w),
                            onTap: () => onChanged(
                              selected.contains(w)
                                  ? ({...selected}..remove(w))
                                  : {...selected, w},
                            ),
                          ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _WeekChip extends StatelessWidget {
  const _WeekChip({
    required this.week,
    required this.selected,
    required this.onTap,
  });

  final int week;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    selected: selected,
    label: Strings.of(context).weekLabel(week),
    onTap: onTap,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 44,
        child: Center(
          child: Container(
            width: 36,
            height: 36,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: selected ? Palette.buttonFill.resolveFrom(context) : null,
              shape: BoxShape.circle,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$week',
                style: TextStyle(
                  fontSize: 15,
                  letterSpacing: 0,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected
                      ? Palette.onFill
                      : Palette.label.resolveFrom(context),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// 七種預設色，最後一個是自選顏色。
class _ColorPicker extends StatelessWidget {
  const _ColorPicker({required this.selected, required this.onChanged});

  final CourseColor selected;
  final ValueChanged<CourseColor> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        for (final color in CourseColor.presets)
          Expanded(
            child: _Swatch(
              label: Strings.of(context).colorName(color),
              color: color,
              selected: color == selected,
              onTap: () => onChanged(color),
            ),
          ),
        Expanded(
          child: _Swatch(
            label: Strings.of(context).customColor,
            color: selected.isCustom ? selected : null,
            selected: selected.isCustom,
            onTap: () async {
              final picked = await pickCustomColor(context, selected);
              if (picked != null) onChanged(picked);
            },
          ),
        ),
      ],
    ),
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;

  /// 還沒選過自選色時是 null，畫成彩色圓圈。
  final CourseColor? color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = this.color;
    final ink = color?.text.resolveFrom(context);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Center(
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color?.fill.resolveFrom(context),
                gradient: color == null
                    ? SweepGradient(colors: hueColors)
                    : null,
                shape: BoxShape.circle,
                border: ink == null
                    ? null
                    : Border.all(color: ink, width: selected ? 2.5 : 1),
              ),
              child: selected
                  ? Icon(CupertinoIcons.check_mark, size: 16, color: ink)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// 詢問是否要做無法復原的動作。
Future<bool> confirmDestructive(
  BuildContext context, {
  required String message,
  required String action,
}) async {
  final confirmed = await showCupertinoModalPopup<bool>(
    context: context,
    builder: (sheet) => CupertinoActionSheet(
      message: Text(message),
      actions: [
        CupertinoActionSheetAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.pop(sheet, true),
          child: Text(action),
        ),
      ],
      cancelButton: CupertinoActionSheetAction(
        isDefaultAction: true,
        onPressed: () => Navigator.pop(sheet, false),
        child: Text(Strings.of(context).cancel),
      ),
    ),
  );
  return confirmed ?? false;
}
