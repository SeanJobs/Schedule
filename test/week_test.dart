import 'package:flutter_test/flutter_test.dart';
import 'package:schedule/week.dart';

void main() {
  test('跨年的那一週會從前一年的星期一開始', () {
    final days = weekOf(DateTime(2027, 1, 1, 23, 59));
    expect(days, hasLength(7));
    expect(days.first, DateTime(2026, 12, 28));
    expect(days.last, DateTime(2027, 1, 3));
  });

  test('星期一和星期日都算在同一週', () {
    expect(weekOf(DateTime(2026, 12, 28)), weekOf(DateTime(2027, 1, 3)));
  });
}
