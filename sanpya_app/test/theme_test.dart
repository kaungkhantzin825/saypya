import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sanpya_app/core/constants.dart';
import 'package:sanpya_app/core/theme.dart';

/// Relative luminance per WCAG 2.1, from the sRGB channels.
double _luminance(Color color) {
  final argb = color.toARGB32();
  double channel(int value) {
    final c = value / 255.0;
    return c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel((argb >> 16) & 0xFF) +
      0.7152 * channel((argb >> 8) & 0xFF) +
      0.0722 * channel(argb & 0xFF);
}

/// WCAG contrast ratio between two opaque colours.
double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  // Never let a test hit the network for a font.
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  final theme = AppTheme.lightTheme;

  group('AppTheme — Material 3', () {
    test('opts into Material 3', () {
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
    });

    test('primary/onPrimary clears the WCAG AA 4.5:1 floor', () {
      expect(theme.colorScheme.primary, AppConstants.tealDeep);
      expect(theme.colorScheme.onPrimary, Colors.white);
      expect(
        _contrast(theme.colorScheme.onPrimary, theme.colorScheme.primary),
        greaterThanOrEqualTo(4.5),
        reason: 'white on the primary fill must be readable as normal text',
      );
    });

    test('onSecondary is dark, because cyan cannot carry white text', () {
      expect(
        _contrast(theme.colorScheme.onSecondary, theme.colorScheme.secondary),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('body text on the scaffold clears 4.5:1', () {
      expect(
        _contrast(theme.colorScheme.onSurface, theme.scaffoldBackgroundColor),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(
          theme.colorScheme.onSurfaceVariant,
          theme.colorScheme.surface,
        ),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('exposes the M3 surface-container and outline roles', () {
      expect(theme.colorScheme.surfaceContainerLow,
          AppConstants.surfaceContainerLow);
      expect(theme.colorScheme.surfaceContainerHigh,
          AppConstants.surfaceContainerHigh);
      expect(theme.colorScheme.outlineVariant, AppConstants.outlineVariant);
    });

    test('buttons use the M3 stadium shape', () {
      final shape = theme.filledButtonTheme.style?.shape?.resolve({});
      expect(shape, isA<StadiumBorder>());
    });

    test('every button meets the 48dp minimum touch target', () {
      for (final size in [
        theme.filledButtonTheme.style?.minimumSize?.resolve({}),
        theme.elevatedButtonTheme.style?.minimumSize?.resolve({}),
        theme.outlinedButtonTheme.style?.minimumSize?.resolve({}),
      ]) {
        expect(size?.height, greaterThanOrEqualTo(AppConstants.minTouchTarget));
      }
    });

    test('headings carry no negative letter spacing (Myanmar safety)', () {
      // Negative tracking collides stacked Myanmar diacritics.
      for (final style in [
        theme.textTheme.headlineLarge,
        theme.textTheme.headlineMedium,
        theme.textTheme.headlineSmall,
        theme.textTheme.titleLarge,
        theme.textTheme.titleMedium,
      ]) {
        expect(style?.letterSpacing ?? 0, greaterThanOrEqualTo(0));
      }
    });

    test('the type scale is Poppins', () {
      expect(theme.textTheme.bodyMedium?.fontFamily, contains('Poppins'));
    });

    test('input fields are outlined and rounded on the M3 medium shape', () {
      final border = theme.inputDecorationTheme.border;
      expect(border, isA<OutlineInputBorder>());
      expect((border! as OutlineInputBorder).borderRadius,
          BorderRadius.circular(AppConstants.radiusMd));
    });

    test('cards use the large shape and a hairline outline', () {
      final shape = theme.cardTheme.shape;
      expect(shape, isA<RoundedRectangleBorder>());
      expect((shape! as RoundedRectangleBorder).side.color,
          AppConstants.outlineVariant);
    });

    test('darkTheme mirrors lightTheme so dark mode cannot break the palette',
        () {
      expect(AppTheme.darkTheme.useMaterial3, isTrue);
      expect(AppTheme.darkTheme.colorScheme.brightness, Brightness.light);
      expect(AppTheme.darkTheme.scaffoldBackgroundColor,
          AppTheme.lightTheme.scaffoldBackgroundColor);
    });
  });
}
