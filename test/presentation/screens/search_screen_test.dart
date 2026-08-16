import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_explorer/core/constants/app_strings.dart';
import 'package:github_explorer/core/storage/local_storage_service.dart';
import 'package:github_explorer/core/theme/app_theme.dart';
import 'package:github_explorer/data/datasources/recent_search_local_data_source.dart';
import 'package:github_explorer/data/repositories/recent_search_repository_impl.dart';
import 'package:github_explorer/domain/entities/github_repository.dart';
import 'package:github_explorer/domain/entities/github_user.dart';
import 'package:github_explorer/domain/repositories/github_api_repository.dart';
import 'package:github_explorer/domain/usecases/get_user_profile.dart';
import 'package:github_explorer/domain/usecases/get_user_repositories.dart';
import 'package:github_explorer/domain/usecases/manage_recent_searches.dart';
import 'package:github_explorer/presentation/providers/recent_search_provider.dart';
import 'package:github_explorer/presentation/providers/theme_provider.dart';
import 'package:github_explorer/presentation/providers/user_search_provider.dart';
import 'package:github_explorer/presentation/routes/app_router.dart';
import 'package:github_explorer/presentation/screens/search_screen.dart';
import 'package:github_explorer/presentation/widgets/repositories/sort_control.dart';
import 'package:github_explorer/presentation/widgets/search/profile_card_skeleton.dart';
import 'package:github_explorer/core/errors/app_exception.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../helpers/fakes.dart';

class _StubApiRepository implements GitHubApiRepository {
  GitHubUser? user;
  Object? error;
  Completer<void>? gate;
  List<GitHubRepository> repositories = const <GitHubRepository>[];

  @override
  Future<GitHubUser> getUser(String username) async {
    if (gate != null) await gate!.future;
    final Object? failure = error;
    if (failure != null) throw failure;
    return user ?? _user(username);
  }

  @override
  Future<List<GitHubRepository>> getUserRepositories(String username) async =>
      repositories;
}

GitHubUser _user(String login) => GitHubUser(
  login: login,
  avatarUrl: '',
  htmlUrl: 'https://github.com/$login',
  followers: 15420,
  following: 9,
  publicRepos: 8,
  name: 'The Octocat',
  bio: 'Mascot, mammal, mystery.',
);

