import 'package:cupertino_ui/cupertino_ui.dart';

import 'l10n/strings.dart';
import 'pages/home_page.dart';
import 'store/app_store.dart';
import 'widgets/palette.dart';
import 'widgets/system_bars.dart';

class ScheduleApp extends StatelessWidget {
  const ScheduleApp({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      store: store,
      child: Builder(
        builder: (context) => CupertinoApp(
          onGenerateTitle: (context) => Strings.of(context).appName,
          debugShowCheckedModeBanner: false,
          // 不指定 locale，就會跟著系統語言。
          supportedLocales: Strings.supportedLocales,
          localeListResolutionCallback: Strings.resolve,
          localizationsDelegates: const [
            Strings.delegate,
            ...GlobalCupertinoLocalizations.delegates,
          ],
          theme: CupertinoThemeData(
            // null 代表跟著系統的淺色或深色模式。
            brightness: switch (AppScope.of(context).theme) {
              ThemeChoice.system => null,
              ThemeChoice.light => Brightness.light,
              ThemeChoice.dark => Brightness.dark,
            },
            primaryColor: Palette.link,
            scaffoldBackgroundColor: Palette.background,
          ),
          builder: (context, child) => SystemBars(child: child!),
          home: const HomePage(),
        ),
      ),
    );
  }
}
