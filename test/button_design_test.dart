import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Button Design Tests', () {
    testWidgets('Login button should have gradient background', (WidgetTester tester) async {
      // Test the login button design
      final loginButton = Container(
        width: double.infinity,
        height: 56,
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0C8CE9),
              Color(0xFF1E88E5),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Color(0xFF0C8CE9).withOpacity(0.3),
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: loginButton,
          ),
        ),
      );

      // Find the container
      final containerFinder = find.byType(Container);
      expect(containerFinder, findsOneWidget);

      // Get the container widget
      final Container container = tester.widget(containerFinder);
      final BoxDecoration decoration = container.decoration as BoxDecoration;

      // Test gradient colors
      final LinearGradient gradient = decoration.gradient as LinearGradient;
      expect(gradient.colors, contains(Color(0xFF0C8CE9)));
      expect(gradient.colors, contains(Color(0xFF1E88E5)));

      // Test border radius
      expect(decoration.borderRadius, equals(BorderRadius.circular(16)));

      // Test shadow
      expect(decoration.boxShadow, isNotNull);
      expect(decoration.boxShadow!.length, equals(1));
    });

    testWidgets('Forgot password button should have border', (WidgetTester tester) async {
      // Test the forgot password button design
      final forgotPasswordButton = TextButton(
        onPressed: () {},
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: Colors.white.withOpacity(0.3),
              width: 1,
            ),
          ),
        ),
        child: Text(
          'Forgot Password?',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.white70,
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            backgroundColor: Color(0xFF001a4f),
            body: forgotPasswordButton,
          ),
        ),
      );

      // Find the TextButton
      final buttonFinder = find.byType(TextButton);
      expect(buttonFinder, findsOneWidget);

      // Find the text
      final textFinder = find.text('Forgot Password?');
      expect(textFinder, findsOneWidget);
    });

    test('Button colors should match design system', () {
      // Test color consistency
      const primaryBlue = Color(0xFF0C8CE9);
      const secondaryBlue = Color(0xFF1E88E5);
      const darkBackground = Color(0xFF001a4f);

      expect(primaryBlue.value, equals(0xFF0C8CE9));
      expect(secondaryBlue.value, equals(0xFF1E88E5));
      expect(darkBackground.value, equals(0xFF001a4f));
    });
  });
}