Widget _app(_StubApiRepository api, InMemoryStorageService storage) {
  final RecentSearchUseCases recentUseCases = RecentSearchUseCases.from(
    RecentSearchRepositoryImpl(RecentSearchLocalDataSourceImpl(storage)),
  );

  return MultiProvider(
    providers: <SingleChildWidget>[
      Provider<LocalStorageService>.value(value: storage),
      Provider<GetUserRepositories>.value(value: GetUserRepositories(api)),
      ChangeNotifierProvider<ThemeProvider>(
        create: (_) => ThemeProvider(storage),
      ),
      ChangeNotifierProvider<UserSearchProvider>(
        create: (_) => UserSearchProvider(GetUserProfile(api)),
      ),
      ChangeNotifierProvider<RecentSearchProvider>(
        create: (_) => RecentSearchProvider(recentUseCases),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      onGenerateRoute: AppRouter.onGenerateRoute,
      home: const SearchScreen(),
    ),
  );
}

Future<void> _search(WidgetTester tester, String username) async {
  await tester.enterText(find.byType(TextField), username);
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pump();
}

void main() {
  late _StubApiRepository api;
  late InMemoryStorageService storage;

  setUp(() {
    api = _StubApiRepository();
    storage = InMemoryStorageService();
  });

  testWidgets('shows the hero and empty state on first launch', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(api, storage));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.appTagline), findsOneWidget);
    expect(find.text(AppStrings.idleTitle), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('shows a skeleton while loading, then the profile', (
    WidgetTester tester,
  ) async {
    api.gate = Completer<void>();

    await tester.pumpWidget(_app(api, storage));
    await tester.pumpAndSettle();

    await _search(tester, 'octocat');
    expect(find.byType(ProfileCardSkeleton), findsOneWidget);

    api.gate!.complete();
    await tester.pumpAndSettle();

    expect(find.text('The Octocat'), findsOneWidget);
    expect(find.text('@octocat'), findsOneWidget);
    expect(find.text('Mascot, mammal, mystery.'), findsOneWidget);
    // Follower count is rendered compactly.
    expect(find.text('15.4k'), findsOneWidget);
    expect(find.text(AppStrings.followers), findsOneWidget);
  });

  testWidgets('shows a friendly message when the user does not exist', (
    WidgetTester tester,
  ) async {
    api.error = const NotFoundException();

    await tester.pumpWidget(_app(api, storage));
    await tester.pumpAndSettle();
    await _search(tester, 'nobodyhere');
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.errorNotFoundTitle), findsOneWidget);
    expect(find.text(AppStrings.errorNotFoundMessage), findsOneWidget);
    // Retrying a 404 cannot help, so no retry button is offered.
    expect(find.text(AppStrings.retry), findsNothing);
  });

  testWidgets('offers a retry on a network failure, and recovers', (
    WidgetTester tester,
  ) async {
    api.error = const NetworkException();

    await tester.pumpWidget(_app(api, storage));
    await tester.pumpAndSettle();
    await _search(tester, 'octocat');
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.errorNetworkTitle), findsOneWidget);

    api.error = null;
    await tester.tap(find.text(AppStrings.retry));
    await tester.pumpAndSettle();

    expect(find.text('The Octocat'), findsOneWidget);
  });

  testWidgets('never leaks a raw exception string to the user', (
    WidgetTester tester,
  ) async {
    api.error = const UnknownException(cause: 'DioException: boom');

    await tester.pumpWidget(_app(api, storage));
    await tester.pumpAndSettle();
    await _search(tester, 'octocat');
    await tester.pumpAndSettle();

    expect(find.textContaining('DioException'), findsNothing);
    expect(find.text(AppStrings.errorUnknownTitle), findsOneWidget);
  });

  testWidgets('rejects an empty submission without a request', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(api, storage));
    await tester.pumpAndSettle();

    await _search(tester, '   ');
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.searchEmptyError), findsOneWidget);
  });

  testWidgets('records a successful search in the recent list', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(api, storage));
    await tester.pumpAndSettle();
    await _search(tester, 'octocat');
    await tester.pumpAndSettle();

    // Clearing returns to the idle screen, which is where history lives.
    await tester.tap(find.byTooltip(AppStrings.clearAction));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.recentSearches), findsOneWidget);
    // The subtitle reads "@octocat · just now".
    expect(find.textContaining('@octocat'), findsOneWidget);
  });

  testWidgets('tapping a recent search runs it again', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(api, storage));
    await tester.pumpAndSettle();
    await _search(tester, 'octocat');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(AppStrings.clearAction));
    await tester.pumpAndSettle();

    await tester.tap(find.text('The Octocat').last);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.viewRepositories), findsOneWidget);
  });

  testWidgets('opens the repositories screen from the profile card', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(api, storage));
    await tester.pumpAndSettle();
    await _search(tester, 'octocat');
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.viewRepositories));
    await tester.pumpAndSettle();

    // The user has no repositories, so the empty state is shown.
    expect(find.text(AppStrings.emptyReposTitle), findsOneWidget);
    expect(find.byType(SortControl), findsOneWidget);
  });

  testWidgets('lays out without overflow on a small phone', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app(api, storage));
    await tester.pumpAndSettle();
    await _search(tester, 'octocat');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('The Octocat'), findsOneWidget);
  });

  testWidgets('lays out without overflow on a tablet', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 1366);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app(api, storage));
    await tester.pumpAndSettle();
    await _search(tester, 'octocat');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('The Octocat'), findsOneWidget);
  });
}
