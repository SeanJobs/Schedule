import 'package:cupertino_ui/cupertino_ui.dart';

import '../l10n/strings.dart';
import 'palette.dart';

/// 從底部滑出的選擇面板。按「完成」才會套用，點外面或按「取消」不會改動。
Future<bool> showPickerSheet(
  BuildContext context, {
  required String title,
  required Widget child,
  ValueNotifier<bool>? valid,
}) async {
  final done = await showCupertinoModalPopup<bool>(
    context: context,
    builder: (context) =>
        _PickerSheet(title: title, valid: valid, child: child),
  );
  return done ?? false;
}

class _PickerSheet extends StatelessWidget {
  const _PickerSheet({required this.title, required this.child, this.valid});

  final String title;
  final Widget child;
  final ValueNotifier<bool>? valid;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    Widget doneButton(bool enabled) => CupertinoButton(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      onPressed: enabled ? () => Navigator.pop(context, true) : null,
      child: Text(
        strings.done,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
    final valid = this.valid;
    return CupertinoPopupSurface(
      child: ColoredBox(
        color: Palette.background.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 標題列的字固定大小，三個項目才排得下。
              MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.2,
                child: Row(
                  children: [
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(strings.cancel),
                    ),
                    Expanded(
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: CupertinoTheme.of(context)
                            .textTheme
                            .navTitleTextStyle,
                      ),
                    ),
                    if (valid == null)
                      doneButton(true)
                    else
                      ValueListenableBuilder(
                        valueListenable: valid,
                        builder: (context, ok, _) => doneButton(ok),
                      ),
                  ],
                ),
              ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// 從一串選項裡滾動選一個，回傳選到的位置；取消時回傳 null。
Future<int?> pickOne(
  BuildContext context, {
  required String title,
  required List<String> options,
  required int initial,
}) async {
  var selected = initial;
  final done = await showPickerSheet(
    context,
    title: title,
    child: SizedBox(
      height: 216,
      child: Wheel(
        options: options,
        initial: initial,
        onChanged: (i) => selected = i,
      ),
    ),
  );
  return done ? selected : null;
}

/// 滾輪選單。
class Wheel extends StatefulWidget {
  const Wheel({
    super.key,
    required this.options,
    required this.initial,
    required this.onChanged,
  });

  final List<String> options;
  final int initial;
  final ValueChanged<int> onChanged;

  @override
  State<Wheel> createState() => _WheelState();
}

class _WheelState extends State<Wheel> {
  late final _controller = FixedExtentScrollController(
    initialItem: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CupertinoPicker(
    scrollController: _controller,
    itemExtent: 36 * MediaQuery.textScalerOf(context).scale(10) / 10,
    onSelectedItemChanged: widget.onChanged,
    children: [
      for (final option in widget.options)
        Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(option, maxLines: 1),
          ),
        ),
    ],
  );
}

/// 選擇日期，取消時回傳 null。
Future<DateTime?> pickDate(
  BuildContext context, {
  required String title,
  required DateTime initial,
}) async {
  var selected = initial;
  final done = await showPickerSheet(
    context,
    title: title,
    child: SizedBox(
      height: 216,
      child: CupertinoDatePicker(
        mode: CupertinoDatePickerMode.date,
        initialDateTime: initial,
        minimumYear: 2000,
        maximumYear: 2100,
        onDateTimeChanged: (d) => selected = d,
      ),
    ),
  );
  return done ? selected : null;
}
