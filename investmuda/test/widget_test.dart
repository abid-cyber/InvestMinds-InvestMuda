import 'package:flutter_test/flutter_test.dart';
import 'package:investmuda/main.dart';

void main() {
  testWidgets('App renders login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const InvestMudaApp());

    // Verify the login screen is displayed
    expect(find.text('InvestMuda'), findsOneWidget);
    expect(find.text('Masuk'), findsWidgets);
  });
}
