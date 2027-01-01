import 'package:cupertino_ui/cupertino_ui.dart';

import '../l10n/strings.dart';
import '../model/periods.dart';
import '../store/app_store.dart';
import '../widgets/info_tile.dart';
import '../widgets/palette.dart';
import '../widgets/picker_sheet.dart';

/// 設定一天幾節，以及每一節從幾點到幾點。
class PeriodsPage extends StatefulWidget {
  const PeriodsPage({super.key});

  @override
  State<PeriodsPage> createState() => _PeriodsPageState();
}

class _PeriodsPageState extends State<PeriodsPage> {
  int? _classMinutes;
  int _breakMinutes = 10;

  Future<void> _pickMinutes({
    required String title,
    required List<int> choices,
    required int current,
    required ValueChanged<int> onPicked,
  }) async {
    final strings = Strings.of(context);
    final initial = choices.indexOf(current);
    final picked = await pickOne(
      context,
      title: title,
      options: [for (final m in choices) strings.minutes(m)],
      initial: initial < 0 ? 0 : initial,
    );
    if (picked != null) setState(() => onPicked(choices[picked]));
  }

  void _apply(AppStore store, int classMinutes) {
    final strings = Strings.of(context);
    final filled = autoFillPeriods(
      store.periods,
      classMinutes: classMinutes,
      breakMinutes: _breakMinutes,
    );
    if (filled != null) {
      store.setPeriods(filled);
      return;
    }
    showCupertinoDialog<void>(
      context: context,
      builder: (dialog) => CupertinoAlertDialog(
        title: Text(strings.autoFillFailed),
        content: Text(strings.autoFillFailedBody),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(dialog),
            child: Text(strings.ok),
          ),
        ],
      ),
    );
  }

  Future<void> _editPeriod(AppStore store, int index) async {
    final strings = Strings.of(context);
    var start = store.periods[index].start;
    var end = store.periods[index].end;
    final valid = ValueNotifier(true);
    List<Period> edited() => [
      for (final (i, p) in store.periods.indexed)
        i == index ? Period(start, end) : p,
    ];
    void check() => valid.value = periodsAreValid(edited());

    Widget wheel(int count, int initial, ValueChanged<int> onChanged) =>
        Expanded(
          child: Wheel(
            options: [
              for (var i = 0; i < count; i++) i.toString().padLeft(2, '0'),
            ],
            initial: initial,
            onChanged: (i) {
              onChanged(i);
              check();
            },
          ),
        );

    final done = await showPickerSheet(
      context,
      title: strings.period(index + 1),
      valid: valid,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 216,
            child: Row(
              children: [
                wheel(24, start ~/ 60, (h) => start = h * 60 + start % 60),
                const Text(':'),
                wheel(60, start % 60, (m) => start = start ~/ 60 * 60 + m),
                const Text('–'),
                wheel(24, end ~/ 60, (h) => end = h * 60 + end % 60),
                const Text(':'),
                wheel(60, end % 60, (m) => end = end ~/ 60 * 60 + m),
              ],
            ),
          ),
          ValueListenableBuilder(
            valueListenable: valid,
            builder: (context, ok, _) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Visibility.maintain(
                visible: !ok,
                child: Text(
                  strings.invalidTime,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    letterSpacing: 0,
                    color: Palette.destructive.resolveFrom(context),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    if (done) store.setPeriods(edited());
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final strings = Strings.of(context);
    final periods = store.periods;
    final classMinutes = _classMinutes ?? periods.first.minutes;
    final canAdd =
        resizePeriods(periods, periods.length + 1).length > periods.length;
    final canRemove =
        periods.length > 1 && periods.length > store.lastUsedPeriod;

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        transitionBetweenRoutes: false,
        previousPageTitle: strings.settingsTab,
        middle: Text(strings.classTimes),
      ),
      child: ListView(
        children: [
          CupertinoListSection.insetGrouped(
            hasLeading: false,
            children: [
              InfoTile(
                title: strings.periodsPerDay,
                info: '${periods.length}',
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _StepButton(
                      icon: CupertinoIcons.minus,
                      label: strings.removePeriod,
                      onPressed: canRemove
                          ? () => store.setPeriods(
                              resizePeriods(periods, periods.length - 1),
                            )
                          : null,
                    ),
                    _StepButton(
                      icon: CupertinoIcons.plus,
                      label: strings.addPeriod,
                      onPressed: canAdd
                          ? () => store.setPeriods(
                              resizePeriods(periods, periods.length + 1),
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
          CupertinoListSection.insetGrouped(
            hasLeading: false,
            header: Text(strings.autoFill),
            footer: Text(
              strings.autoFillNote,
              style: TextStyle(
                fontSize: 13,
                letterSpacing: 0,
                color: Palette.secondaryLabel.resolveFrom(context),
              ),
            ),
            children: [
              InfoTile(
                title: strings.classLength,
                info: strings.minutes(classMinutes),
                onTap: () => _pickMinutes(
                  title: strings.classLength,
                  choices: [for (var m = 30; m <= 120; m += 5) m],
                  current: classMinutes,
                  onPicked: (m) => _classMinutes = m,
                ),
              ),
              InfoTile(
                title: strings.breakLength,
                info: strings.minutes(_breakMinutes),
                onTap: () => _pickMinutes(
                  title: strings.breakLength,
                  choices: [for (var m = 0; m <= 30; m += 5) m],
                  current: _breakMinutes,
                  onPicked: (m) => _breakMinutes = m,
                ),
              ),
              CupertinoListTile(
                title: Text(
                  strings.applyToAll,
                  style: TextStyle(color: Palette.link.resolveFrom(context)),
                ),
                onTap: () => _apply(store, classMinutes),
              ),
            ],
          ),
          for (final part in dayPartsOf(periods))
            CupertinoListSection.insetGrouped(
              hasLeading: false,
              header: Text(strings.dayPart(part.kind)),
              children: [
                for (var n = part.firstPeriod; n <= part.lastPeriod; n++)
                  InfoTile(
                    title: strings.period(n),
                    info:
                        '${periods[n - 1].startText} – ${periods[n - 1].endText}',
                    onTap: () => _editPeriod(store, n - 1),
                  ),
              ],
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => CupertinoButton(
    padding: EdgeInsets.zero,
    minimumSize: const Size(44, 44),
    onPressed: onPressed,
    child: Icon(icon, size: 20, semanticLabel: label),
  );
}
