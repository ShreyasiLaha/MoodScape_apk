import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Animated heart toggle using Stitch bounce tokens (Step 18).
class FavoriteHeartButton extends StatefulWidget {
  const FavoriteHeartButton({
    super.key,
    required this.isFavorite,
    required this.onToggle,
    this.size = 22,
    this.filledColor,
    this.outlineColor,
    this.lightBackground = true,
  });

  final bool isFavorite;
  final VoidCallback onToggle;
  final double size;
  final Color? filledColor;
  final Color? outlineColor;
  final bool lightBackground;

  @override
  State<FavoriteHeartButton> createState() => _FavoriteHeartButtonState();
}

class _FavoriteHeartButtonState extends State<FavoriteHeartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(vsync: this, duration: AppAnimations.heartBounce);
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35), weight: 45),
      TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0), weight: 55),
    ]).animate(CurvedAnimation(parent: _bounce, curve: AppAnimations.heartBounceCurve));
    _bounce.value = 1;
  }

  @override
  void didUpdateWidget(covariant FavoriteHeartButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFavorite != oldWidget.isFavorite) {
      _bounce.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  void _handleTap() {
    _bounce.forward(from: 0);
    widget.onToggle();
  }

  @override
  Widget build(BuildContext context) {
    final fill = widget.filledColor ?? AppColors.tertiaryContainer;
    final outline = widget.outlineColor ?? (widget.lightBackground ? Colors.white : AppColors.outline);

    return Material(
      color: widget.lightBackground ? Colors.white.withValues(alpha: 0.22) : Colors.transparent,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _handleTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: ScaleTransition(
            scale: _scale,
            child: AnimatedSwitcher(
              duration: AppAnimations.fast,
              switchInCurve: AppAnimations.heartBounceCurve,
              switchOutCurve: AppAnimations.heartBounceCurve,
              transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
              child: Icon(
                widget.isFavorite ? Icons.favorite : Icons.favorite_border,
                key: ValueKey(widget.isFavorite),
                size: widget.size,
                color: widget.isFavorite ? fill : outline,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
