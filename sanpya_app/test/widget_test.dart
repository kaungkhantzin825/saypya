import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sanpya_app/core/constants.dart';
import 'package:sanpya_app/core/theme.dart';
import 'package:sanpya_app/widgets/glass_bottom_nav.dart';
import 'package:sanpya_app/widgets/glass_card.dart';
import 'package:sanpya_app/widgets/gradient_button.dart';
import 'package:sanpya_app/widgets/stat_card.dart';
import 'package:sanpya_app/widgets/state_views.dart';

/// Pumps [child] inside the real app theme, on a phone-sized surface.
Future<void> pumpThemed(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    // Swallow haptic/feedback platform calls so they cannot fail a test.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async => null);
  });

  group('GradientButton', () {
    testWidgets('renders its label and fires onPressed', (tester) async {
      var taps = 0;
      await pumpThemed(
        tester,
        GradientButton(label: 'Sign In', onPressed: () => taps++),
      );

      expect(find.text('Sign In'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      await tester.tap(find.byType(GradientButton));
      expect(taps, 1);
    });

    testWidgets('shows a spinner and blocks taps while loading', (tester) async {
      var taps = 0;
      await pumpThemed(
        tester,
        GradientButton(label: 'Sign In', loading: true, onPressed: () => taps++),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(GradientButton), warnIfMissed: false);
      expect(taps, 0);
    });

    testWidgets('is disabled when onPressed is null', (tester) async {
      await pumpThemed(tester, const GradientButton(label: 'Go', onPressed: null));
      final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(button.onPressed, isNull);
    });

    testWidgets('never renders shorter than the 48dp touch target',
        (tester) async {
      await pumpThemed(
        tester,
        GradientButton(label: 'Tiny', height: 20, onPressed: () {}),
      );
      final size = tester.getSize(find.byType(GradientButton));
      expect(size.height, greaterThanOrEqualTo(AppConstants.minTouchTarget));
    });
  });

  group('GlassCard', () {
    testWidgets('renders its child on an opaque surface', (tester) async {
      await pumpThemed(
        tester,
        const GlassCard(child: Text('inside')),
      );

      expect(find.text('inside'), findsOneWidget);
      final container = tester.widget<Container>(find.byType(Container).first);
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, AppConstants.cardDark);
      expect(decoration.borderRadius, BorderRadius.circular(AppConstants.radiusLg));
    });
  });

  group('StatCard', () {
    testWidgets('renders the value and the caption', (tester) async {
      await pumpThemed(
        tester,
        const StatCard(title: 'Enrolled', value: '4', icon: Icons.school),
      );

      expect(find.text('4'), findsOneWidget);
      expect(find.text('Enrolled'), findsOneWidget);
      expect(find.byIcon(Icons.school), findsOneWidget);
    });
  });

  group('state views', () {
    testWidgets('LoadingView shows an optional caption', (tester) async {
      await pumpThemed(tester, const LoadingView(message: 'Loading…'));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading…'), findsOneWidget);
    });

    testWidgets('EmptyView renders icon, title and action', (tester) async {
      await pumpThemed(
        tester,
        EmptyView(
          icon: Icons.search_off,
          title: 'No courses found',
          message: 'Try another filter',
          action: TextButton(onPressed: () {}, child: const Text('Reset')),
        ),
      );

      expect(find.byIcon(Icons.search_off), findsOneWidget);
      expect(find.text('No courses found'), findsOneWidget);
      expect(find.text('Try another filter'), findsOneWidget);
      expect(find.text('Reset'), findsOneWidget);
    });

    testWidgets('ErrorView retries through the callback', (tester) async {
      var retries = 0;
      await pumpThemed(
        tester,
        ErrorView(title: 'Something broke', onRetry: () => retries++),
      );

      expect(find.text('Something broke'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      expect(retries, 1);
    });
  });

  group('GlassBottomNav', () {
    const destinations = [
      NavDestination(
        icon: Icons.home_outlined,
        activeIcon: Icons.home,
        label: 'Home',
      ),
      NavDestination(
        icon: Icons.person_outline,
        activeIcon: Icons.person,
        label: 'Profile',
      ),
    ];

    testWidgets('renders every destination label', (tester) async {
      await pumpThemed(
        tester,
        GlassBottomNav(
          currentIndex: 0,
          onTap: (_) {},
          destinations: destinations,
        ),
      );

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      // The selected destination shows its filled icon.
      expect(find.byIcon(Icons.home), findsOneWidget);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
    });

    testWidgets('reports the tapped index', (tester) async {
      final tapped = <int>[];
      await pumpThemed(
        tester,
        GlassBottomNav(
          currentIndex: 0,
          onTap: tapped.add,
          destinations: destinations,
        ),
      );

      await tester.tap(find.text('Profile'));
      expect(tapped, [1]);
    });

    testWidgets('exposes the selected destination to accessibility',
        (tester) async {
      await pumpThemed(
        tester,
        GlassBottomNav(
          currentIndex: 1,
          onTap: (_) {},
          destinations: destinations,
        ),
      );

      final labelled = tester
          .widgetList<Semantics>(find.byType(Semantics))
          .where((s) => s.properties.label == 'Profile')
          .toList();

      expect(labelled, hasLength(1));
      expect(labelled.single.properties.selected, isTrue);
      expect(labelled.single.properties.button, isTrue);
    });
  });
}
