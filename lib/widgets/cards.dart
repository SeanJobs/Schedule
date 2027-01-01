import 'package:cupertino_ui/cupertino_ui.dart';

import 'layout.dart';
import 'palette.dart';

/// 有標題、說明和按鈕的圓角卡片。
class MessageCard extends StatelessWidget {
  const MessageCard({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
  });

  final String title;
  final String body;
  final List<Widget> actions;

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
            title,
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
            body,
            style: TextStyle(
              fontSize: 15,
              height: 1.4,
              letterSpacing: 0,
              color: Palette.secondaryLabel.resolveFrom(context),
            ),
          ),
          for (final action in actions) ...[const SizedBox(height: 12), action],
        ],
      ),
    );
  }
}

/// 主要操作用的藍色膠囊按鈕；[filled] 為 false 時是次要的淡色按鈕。
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.filled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return CupertinoButton(
      color: filled ? Palette.buttonFill : Palette.subtleFill,
      disabledColor: Palette.subtleFill,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      borderRadius: const BorderRadius.all(Radius.circular(100)),
      onPressed: onPressed,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 17,
          letterSpacing: 0,
          fontWeight: FontWeight.w600,
          color: !enabled
              ? Palette.secondaryLabel.resolveFrom(context)
              : filled
              ? Palette.onFill
              : Palette.link.resolveFrom(context),
        ),
      ),
    );
  }
}
