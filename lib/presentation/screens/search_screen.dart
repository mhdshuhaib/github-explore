import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/view_state.dart';
import '../../core/widgets/fade_slide_in.dart';
import '../../core/widgets/responsive_shell.dart';
import '../../core/widgets/status_view.dart';
import '../../domain/entities/github_user.dart';
import '../../domain/entities/recent_search.dart';
import '../providers/recent_search_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/user_search_provider.dart';
import '../routes/app_router.dart';
import '../widgets/search/profile_card.dart';
import '../widgets/search/profile_card_skeleton.dart';
import '../widgets/search/recent_searches_section.dart';
import '../widgets/search/search_field.dart';
import '../widgets/search/search_header.dart';

/// The app's entry screen: search a handle, see the profile, jump to repos.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Load history after the first frame so the screen paints immediately;
    // the disk read is fast but there is no reason to block on it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<RecentSearchProvider>().load();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _submit(String username) async {
    // Dismiss the keyboard so the result is not hidden behind it.
    _focusNode.unfocus();

    final GitHubUser? user = await context.read<UserSearchProvider>().search(
      username,
    );
    if (user == null || !mounted) return;

    await context.read<RecentSearchProvider>().recordSearch(user);
  }

  void _onRecentSelected(RecentSearch search) {
    _controller.text = search.login;
    _submit(search.login);
  }

  void _clear() {
    _controller.clear();
    context.read<UserSearchProvider>().reset();
    _focusNode.requestFocus();
  }

  void _openRepositories(GitHubUser user) =>
      AppRouter.openRepositories(context, user);

  @override
  Widget build(BuildContext context) {
    final UserSearchProvider search = context.watch<UserSearchProvider>();
    final ViewState<GitHubUser> state = search.state;

    return Scaffold(
      appBar: AppBar(
        actions: <Widget>[
          IconButton(
            onPressed: () => context.read<ThemeProvider>().toggle(
              Theme.of(context).brightness,
            ),
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            tooltip: AppStrings.toggleTheme,
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        child: ResponsiveShell(
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: <Widget>[
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const SizedBox(height: AppSpacing.sm),
                    SearchHeader(isCollapsed: !state.isIdle),
                    const SizedBox(height: AppSpacing.xl),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 150),
                      child: SearchField(
                        controller: _controller,
                        focusNode: _focusNode,
                        isLoading: search.isLoading,
                        errorText: search.validationError,
                        onSubmitted: _submit,
                        onChanged: (_) => search.clearValidationError(),
                        onClear: _clear,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
              // SliverFillRemaining clipped content and caused an overflow
              // on small phones; the body must be free to exceed the
              // viewport and scroll.
              SliverToBoxAdapter(
                child: _SearchBody(
                  state: state,
                  onRetry: () => context.read<UserSearchProvider>().retry(),
                  onOpenRepositories: _openRepositories,
                  onRecentSelected: _onRecentSelected,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Renders exactly one of the four states. The `switch` is exhaustive over
/// [ViewState], so a new state cannot be forgotten here.
class _SearchBody extends StatelessWidget {
  const _SearchBody({
    required this.state,
    required this.onRetry,
    required this.onOpenRepositories,
    required this.onRecentSelected,
  });

  final ViewState<GitHubUser> state;
  final VoidCallback onRetry;
  final ValueChanged<GitHubUser> onOpenRepositories;
  final ValueChanged<RecentSearch> onRecentSelected;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppDurations.medium,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (Widget? current, List<Widget> previous) => Stack(
        alignment: Alignment.topCenter,
        children: <Widget>[...previous, ?current],
      ),
      child: switch (state) {
        IdleState<GitHubUser>() => _IdleBody(
          key: const ValueKey<String>('idle'),
          onRecentSelected: onRecentSelected,
        ),
        LoadingState<GitHubUser>() => const Padding(
          key: ValueKey<String>('loading'),
          padding: EdgeInsets.only(bottom: AppSpacing.xxl),
          child: ProfileCardSkeleton(),
        ),
        FailureState<GitHubUser>(:final exception) => Padding(
          key: const ValueKey<String>('failure'),
          padding: const EdgeInsets.only(top: AppSpacing.xl),
          child: StatusView.fromException(exception, onRetry: onRetry),
        ),
        SuccessState<GitHubUser>(:final GitHubUser data) => Padding(
          key: ValueKey<String>('success-${data.login}'),
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          child: ProfileCard(user: data, onTap: () => onOpenRepositories(data)),
        ),
      },
    );
  }
}

/// Empty state: an explanatory panel plus the recent-search history.
class _IdleBody extends StatelessWidget {
  const _IdleBody({required this.onRecentSelected, super.key});

  final ValueChanged<RecentSearch> onRecentSelected;

  @override
  Widget build(BuildContext context) {
    final RecentSearchProvider recent = context.watch<RecentSearchProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (recent.searches.isNotEmpty)
          RecentSearchesSection(
            searches: recent.searches,
            onSelect: onRecentSelected,
            onRemove: (RecentSearch search) =>
                context.read<RecentSearchProvider>().remove(search.login),
            onClearAll: () => context.read<RecentSearchProvider>().clearAll(),
          )
        else if (recent.isInitialized)
          // Only shown once we know the history is genuinely empty, so the
          // panel does not flash on top of a list that is about to appear.
          const Padding(
            padding: EdgeInsets.only(top: AppSpacing.xl),
            child: StatusView(
              icon: Icons.travel_explore_rounded,
              title: AppStrings.idleTitle,
              message: AppStrings.idleMessage,
            ),
          ),
        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }
}
