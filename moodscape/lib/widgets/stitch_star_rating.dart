import 'package:flutter/material.dart';

import '../app/theme.dart';

/// 1–5 star rating control (Stitch feedback modal — gold tertiary fill).
class StitchStarRating extends StatelessWidget {
  const StitchStarRating({
    super.key,
    required this.rating,
    required this.onRatingChanged,
    this.starSize = 36,
  });

  final int rating;
  final ValueChanged<int> onRatingChanged;
  final double starSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final starValue = index + 1;
        final selected = starValue <= rating;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: _StarButton(
            selected: selected,
            starSize: starSize,
            onTap: () => onRatingChanged(starValue),
          ),
        );
      }),
    );
  }
}

class _StarButton extends StatefulWidget {
  const _StarButton({
    required this.selected,
    required this.starSize,
    required this.onTap,
  });

  final bool selected;
  final double starSize;
  final VoidCallback onTap;

  @override
  State<_StarButton> createState() => _StarButtonState();
}

class _StarButtonState extends State<_StarButton> with SingleTickerProviderStateMixin {
  late final AnimationController _bounce;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      lowerBound: 0.85,
      upperBound: 1.15,
    );
    _bounce.value = 1;
  }

  @override
  void didUpdateWidget(covariant _StarButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected) {
      _bounce.forward(from: 0.85).then((_) => _bounce.reverse());
    }
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Rate ${widget.selected ? 'selected' : ''} star',
      child: ScaleTransition(
        scale: _bounce,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(scale: animation, child: child);
                },
                child: Icon(
                  widget.selected ? Icons.star : Icons.star_border,
                  key: ValueKey(widget.selected),
                  size: widget.starSize,
                  color: widget.selected ? AppColors.tertiary : AppColors.outlineVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
