import 'package:cupertino_ui/cupertino_ui.dart';

import '../model/course.dart';

/// 整個 app 的顏色，每個都有淺色和深色兩種。
///
/// 文字和底色的對比都在 4.5:1 以上，`test/palette_test.dart` 會檢查。
abstract final class Palette {
  static const background = CupertinoDynamicColor.withBrightness(
    color: Color(0xFFF2F2F7),
    darkColor: Color(0xFF000000),
  );
  static const card = CupertinoDynamicColor.withBrightness(
    color: Color(0xFFFFFFFF),
    darkColor: Color(0xFF1C1C1E),
  );

  /// 浮在畫面上的小氣泡。
  static const elevated = CupertinoDynamicColor.withBrightness(
    color: Color(0xFFFFFFFF),
    darkColor: Color(0xFF3A3A3C),
  );
  static const label = CupertinoDynamicColor.withBrightness(
    color: Color(0xFF000000),
    darkColor: Color(0xFFFFFFFF),
  );
  static const secondaryLabel = CupertinoDynamicColor.withBrightness(
    color: Color(0xBA3C3C43),
    darkColor: Color(0x99EBEBF5),
  );
  static const separator = CupertinoDynamicColor.withBrightness(
    color: Color(0x2E3C3C43),
    darkColor: Color(0x80545458),
  );

  /// 今天那一欄的淡底色。
  static const todayColumn = CupertinoDynamicColor.withBrightness(
    color: Color(0x12787880),
    darkColor: Color(0x29787880),
  );

  /// 今天的日期，和按鈕用同一種藍色。
  static const today = buttonFill;

  /// 刪除之類的操作和錯誤訊息。
  static const destructive = CupertinoDynamicColor.withBrightness(
    color: Color(0xFFC8261D),
    darkColor: Color(0xFFFF6961),
  );
  static const link = CupertinoDynamicColor.withBrightness(
    color: Color(0xFF0062CE),
    darkColor: Color(0xFF3F9EFF),
  );
  static const buttonFill = CupertinoDynamicColor.withBrightness(
    color: Color(0xFF0071EC),
    darkColor: Color(0xFF0974DF),
  );

  /// 次要按鈕和未選取項目的淡底色。
  static const subtleFill = CupertinoDynamicColor.withBrightness(
    color: Color(0x1A787880),
    darkColor: Color(0x3D787880),
  );
  static const onFill = Color(0xFFFFFFFF);
}

/// 課程色塊的配色：淡底色配同色系的深色文字，深色模式則相反。
extension CourseColors on CourseColor {
  CupertinoDynamicColor get fill => _style.fill;
  CupertinoDynamicColor get text => _style.text;

  /// 調色用的原色：自選色本身，或預設色的文字色。
  Color get seed => isCustom ? Color(0xFF000000 | rgb!) : _style.text.color;

  CourseStyle get _style => switch (preset) {
    PresetColor.blue => _blue,
    PresetColor.orange => _orange,
    PresetColor.green => _green,
    PresetColor.purple => _purple,
    PresetColor.pink => _pink,
    PresetColor.teal => _teal,
    PresetColor.indigo => _indigo,
    null => _custom[rgb!] ??= CourseStyle.from(Color(0xFF000000 | rgb!)),
  };

  static final _blue = _pair(0xFFD6ECFF, 0xFF005CAD, 0xFF153A58, 0xFF5CB8FF);
  static final _orange = _pair(0xFFFFEDDD, 0xFF8F4F16, 0xFF573B23, 0xFFFFA056);
  static final _green = _pair(0xFFDFF6E4, 0xFF1D6D31, 0xFF214B2D, 0xFF4AD968);
  static final _purple = _pair(0xFFF7DEFA, 0xFF9423A4, 0xFF4E2255, 0xFFEA8DFF);
  static final _pink = _pair(0xFFFFDDE4, 0xFFAD1F3A, 0xFF57232F, 0xFFFF8AC4);
  static final _teal = _pair(0xFFD6F5F7, 0xFF006970, 0xFF154B50, 0xFF3BDDEC);
  static final _indigo = _pair(0xFFE6E4FD, 0xFF5046C9, 0xFF313558, 0xFFA7AAFF);

  /// 算過的自選色，避免每次畫面更新都重算。
  static final _custom = <int, CourseStyle>{};

  static CourseStyle _pair(int fill, int text, int darkFill, int darkText) =>
      CourseStyle(
        fill: CupertinoDynamicColor.withBrightness(
          color: Color(fill),
          darkColor: Color(darkFill),
        ),
        text: CupertinoDynamicColor.withBrightness(
          color: Color(text),
          darkColor: Color(darkText),
        ),
      );
}

/// 一個課程色塊的底色和文字色。
class CourseStyle {
  const CourseStyle({required this.fill, required this.text});

  /// 從任意顏色推算配色，並把文字調深或調淺到看得清楚為止。
  factory CourseStyle.from(Color seed) {
    const white = Color(0xFFFFFFFF);
    const black = Color(0xFF000000);
    final fill = Color.lerp(white, seed, 0.2)!;
    final darkFill = Color.lerp(const Color(0xFF1C1C1E), seed, 0.28)!;
    return CourseStyle(
      fill: CupertinoDynamicColor.withBrightness(
        color: fill,
        darkColor: darkFill,
      ),
      text: CupertinoDynamicColor.withBrightness(
        color: _readable(seed, on: fill, toward: black),
        darkColor: _readable(seed, on: darkFill, toward: white),
      ),
    );
  }

  final CupertinoDynamicColor fill;
  final CupertinoDynamicColor text;

  static Color _readable(
    Color seed, {
    required Color on,
    required Color toward,
  }) {
    for (var mix = 0.0; mix < 1; mix += 0.04) {
      final color = Color.lerp(seed, toward, mix)!;
      if (contrastRatio(color, on) >= 5) return color;
    }
    return toward;
  }
}

/// 兩個不透明顏色的對比，從 1 到 21。一般文字至少要 4.5。
double contrastRatio(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}
