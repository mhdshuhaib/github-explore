import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../presentation/providers/theme_provider.dart';
import '../presentation/routes/app_router.dart';

/// The root widget: theme, routing and global text-scaling policy.
class OctoscopeApp extends StatelessWidget {
  const OctoscopeApp({super.key});

  @override
  Widget build(BuildContext context) {
    // select, not watch: rebuild only when the theme mode actually changes.
    final ThemeMode themeMode = context.select<ThemeProvider, ThemeMode>(
      (ThemeProvider provider) => provider.themeMode,
    );

    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      initialRoute: AppRouter.splash,
      onGenerateRoute: AppRouter.onGenerateRoute,
      builder: (BuildContext context, Widget? child) {
        // Cap text scaling at 1.4x — past that, stat tiles and metadata
        // rows stop fitting on small phones.
        final MediaQueryData media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: media.textScaler.clamp(
              minScaleFactor: 0.85,
              maxScaleFactor: 1.4,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
