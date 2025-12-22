// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:expensetracker/main.dart';

void main() {
  testWidgets('Login screen loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    
    // Wait for animations and layout
    await tester.pumpAndSettle();

    // Verify that the login screen is shown
    expect(find.text('ExpenseTracker'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    
    // Verify counter text is NOT found (sanity check)
    expect(find.text('0'), findsNothing);
  });
}