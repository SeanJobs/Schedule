import 'package:cupertino_ui/cupertino_ui.dart';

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

  /// 紅色只用來表示「今天」。
  static const today = CupertinoDynamicColor.withBrightness(
    color: Color(0xFFDE332A),
    darkColor: Color(0xFFD83B31),
  );
  static const link = CupertinoDynamicColor.withBrightness(
    color: Color(0xFF0062CE),
    darkColor: Color(0xFF3F9EFF),
  );
  static const buttonFill = CupertinoDynamicColor.withBrightness(
    color: Color(0xFF0071EC),
    darkColor: Color(0xFF0974DF),
  );
  static const onFill = Color(0xFFFFFFFF);
}

/// 課程色塊的配色：淡底色配同色系的深色文字，深色模式則相反。
enum CourseColor {
  blue(0xFFD6ECFF, 0xFF005CAD, 0xFF153A58, 0xFF5CB8FF),
  orange(0xFFFFEDDD, 0xFF8F4F16, 0xFF573B23, 0xFFFFA056),
  green(0xFFDFF6E4, 0xFF1D6D31, 0xFF214B2D, 0xFF4AD968),
  purple(0xFFF7DEFA, 0xFF9423A4, 0xFF4E2255, 0xFFEA8DFF),
  pink(0xFFFFDDE4, 0xFFAD1F3A, 0xFF57232F, 0xFFFF8AC4),
  teal(0xFFD6F5F7, 0xFF006970, 0xFF154B50, 0xFF3BDDEC),
  indigo(0xFFE6E4FD, 0xFF5046C9, 0xFF313558, 0xFFA7AAFF);

  const CourseColor(this._fill, this._text, this._darkFill, this._darkText);

  final int _fill;
  final int _text;
  final int _darkFill;
  final int _darkText;

  CupertinoDynamicColor get fill => CupertinoDynamicColor.withBrightness(
    color: Color(_fill),
    darkColor: Color(_darkFill),
  );

  CupertinoDynamicColor get text => CupertinoDynamicColor.withBrightness(
    color: Color(_text),
    darkColor: Color(_darkText),
  );
}
