import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/view_state.dart';
import '../../core/utils/number_formatter.dart';
import '../../core/widgets/fade_slide_in.dart';
import '../../core/widgets/responsive_shell.dart';
import '../../core/widgets/status_view.dart';
import '../../core/widgets/user_avatar.dart';
import '../../domain/entities/github_repository.dart';
import '../../domain/entities/github_user.dart';
import '../providers/repositories_provider.dart';
import '../widgets/repositories/repository_card.dart';
import '../widgets/repositories/repository_card_skeleton.dart';
import '../widgets/repositories/sort_control.dart';

/// Lists one user's public repositories, with local sorting.
///
/// Receives a strongly typed [GitHubUser] rather than a loose map, so the
/// header can render before the repository request resolves.
class RepositoriesScreen extends StatefulWidget {
  const RepositoriesScreen({required this.user, super.key});

  final GitHubUser user;

  @override
  State<RepositoriesScreen> createState() => _RepositoriesScreenState();
}

class _RepositoriesScreenState extends State<RepositoriesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<RepositoriesProvider>().load(widget.user.login);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final RepositoriesProvider provider = context.watch<RepositoriesProvider>();
    final ViewState<List<GitHubRepository>> state = provider.state;

    return Scaffold(
      appBar: AppBar(titleSpacing: 0, title: _AppBarTitle(user: widget.user)),
      body: SafeArea(
        child: ResponsiveShell(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: AppSpacing.sm),
              FadeSlideIn(
                child: SortControl(
                  value: provider.sort,
                  // Sorting an empty or failed list would be meaningless, so
                  // the control is disabled until there is something to order.
                  isEnabled: (state.dataOrNull?.isNotEmpty ?? false),
                  onChanged: (RepositorySort sort) =>
                      context.read<RepositoriesProvider>().changeSort(sort),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => context.read<RepositoriesProvider>().retry(),
                  child: _RepositoriesBody(
                    state: state,
                    sort: provider.sort,
                    onRetry: () => context.read<RepositoriesProvider>().retry(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppBarTitle extends StatelessWidget {
  const _AppBarTitle({required this.user});

  final GitHubUser user;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Row(
      children: <Widget>[
        Hero(
          tag: 'avatar-${user.login}',
          child: UserAvatar(
            url: user.avatarUrl,
            fallbackLabel: user.displayName,
            size: 34,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                user.displayName,
                style: theme.textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '${NumberFormatter.compact(user.publicRepos)} '
                '${AppStrings.repositoriesTitle.toLowerCase()}',
                style: theme.textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RepositoriesBody extends StatelessWidget {
  const _RepositoriesBody({
    required this.state,
    required this.sort,
    required this.onRetry,
  });

  final ViewState<List<GitHubRepository>> state;
  final RepositorySort sort;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      IdleState<List<GitHubRepository>>() ||
      LoadingState<List<GitHubRepository>>() => const RepositoryListSkeleton(),

      FailureState<List<GitHubRepository>>(:final exception) => _Scrollable(
        child: StatusView.fromException(exception, onRetry: onRetry),
      ),

      SuccessState<List<GitHubRepository>>(:final List<GitHubRepository> data)
          when data.isEmpty =>
        const _Scrollable(
          child: StatusView(
            icon: Icons.folder_off_outlined,
            title: AppStrings.emptyReposTitle,
            message: AppStrings.emptyReposMessage,
          ),
        ),

      SuccessState<List<GitHubRepository>>(
        :final List<GitHubRepository> data,
      ) =>
        _RepositoryList(repositories: data, sort: sort),
    };
  }
}

/// Wraps a non-scrolling state so pull-to-refresh still works on it.
class _Scrollable extends StatelessWidget {
  const _Scrollable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: child,
          ),
        );
      },
    );
  }
}

class _RepositoryList extends StatefulWidget {
  const _RepositoryList({required this.repositories, required this.sort});

  final List<GitHubRepository> repositories;
  final RepositorySort sort;

  @override
  State<_RepositoryList> createState() => _RepositoryListState();
}

class _RepositoryListState extends State<_RepositoryList> {
  /// The staggered entrance belongs to the list's arrival on screen, not to
  /// each row's construction. Rows are built lazily and thrown away once they
  /// scroll off, so a per-row delay would re-arm on every row a fling brings
  /// into view — leaving a screen of rows sitting at opacity 0 for the length
  /// of the stagger. Outside this window rows appear immediately.
  static final Duration _entranceWindow =
      AppDurations.stagger * AppDurations.maxStaggeredItems +
      AppDurations.medium;

  final ScrollController _scrollController = ScrollController();
  Timer? _entranceTimer;
  bool _isEntering = true;

  @override
  void initState() {
    super.initState();
    _beginEntrance();
  }

  @override
  void didUpdateWidget(_RepositoryList oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A reorder re-keys every row, so it is a genuine new entrance. Holding
    // the old offset would strand the user in the middle of a list they have
    // not seen the top of, so the reorder returns them to the first result.
    if (oldWidget.sort != widget.sort) {
      _beginEntrance();
      _jumpToTop();
    }
  }

  @override
  void dispose() {
    _entranceTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  /// Deferred a frame: the offset cannot be moved while the list that owns it
  /// is still rebuilding.
  void _jumpToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) _scrollController.jumpTo(0);
    });
  }

  void _beginEntrance() {
    _entranceTimer?.cancel();
    _isEntering = true;
    _entranceTimer = Timer(_entranceWindow, () {
      if (mounted) setState(() => _isEntering = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      itemCount: widget.repositories.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (BuildContext context, int index) {
        final GitHubRepository repository = widget.repositories[index];
        final bool isChoreographed =
            _isEntering && index < AppDurations.maxStaggeredItems;

        return FadeSlideIn(
          delay: isChoreographed ? AppDurations.stagger * index : Duration.zero,
          duration: isChoreographed ? AppDurations.medium : Duration.zero,
          // Re-keying on sort so the list replays its entrance animation on
          // reorder instead of just jumping to the new positions.
          key: ValueKey<String>('${widget.sort.name}-${repository.id}'),
          child: RepositoryCard(repository: repository),
        );
      },
    );
  }
}
