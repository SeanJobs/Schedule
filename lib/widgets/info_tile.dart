import 'package:cupertino_ui/cupertino_ui.dart';

import 'palette.dart';

/// 左邊名稱、右邊目前數值的清單項目。字放大時數值改放到名稱下面。
class InfoTile extends StatelessWidget {
  const InfoTile({
    super.key,
    required this.title,
    required this.info,
    this.trailing = const CupertinoListTileChevron(),
    this.onTap,
  });

  final String title;
  final String info;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final stacked = MediaQuery.textScalerOf(context).scale(10) > 12.5;
    final value = Text(
      info,
      maxLines: stacked ? 2 : 1,
      style: TextStyle(color: Palette.secondaryLabel.resolveFrom(context)),
    );
    return CupertinoListTile(
      title: Text(title, maxLines: stacked ? 2 : 1),
      subtitle: stacked ? value : null,
      additionalInfo: stacked ? null : value,
      trailing: trailing,
      onTap: onTap,
    );
  }
}
