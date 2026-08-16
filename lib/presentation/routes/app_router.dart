import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/github_user.dart';
import '../../domain/usecases/get_user_repositories.dart';
import '../providers/repositories_provider.dart';
import '../screens/repositories_screen.dart';
import '../screens/search_screen.dart';
import '../screens/splash_screen.dart';

/// Central navigation table. Screen construction, including any scoped
/// provider a screen needs, lives here rather than at call sites, and the
/// helpers keep `Navigator.pushNamed` type-safe.
abstract final class AppRouter {
  const AppRouter._();

  // Splash owns '/': a non-root initialRoute would make Navigator push every
  // prefix route underneath it, leaving a stale screen on the stack.
  static const String splash = '/';
  static const String search = '/search';
  static const String repositories = '/repositories';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case repositories:
        final Object? args = settings.arguments;
        if (args is GitHubUser) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => _repositoriesScreen(args),
          );
        }
        // Malformed push — fall back rather than stranding the user.
        return _fallbackRoute(settings);

      case splash:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );

      case search:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SearchScreen(),
        );

      default:
        return _fallbackRoute(settings);
    }
  }

  /// Opens the repositories screen for [user].
  static Future<void> openRepositories(BuildContext context, GitHubUser user) {
    return Navigator.of(
      context,
    ).pushNamed(repositories, arguments: user).then((_) {});
  }

  /// Provider is created here so its lifetime is scoped to the route —
  /// popping back releases it.
  static Widget _repositoriesScreen(GitHubUser user) {
    return ChangeNotifierProvider<RepositoriesProvider>(
      create: (BuildContext context) =>
          RepositoriesProvider(context.read<GetUserRepositories>()),
      child: RepositoriesScreen(user: user),
    );
  }

  static Route<dynamic> _fallbackRoute(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => const SearchScreen(),
    );
  }
}
