import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cvora/screens/onboarding/onboarding_screen.dart';
import 'package:cvora/theme/app_theme.dart';

void main() {
  Widget buildApp() {
    return MaterialApp(
      // The app theme gives buttons an infinite minimum width, which is
      // what broke this screen; the default theme would not catch it.
      theme: AppTheme.lightTheme,
      initialRoute: '/onboarding',
      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => const Scaffold(body: Text('LOGIN_SCREEN')),
        '/register': (context) => const Scaffold(body: Text('REGISTER_SCREEN')),
      },
    );
  }

  testWidgets('renders first onboarding page with Skip and Next', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Create Professional Resumes'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    // Regression guard: the Skip/Next row must lay out without throwing
    // (this is exactly the bug that made both buttons untappable).
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Next advances through all pages and shows Get Started on the last one',
    (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      for (final nextTitle in [
        'Get Smart Suggestions',
        'Match Your Dream Job',
        'Connect Your Portfolio',
      ]) {
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text(nextTitle), findsOneWidget);
      }

      expect(find.text('Get Started'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Get Started opens the auth-choice dialog, Create Account navigates to register',
    (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
      }

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(
        find.text('Are you new to CVORA or already have an account?'),
        findsOneWidget,
      );
      expect(find.text('Login'), findsOneWidget);
      expect(find.text('Create Account'), findsOneWidget);

      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();

      expect(find.text('REGISTER_SCREEN'), findsOneWidget);
    },
  );

  testWidgets('Skip navigates straight to login from the first page', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('LOGIN_SCREEN'), findsOneWidget);
  });

  testWidgets('swiping the page view advances to the next page', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.drag(
      find.text('Create Professional Resumes'),
      const Offset(-600, 0),
    );
    await tester.pumpAndSettle();

    expect(find.text('Get Smart Suggestions'), findsOneWidget);
  });
}
