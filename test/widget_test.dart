import 'package:flutter_test/flutter_test.dart';
import 'package:habitkit/main.dart';

void main() {
  testWidgets('App launches', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitKitApp());
    expect(find.text('HabitKit'), findsOneWidget);
  });
}
