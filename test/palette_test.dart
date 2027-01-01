import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schedule/model/course.dart';
import 'package:schedule/widgets/palette.dart';

void main() {
  const white = CupertinoDynamicColor.withBrightness(
    color: Palette.onFill,
    darkColor: Palette.onFill,
  );
  final pairs = <String, (CupertinoDynamicColor, CupertinoDynamicColor)>{
    '次要文字在背景上': (Palette.secondaryLabel, Palette.background),
    '次要文字在卡片上': (Palette.secondaryLabel, Palette.card),
    '連結在背景上': (Palette.link, Palette.background),
    '連結在卡片上': (Palette.link, Palette.card),
    '刪除文字在卡片上': (Palette.destructive, Palette.card),
    '今天的日期': (white, Palette.today),
    '按鈕文字': (white, Palette.buttonFill),
    for (final c in CourseColor.presets)
      '預設色 ${c.preset!.name}': (c.text, c.fill),
    for (final rgb in [
      0x000000, 0xFFFFFF, 0x808080, 0xFF0000, 0x00FF00, 0x0000FF, //
      0xFFFF00, 0x00FFFF, 0xFF00FF, 0xB8860B, 0x123456,
    ])
      '自選色 ${rgb.toRadixString(16)}': (
        CourseColor.custom(rgb).text,
        CourseColor.custom(rgb).fill,
      ),
  };

  double contrast(Color text, Color background) =>
      contrastRatio(Color.alphaBlend(text, background), background);

  pairs.forEach((name, pair) {
    final (text, background) = pair;
    test('$name：淺色和深色的對比都足夠', () {
      expect(contrast(text.color, background.color), greaterThan(4.5));
      expect(contrast(text.darkColor, background.darkColor), greaterThan(4.5));
    });
  });

  test('顏色存檔後讀回來不變', () {
    for (final color in [
      ...CourseColor.presets,
      const CourseColor.custom(0x00000F),
    ]) {
      expect(CourseColor.fromJson(color.toJson()), color);
    }
    expect(CourseColor.fromJson('unknown'), CourseColor.blue);
  });
}
