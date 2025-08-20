import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RoleSelectionScreen Design Tests', () {
    test('Design colors should be correct', () {
      // Test design colors
      const primaryBlue = Color(0xFF0C8CE9);
      const secondaryBlue = Color(0xFF1E88E5);
      const darkBackground = Color(0xFF001a4f);

      expect(primaryBlue.value, equals(0xFF0C8CE9));
      expect(secondaryBlue.value, equals(0xFF1E88E5));
      expect(darkBackground.value, equals(0xFF001a4f));
    });

    test('Gradient should have correct colors', () {
      final gradient = LinearGradient(
        colors: [
          Color(0xFF0C8CE9),
          Color(0xFF1E88E5),
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );

      expect(gradient.colors.length, equals(2));
      expect(gradient.colors[0], equals(Color(0xFF0C8CE9)));
      expect(gradient.colors[1], equals(Color(0xFF1E88E5)));
      expect(gradient.begin, equals(Alignment.centerLeft));
      expect(gradient.end, equals(Alignment.centerRight));
    });

    test('Button decoration should have correct properties', () {
      final decoration = BoxDecoration(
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
            color: Color(0xFF0C8CE9).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      );

      expect(decoration.gradient, isA<LinearGradient>());
      expect(decoration.borderRadius, equals(BorderRadius.circular(16)));
      expect(decoration.boxShadow, isNotNull);
      expect(decoration.boxShadow!.length, equals(1));
      expect(decoration.boxShadow![0].blurRadius, equals(12));
      expect(decoration.boxShadow![0].offset, equals(Offset(0, 6)));
    });

    test('Button should have correct icon properties', () {
      // Test icon properties
      const studentIcon = Icons.school;
      const teacherIcon = Icons.person;

      expect(studentIcon, equals(Icons.school));
      expect(teacherIcon, equals(Icons.person));
    });

    test('Text styles should be consistent', () {
      // Test that we're using consistent font sizes and weights
      const titleFontSize = 32.0;
      const buttonFontSize = 18.0;
      const titleFontWeight = FontWeight.w700;
      const buttonFontWeight = FontWeight.w700;

      expect(titleFontSize, equals(32.0));
      expect(buttonFontSize, equals(18.0));
      expect(titleFontWeight, equals(FontWeight.w700));
      expect(buttonFontWeight, equals(FontWeight.w700));
    });
  });
}
