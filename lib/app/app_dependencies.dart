import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../core/network/dio_client.dart';
import '../core/storage/local_storage_service.dart';
import '../data/datasources/github_remote_data_source.dart';
import '../data/datasources/recent_search_local_data_source.dart';
import '../data/repositories/github_api_repository_impl.dart';
import '../data/repositories/recent_search_repository_impl.dart';
import '../domain/repositories/github_api_repository.dart';
import '../domain/repositories/recent_search_repository.dart';
import '../domain/usecases/get_user_profile.dart';
import '../domain/usecases/get_user_repositories.dart';
import '../domain/usecases/manage_recent_searches.dart';
import '../presentation/providers/recent_search_provider.dart';
import '../presentation/providers/theme_provider.dart';
import '../presentation/providers/user_search_provider.dart';

/// Composition root: wires up every layer in one place instead of spreading
/// it across screens. Everything's exposed through `Provider`, so tests can
/// override any single layer with their own instance.
abstract final class AppDependencies {
  const AppDependencies._();

  static List<SingleChildWidget> build({
    DioClient? dioClient,
    LocalStorageService? storageService,
  }) {
    final DioClient client = dioClient ?? DioClient();
    final LocalStorageService storage =
        storageService ?? SharedPreferencesStorageService();

    return <SingleChildWidget>[
      // Infrastructure
      Provider<DioClient>.value(value: client),
      Provider<LocalStorageService>.value(value: storage),

      // Data sources
      Provider<GitHubRemoteDataSource>(
        create: (BuildContext context) =>
            GitHubRemoteDataSourceImpl(context.read<DioClient>()),
      ),
      Provider<RecentSearchLocalDataSource>(
        create: (BuildContext context) =>
            RecentSearchLocalDataSourceImpl(context.read<LocalStorageService>()),
      ),

      // Repositories (domain contracts -> data implementations)
      Provider<GitHubApiRepository>(
        create: (BuildContext context) =>
            GitHubApiRepositoryImpl(context.read<GitHubRemoteDataSource>()),
      ),
      Provider<RecentSearchRepository>(
        create: (BuildContext context) => RecentSearchRepositoryImpl(
          context.read<RecentSearchLocalDataSource>(),
        ),
      ),

      // Use cases
      Provider<GetUserProfile>(
        create: (BuildContext context) =>
            GetUserProfile(context.read<GitHubApiRepository>()),
      ),
      Provider<GetUserRepositories>(
        create: (BuildContext context) =>
            GetUserRepositories(context.read<GitHubApiRepository>()),
      ),
      Provider<RecentSearchUseCases>(
        create: (BuildContext context) =>
            RecentSearchUseCases.from(context.read<RecentSearchRepository>()),
      ),

      // Presentation state
      // RepositoriesProvider isn't listed here — AppRouter scopes it to the
      // repositories route so its data is released on pop.
      ChangeNotifierProvider<ThemeProvider>(
        create: (BuildContext context) =>
            ThemeProvider(context.read<LocalStorageService>())..load(),
      ),
      ChangeNotifierProvider<UserSearchProvider>(
        create: (BuildContext context) =>
            UserSearchProvider(context.read<GetUserProfile>()),
      ),
      ChangeNotifierProvider<RecentSearchProvider>(
        create: (BuildContext context) =>
            RecentSearchProvider(context.read<RecentSearchUseCases>()),
      ),
    ];
  }
}
