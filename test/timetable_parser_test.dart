import 'package:flutter_test/flutter_test.dart';
import 'package:schedule/import/timetable_parser.dart';
import 'package:schedule/model/weeks.dart';

List<String> parse(String page) => [
  for (final c in parseTimetable([page])) c.toString(),
];

void main() {
  group('週次', () {
    for (final (text, expected) in [
      ('1-16周', '1–16'),
      ('第1-8周,10-16周', '1–8, 10–16'),
      ('1-7周(单)', '1, 3, 5, 7'),
      ('2-8周(双)', '2, 4, 6, 8'),
      ('1,3,5-7周', '1, 3, 5–7'),
      ('第1-5周|单周', '1, 3, 5'),
      ('沒有週次', ''),
      ('1-99周', '1–30'),
    ]) {
      test(text, () => expect(formatWeekRanges(parseWeeks(text)), expected));
    }

    test('看得出每週、隔週和不規則', () {
      expect(weekStep([1, 2, 3]), 1);
      expect(weekStep([2, 4, 6]), 2);
      expect(weekStep([1, 2, 5]), isNull);
    });
  });

  test('正方新版的格子課表，一格可以有兩門課', () {
    expect(
      parse('''
<table id="kbgrid_table_0"><tr><td><span>时间段</span></td></tr>
<tr><td rowspan="4">上午</td><td><span class="festival">1</span></td>
<td id="1-1" rowspan="2" class="td_wrap">
 <div class="timetable_con text-left"><span class="title"><font>高等数学★</font></span>
  <p><span title="节/周"><span class="glyphicon"></span></span><font>(1-2节)1-16周</font></p>
  <p><span title="上课地点"><span class="glyphicon"></span></span><font>东区 教1-101</font></p>
  <p><span title="教师 "><span class="glyphicon"></span></span><font>张三</font></p></div>
</td>
<td id="3-1" rowspan="2" class="td_wrap">
 <div class="timetable_con"><span class="title"><font>大学物理○</font></span>
  <p><span title="节/周"></span><font>(1-2节)1-8周(单)</font></p>
  <p><span title="上课地点"></span><font>理学楼 203</font></p>
  <p><span title="教师"></span><font>李四</font></p></div>
 <div class="timetable_con"><span class="title"><font>线性代数</font></span>
  <p><span title="节/周"></span><font>(1-3节)9-16周</font></p></div>
</td></tr></table>'''),
      [
        '高等数学|东区 教1-101|张三|1|1-2|1–16',
        '大学物理|理学楼 203|李四|3|1-2|1, 3, 5, 7',
        '线性代数|||3|1-3|9–16',
      ],
    );
  });

  test('正方新版的列表課表', () {
    expect(
      parse('''
<table id="kblist_table"><tbody id="xq_2">
<tr><td colspan="2"><span class="week">星期二</span></td></tr>
<tr><td><span class="festival">3-4</span></td><td>
 <div class="timetable_con"><span class="title"><strong>程序设计</strong></span>
 <p><font>周数：1-16周 校区:主校区 上课地点：机房2 教师：王五</font></p></div></td></tr>
</tbody></table>'''),
      ['程序设计|机房2|王五|2|3-4|1–16'],
    );
  });

  test('強智的課表，隱藏的詳細內容和多門課', () {
    expect(
      parse('''
<table id="kbtable"><tr><th></th><th>星期一</th><th>星期二</th><th>星期三</th>
<th>星期四</th><th>星期五</th><th>星期六</th><th>星期日</th></tr>
<tr><th>第一二节</th>
<td><div class="kbcontent1">高等数学</div>
 <div class="kbcontent" style="display:none">高等数学<br/><font title='老师'>张三</font><br/>
 <font title='周次(节次)'>1-16(周)[01-02节]</font><br/><font title='教室'>教1-101</font><br/></div></td>
<td><div class="kbcontent">&nbsp;</div></td>
<td><div class="kbcontent">大学英语<br/><font title='老师'>李四</font><br/><font title='周次(节次)'>1-8(周)</font><br/>
 <font title='教室'>外语楼305</font><br/>---------------------<br/>体育<br/><font title='周次(节次)'>9-15(单周)[01-02节]</font><br/></div></td>
<td></td><td></td><td></td><td></td></tr></table>'''),
      [
        '高等数学|教1-101|张三|1|1-2|1–16',
        '大学英语|外语楼305|李四|3|1-2|1–8',
        '体育|||3|1-2|9, 11, 13, 15',
      ],
    );
  });

  test('正方舊版的課表', () {
    expect(
      parse('''
<table id="Table1"><tr><td>第1节</td><td rowspan="2">高等数学<br>周一第1,2节{第1-16周}<br>张三<br>教1-101<br><br>
大学物理<br>周一第1,2节{第2-16周|双周}<br>李四<br>教2-202</td><td>&nbsp;</td></tr></table>'''),
      [
        '高等数学|教1-101|张三|1|1-2|1–16',
        '大学物理|教2-202|李四|1|1-2|2, 4, 6, 8, 10, 12, 14, 16',
      ],
    );
  });

  test('一般表格：處理跨列，並合併上下相連的同一門課', () {
    expect(
      parse(
        '''
<table><tr><th colspan="2">節次</th><th>星期一</th><th>星期二</th><th>星期三</th><th>星期四</th><th>星期五</th></tr>
<tr><td rowspan="3">上午</td><td>第1節 08:10~09:00</td><td rowspan="2">微積分<br>王小明<br>理教201</td><td></td><td></td><td>體育<br>體育館</td><td></td></tr>
<tr><td>第2節 09:10~10:00</td><td></td><td></td><td>體育<br>體育館</td><td></td></tr>
<tr><td>第3節 10:20~11:10</td><td></td><td>普通物理<br>1-9週(單)<br>理教110</td><td></td><td></td><td></td></tr></table>''',
      ),
      [
        '微積分|理教201|王小明|1|1-2|',
        '普通物理|理教110||2|3-3|1, 3, 5, 7, 9',
        '體育|體育館||4|1-2|',
      ],
    );
  });

  test('一般表格：英文星期', () {
    expect(
      parse(
        '''
<table><tr><td></td><td>Mon</td><td>Tue</td><td>Wed</td><td>Thu</td><td>Fri</td></tr>
<tr><td>1-2</td><td></td><td></td><td></td><td></td><td>Calculus<br>Room 201</td></tr></table>''',
      ),
      ['Calculus|Room 201||5|1-2|'],
    );
  });

  test('框架裡的課表也找得到', () {
    final found = parseTimetable([
      '<html><body><p>歡迎</p></body></html>',
      '<table><tr><td id="5-3"><div class="timetable_con"><span class="title">形势与政策</span></div></td></tr></table>',
    ]);
    expect(found.single.toString(), '形势与政策|||5|3-3|');
  });

  test('登入頁和其他網頁不會被當成課表', () {
    expect(
      parse(
        '''
<form><table><tr><td>用户名</td><td><input></td></tr><tr><td>密码</td><td><input></td></tr></table></form>''',
      ),
      isEmpty,
    );
    expect(parse(''), isEmpty);
  });
}
