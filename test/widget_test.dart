import 'package:flutter_test/flutter_test.dart';
import 'package:one_line_diary/main.dart';

void main() {
  testWidgets('App launches', (WidgetTester tester) async {
    await tester.pumpWidget(const OneDiaryApp());
    expect(find.text('한 줄 일기'), findsOneWidget);
  });
}
