import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_explorer/core/constants/app_strings.dart';
import 'package:github_explorer/core/theme/app_theme.dart';
import 'package:github_explorer/presentation/routes/app_router.dart';
import 'package:github_explorer/presentation/screens/splash_screen.dart';

Widget _harness({bool reduceMotion = false}) {
  return MaterialApp(
    theme: AppTheme.light,
    initialRoute: AppRouter.splash,
    // Search is stubbed so the test doesn't need real providers.
    onGenerateRoute: (RouteSettings settings) => MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => settings.name == AppRouter.search
          ? const Scaffold(body: Text('search-stub'))
          : MediaQuery(
              data: MediaQueryData(disableAnimations: reduceMotion),
              child: const SplashScreen(),
            ),
    ),
  );
}

void main() {
  testWidgets('shows the brand mark and app name', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pump(const Duration(milliseconds: 1500));

    expect(find.byType(Image), findsOneWidget);
    expect(find.text(AppStrings.appName), findsOneWidget);
  });

  testWidgets('navigates to search when the animation completes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_harness());

    expect(find.text('search-stub'), findsNothing);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('search-stub'), findsOneWidget);
    // pushReplacement: back must not return to the splash.
    expect(find.byType(SplashScreen), findsNothing);
  });

  testWidgets('still navigates with reduced motion, only faster', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_harness(reduceMotion: true));

    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(find.text('search-stub'), findsOneWidget);
  });
}
