import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../routes/app_router.dart';

/// Brand moment shown once at launch: the app mark lands on the same
/// near-black backdrop as the icon artwork, then hands off to search.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const Duration _animated = Duration(milliseconds: 1900);
  static const Duration _reduced = Duration(milliseconds: 600);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _animated,
  );

  late final Animation<double> _markOpacity = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.0, 0.30, curve: Curves.easeOut),
  );

  late final Animation<double> _markScale = Tween<double>(begin: 0.78, end: 1)
      .animate(
        CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack),
        ),
      );

  late final Animation<double> _nameOpacity = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.40, 0.65, curve: Curves.easeOut),
  );

  late final Animation<Offset> _nameOffset =
      Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.40, 0.65, curve: Curves.easeOutCubic),
        ),
      );

  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener(_onStatus);
    // The tail of the controller past the last interval is the hold before
    // navigating, so the mark rests on screen instead of leaving mid-motion.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _reduceMotion = MediaQuery.disableAnimationsOf(context);
      if (_reduceMotion) {
        _controller.duration = _reduced;
        _controller.value = 1;
        Future<void>.delayed(_reduced, _openSearch);
      } else {
        _controller.forward();
      }
    });
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_reduceMotion) {
      _openSearch();
    }
  }

  void _openSearch() {
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRouter.search);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.splashBackground,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              FadeTransition(
                opacity: _markOpacity,
                child: ScaleTransition(
                  scale: _markScale,
                  child: Container(
                    width: 132,
                    height: 132,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(132 * 0.225),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: scheme.primary.withValues(alpha: 0.30),
                          blurRadius: 56,
                          offset: const Offset(0, 16),
                        ),
                      ],
                    ),
                    child: Image.asset(AppAssets.brandMark),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              FadeTransition(
                opacity: _nameOpacity,
                child: SlideTransition(
                  position: _nameOffset,
                  child: Text(
                    AppStrings.appName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                      color: AppColors.darkTextPrimary,
                    ),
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
