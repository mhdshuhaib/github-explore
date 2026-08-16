import 'package:flutter/material.dart';

import '../constants/app_dimensions.dart';

/// A single skeleton block with a sweeping highlight.
///
/// Skeletons are used instead of a bare spinner wherever the shape of the
/// incoming content is known, because they tell the user what is about to
/// arrive and make the wait feel shorter.
class ShimmerBox extends StatefulWidget {
  const ShimmerBox({
    this.width,
    this.height = 14,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
    super.key,
  });

  final double? width;
  final double height;
  final BorderRadius? borderRadius;
  final BoxShape shape;

  /// A circular skeleton, for avatars.
  const ShimmerBox.circle({double size = 48, Key? key})
    : this(width: size, height: size, shape: BoxShape.circle, key: key);

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color base = scheme.surfaceContainerHighest;
    final Color highlight = Color.alphaBlend(
      scheme.onSurface.withValues(alpha: 0.06),
      base,
    );

    final BorderRadius? radius = widget.shape == BoxShape.circle
        ? null
        : widget.borderRadius ?? BorderRadius.circular(AppRadius.sm);

    // Reduced motion still shows the skeleton, just without the sweep.
    if (MediaQuery.disableAnimationsOf(context)) {
      return _box(base, radius, null);
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, _) {
        final double t = _controller.value;
        return _box(
          base,
          radius,
          LinearGradient(
            begin: Alignment(-1 - 2 * (1 - t), 0),
            end: Alignment(1 - 2 * (1 - t), 0),
            colors: <Color>[base, highlight, base],
            stops: const <double>[0.25, 0.5, 0.75],
          ),
        );
      },
    );
  }

  Widget _box(Color base, BorderRadius? radius, Gradient? gradient) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: gradient == null ? base : null,
        gradient: gradient,
        borderRadius: radius,
        shape: widget.shape,
      ),
    );
  }
}
