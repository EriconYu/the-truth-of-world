import 'package:flutter_test/flutter_test.dart';
import 'package:bazi_calendar/main.dart';

void main() {
  testWidgets('shows the bazi input page', (tester) async {
    await tester.pumpWidget(const BaziApp());
    expect(find.text('输入时间，查看你的四柱。'), findsOneWidget);
    expect(find.text('出生信息'), findsOneWidget);
  });
}
