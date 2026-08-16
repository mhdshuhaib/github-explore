import 'package:flutter/material.dart';

import '../constants/app_dimensions.dart';

/// Fades and lifts its child into place once, on first build.
///
/// Used for entrance choreography (header, search field, result card, list
/// items). Skips the animation entirely when the platform requests reduced
/// motion.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    required this.child,
    this.delay = Duration.zero,
    this.duration = AppDurations.medium,
    this.offset = 16,
    super.key,
  });

  final Widget child;
  final Duration delay;

  /// [Duration.zero] opts out: the child is placed already settled, with no
  /// entrance at all.
  final Duration duration;

  /// Vertical distance travelled, in logical pixels.
  final double offset;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void initState() {
    super.initState();
    if (widget.duration == Duration.zero) {
      // Opted out: start settled rather than spending a frame at zero opacity.
      _controller.value = 1;
    } else if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        // The delay can outlive the widget during fast navigation.
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;

    return AnimatedBuilder(
      animation: _curve,
      builder: (BuildContext context, Widget? child) {
        return Opacity(
          opacity: _curve.value,
          child: Transform.translate(
            offset: Offset(0, widget.offset * (1 - _curve.value)),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
