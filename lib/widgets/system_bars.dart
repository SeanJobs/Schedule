import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

/// 讓狀態列和系統導覽列的圖示顏色跟著目前的主題。
class SystemBars extends StatelessWidget {
  const SystemBars({
    super.key,
    this.protectNavigation = true,
    required this.child,
  });

  /// 用三個按鍵導覽時，是否由系統替按鍵加上半透明底。底部已經有分頁列時不需要。
  final bool protectNavigation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final icons = CupertinoTheme.brightnessOf(context) == Brightness.dark
        ? Brightness.light
        : Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarIconBrightness: icons,
        systemNavigationBarColor: const Color(0x00000000),
        systemNavigationBarIconBrightness: icons,
        systemNavigationBarContrastEnforced: protectNavigation,
      ),
      child: child,
    );
  }
}
