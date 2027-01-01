import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'week_page.dart';

void main() => runApp(const ScheduleApp());

class ScheduleApp extends StatelessWidget {
  const ScheduleApp({super.key});

  static const _seed = Color(0xFF3F6DB5);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '課程表',
      debugShowCheckedModeBanner: false,
      // 指定繁體中文，系統才會選用正確的漢字字形。
      locale: const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      supportedLocales: const [
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      ],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: _seed)),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: Brightness.dark,
        ),
      ),
      home: WeekPage(today: DateTime.now()),
    );
  }
}
