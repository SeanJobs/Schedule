import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schedule/course.dart';
import 'package:schedule/palette.dart';

double _contrast(Color text, Color background) {
  final a = Color.alphaBlend(text, background).computeLuminance();
  final b = background.computeLuminance();
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
}

void main() {
  const white = CupertinoDynamicColor.withBrightness(
    color: Palette.onFill,
    darkColor: Palette.onFill,
  );
  final pairs = <String, (CupertinoDynamicColor, CupertinoDynamicColor)>{
    '次要文字在背景上': (Palette.secondaryLabel, Palette.background),
    '次要文字在卡片上': (Palette.secondaryLabel, Palette.card),
    '連結在背景上': (Palette.link, Palette.background),
    '今天的日期': (white, Palette.today),
    '按鈕文字': (white, Palette.buttonFill),
    for (final c in CourseColor.values) '課程 ${c.name}': (c.text, c.fill),
  };

  pairs.forEach((name, pair) {
    final (text, background) = pair;
    test('$name：淺色和深色的對比都足夠', () {
      expect(
        _contrast(text.color, background.color),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(text.darkColor, background.darkColor),
        greaterThanOrEqualTo(4.5),
      );
    });
  });

  test('範例課程彼此沒有衝堂，也都在一天的節數內', () {
    final taken = <(int, int)>{};
    for (final c in sampleCourses) {
      for (var p = c.firstPeriod; p <= c.lastPeriod; p++) {
        expect(taken.add((c.weekday, p)), isTrue, reason: '${c.name} 第$p節');
        expect(p, lessThanOrEqualTo(dayParts.last.lastPeriod));
      }
    }
  });
}
