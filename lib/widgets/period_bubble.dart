import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../l10n/strings.dart';
import '../model/periods.dart';
import 'palette.dart';

/// 在節數旁邊跳出小小的氣泡，顯示那一節從幾點到幾點。點任何地方就會關閉。
Future<void> showPeriodBubble(
  BuildContext context, {
  required Rect anchor,
  required int number,
  required Period period,
}) => Navigator.of(context, rootNavigator: true).push(
  RawDialogRoute<void>(
    barrierColor: const Color(0x00000000),
    barrierDismissible: true,
    barrierLabel: Strings.of(context).close,
    transitionDuration: const Duration(milliseconds: 150),
    transitionBuilder: (context, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
    pageBuilder: (context, _, _) => CustomSingleChildLayout(
      delegate: _BesideAnchor(anchor, MediaQuery.paddingOf(context)),
      child: _Bubble(number: number, period: period),
    ),
  ),
);

/// 放在節數右邊，上下置中，並且不超出螢幕。
class _BesideAnchor extends SingleChildLayoutDelegate {
  _BesideAnchor(this.anchor, this.safeArea);

  final Rect anchor;
  final EdgeInsets safeArea;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size child) {
    final top = safeArea.top + 8;
    final bottom = math.max(
      top,
      size.height - safeArea.bottom - 8 - child.height,
    );
    return Offset(
      math.min(anchor.right + 2, math.max(0, size.width - child.width - 8)),
      (anchor.center.dy - child.height / 2).clamp(top, bottom),
    );
  }

  @override
  bool shouldRelayout(_BesideAnchor old) =>
      old.anchor != anchor || old.safeArea != safeArea;
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.number, required this.period});

  final int number;
  final Period period;

  @override
  Widget build(BuildContext context) {
    final time = '${period.startText} – ${period.endText}';
    return Semantics(
      container: true,
      liveRegion: true,
      label: '${Strings.of(context).period(number)}, $time',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Palette.elevated.resolveFrom(context),
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 16,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            time,
            style: TextStyle(
              inherit: false,
              fontFamily: CupertinoTheme.of(context)
                  .textTheme
                  .textStyle
                  .fontFamily,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: Palette.label.resolveFrom(context),
            ),
          ),
        ),
      ),
    );
  }
}
