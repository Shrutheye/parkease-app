import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parkease_app/shared/widgets/custom_button.dart';

void main() {
  group('CustomButton', () {
    testWidgets('renders text correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomButton(
              text: 'Press Me',
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.text('Press Me'), findsOneWidget);
    });

    testWidgets('shows loading indicator when isLoading is true', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomButton(
              text: 'Press Me',
              isLoading: true,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Press Me'), findsNothing);
    });
  });
}
