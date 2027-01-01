import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import 'palette.dart';
import 'week_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // 讓畫面延伸到系統導覽列底下，舊版 Android 才不會在底部留一條黑邊。
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const ScheduleApp());
}

class ScheduleApp extends StatelessWidget {
  const ScheduleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      title: '課程表',
      debugShowCheckedModeBanner: false,
      // 指定繁體中文，系統才會選用正確的漢字字形。
      locale: Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      supportedLocales: [
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      ],
      localizationsDelegates: GlobalCupertinoLocalizations.delegates,
      // 不指定 brightness，才會跟著手機的淺色或深色模式切換。
      theme: CupertinoThemeData(
        primaryColor: Palette.link,
        scaffoldBackgroundColor: Palette.background,
      ),
      home: WeekPage(),
    );
  }
}
