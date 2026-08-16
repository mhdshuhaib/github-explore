import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_explorer/core/theme/app_theme.dart';
import 'package:github_explorer/domain/entities/github_repository.dart';
import 'package:github_explorer/domain/entities/github_user.dart';
import 'package:github_explorer/domain/repositories/github_api_repository.dart';
import 'package:github_explorer/domain/usecases/get_user_repositories.dart';
import 'package:github_explorer/presentation/providers/repositories_provider.dart';
import 'package:github_explorer/presentation/screens/repositories_screen.dart';
import 'package:github_explorer/presentation/widgets/repositories/repository_card.dart';
import 'package:provider/provider.dart';

class _StubApiRepository implements GitHubApiRepository {
  List<GitHubRepository> repositories = const <GitHubRepository>[];

  @override
  Future<GitHubUser> getUser(String username) async =>
      throw UnimplementedError();

  @override
  Future<List<GitHubRepository>> getUserRepositories(String username) async =>
      repositories;
}

/// Enough repositories that the list is several viewports tall, so rows must
/// be built lazily during the scroll rather than all up front.
List<GitHubRepository> _repositories(int count) =>
    List<GitHubRepository>.generate(
      count,
      (int index) => GitHubRepository(
        id: index,
        name: 'repo-$index',
        htmlUrl: 'https://github.com/octocat/repo-$index',
        description: 'Repository number $index',
        language: 'Dart',
        // Descending stars, ascending recency: the two sorts disagree on order,
        // so a reorder is observable rather than a no-op.
        stargazersCount: count - index,
        forksCount: index,
        updatedAt: DateTime.utc(2026, 1, 1).add(Duration(days: index)),
      ),
    );

const GitHubUser _user = GitHubUser(
  login: 'octocat',
  avatarUrl: '',
  htmlUrl: 'https://github.com/octocat',
  followers: 15420,
  following: 9,
  publicRepos: 40,
  name: 'The Octocat',
);

Widget _app(_StubApiRepository api) =>
    ChangeNotifierProvider<RepositoriesProvider>(
      create: (_) => RepositoriesProvider(GetUserRepositories(api)),
      child: MaterialApp(
        theme: AppTheme.light,
        home: const RepositoriesScreen(user: _user),
      ),
    );

/// The opacity the entrance animation drives, for the card under [finder].
double _opacityOf(WidgetTester tester, Finder finder) {
  final Iterable<Opacity> layers = tester.widgetList<Opacity>(
    find.ancestor(of: finder, matching: find.byType(Opacity)),
  );
  return layers.fold<double>(1, (double a, Opacity b) => a * b.opacity);
}

void main() {
  late _StubApiRepository api;

  setUp(() {
    api = _StubApiRepository();
    api.repositories = _repositories(40);
  });

  testWidgets('rows scrolled into view are visible immediately', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(api));
    await tester.pumpAndSettle();

    // Fling past the opening batch, into rows that were never built before.
    await tester.fling(find.byType(ListView), const Offset(0, -3000), 4000);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));

    final Finder rows = find.byType(RepositoryCard);
    expect(rows, findsWidgets, reason: 'the fling should reveal fresh rows');

    for (int i = 0; i < tester.widgetList(rows).length; i++) {
      expect(
        _opacityOf(tester, rows.at(i)),
        1,
        reason: 'a lazily built row must not wait out the entrance stagger',
      );
    }

    await tester.pumpAndSettle();
  });

  testWidgets('changing the sort returns the list to the top', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(api));
    await tester.pumpAndSettle();

    await tester.fling(find.byType(ListView), const Offset(0, -2000), 3000);
    await tester.pumpAndSettle();

    final ScrollableState scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    expect(scrollable.position.pixels, greaterThan(0));

    await tester.tap(find.text(RepositorySort.recentlyUpdated.label));
    await tester.pumpAndSettle();

    expect(scrollable.position.pixels, 0);
  });

  testWidgets('the opening batch still animates in', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(api));
    // One frame past the load: the first rows exist but have not been given
    // time to finish their entrance.
    await tester.pump();
    await tester.pump();

    final Finder first = find.byType(RepositoryCard).first;
    expect(_opacityOf(tester, first), lessThan(1));

    await tester.pumpAndSettle();
    expect(_opacityOf(tester, first), 1);
  });
}
