import 'dart:convert';
import 'dart:io';

/// 存放課表的地方。測試時換成只存在記憶體裡的版本。
abstract interface class Storage {
  Future<Map<String, Object?>> load();

  /// [cloud] 為 true 時，存到會被系統備份到雲端的資料夾。
  Future<void> save(Map<String, Object?> data, {required bool cloud});
}

/// 存成 app 私人資料夾裡的 JSON 檔。
///
/// Android 只會備份 `cloud/`（見 `res/xml/data_extraction_rules.xml`），所以開關
/// 雲端備份，就是決定檔案放在 `cloud/` 還是 `local/`。
class FileStorage implements Storage {
  FileStorage(this.root);

  final Directory root;

  File get _cloud => File('${root.path}/cloud/schedule.json');
  File get _local => File('${root.path}/local/schedule.json');

  /// 不含課表的內容。關掉備份後留下它，下次備份就會蓋掉雲端的舊課表。
  static const _empty = '{}';

  @override
  Future<Map<String, Object?>> load() async {
    for (final file in [_local, _cloud]) {
      if (!file.existsSync()) continue;
      try {
        return jsonDecode(await file.readAsString()) as Map<String, Object?>;
      } on Object {
        // 檔案壞掉時留一份下來，不要直接被新資料蓋掉。
        await file.rename('${file.path}.broken');
      }
    }
    return {};
  }

  @override
  Future<void> save(Map<String, Object?> data, {required bool cloud}) async {
    final text = jsonEncode(data);
    if (cloud) {
      await _write(_cloud, text);
      if (_local.existsSync()) await _local.delete();
    } else {
      await _write(_local, text);
      if (_cloud.existsSync() && await _cloud.readAsString() != _empty) {
        await _write(_cloud, _empty);
      }
    }
  }

  /// 先寫到暫存檔再改名，中途斷電也不會留下寫到一半的課表。
  Future<void> _write(File file, String text) async {
    await file.parent.create(recursive: true);
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(text, flush: true);
    await temp.rename(file.path);
  }
}

class MemoryStorage implements Storage {
  MemoryStorage([this.data = const {}]);

  Map<String, Object?> data;
  bool? savedToCloud;

  @override
  Future<Map<String, Object?>> load() async => data;

  @override
  Future<void> save(Map<String, Object?> data, {required bool cloud}) async {
    this.data = jsonDecode(jsonEncode(data)) as Map<String, Object?>;
    savedToCloud = cloud;
  }
}
