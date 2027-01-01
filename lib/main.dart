import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'store/app_store.dart';
import 'store/storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 讓畫面延伸到系統導覽列底下，舊版 Android 才不會在底部留一條黑邊。
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge).ignore();
  final folder = await getApplicationSupportDirectory();
  final store = AppStore(FileStorage(Directory(folder.path)));
  await store.load();
  runApp(ScheduleApp(store: store));
}
