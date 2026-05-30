import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/place.dart';

/// Mood-specific gradient palettes.
extension _MoodGradient on MoodType {
  List<Color> get gradientColors => switch (this) {
        MoodType.peaceful => [const Color(0xFF6BAF92), const Color(0xFF2D6A4F)],
        MoodType.romantic => [const Color(0xFFE8637A), const Color(0xFFA3294F)],
        MoodType.chill => [const Color(0xFF5B8FE8), const Color(0xFF2D4FA3)],
        MoodType.adventure => [const Color(0xFFE88C3D), const Color(0xFFB54F10)],
        MoodType.fun => [const Color(0xFFB36CE8), const Color(0xFF6A1FA3)],
        MoodType.studyWork => [const Color(0xFF5BAFC2), const Color(0xFF1F6A80)],
      };

  Color get accentColor => switch (this) {
        MoodType.peaceful => const Color(0xFF95D4B4),
        MoodType.romantic => const Color(0xFFFFB3C1),
        MoodType.chill => const Color(0xFFB3CFFF),
        MoodType.adventure => const Color(0xFFFFCFA0),
        MoodType.fun => const Color(0xFFDDB3FF),
        MoodType.studyWork => const Color(0xFFB3E4EF),
      };
}

/// Mood resonance card with vibrant gradient design and smooth animations.
class MoodCard extends StatefulWidget {
  const MoodCard({
    super.key,
    required this.mood,
    required this.selected,
    required this.onTap,
  });

  final MoodType mood;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<MoodCard> createState() => _MoodCardState();
}

class _MoodCardState extends State<MoodCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = widget.mood.gradientColors;
    final accent = widget.mood.accentColor;
    final scale = _pressed
        ? AppAnimations.cardScalePressed
        : (widget.selected ? AppAnimations.cardScaleSelected : 1.0);

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: scale,
        duration: AppAnimations.medium,
        curve: AppAnimations.interactiveCardCurve,
        child: AnimatedContainer(
          duration: AppAnimations.medium,
          curve: AppAnimations.interactiveCardCurve,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.selected
                  ? colors
                  : [
                      colors[0].withValues(alpha: 0.15),
                      colors[1].withValues(alpha: 0.25),
                    ],
            ),
            border: Border.all(
              color: widget.selected
                  ? colors[0].withValues(alpha: 0.9)
                  : colors[0].withValues(alpha: 0.3),
              width: widget.selected ? 2 : 1.5,
            ),
            boxShadow: widget.selected
                ? [
                    BoxShadow(
                      color: colors[1].withValues(alpha: 0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Stack(
            children: [
              // Background decorative circle
              Positioned(
                right: -16,
                top: -16,
                child: AnimatedContainer(
                  duration: AppAnimations.medium,
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.selected
                        ? Colors.white.withValues(alpha: 0.12)
                        : accent.withValues(alpha: 0.25),
                  ),
                ),
              ),
              // Card content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Emoji badge
                    Container(
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.selected
                            ? Colors.white.withValues(alpha: 0.2)
                            : accent.withValues(alpha: 0.5),
                        border: Border.all(
                          color: widget.selected
                              ? Colors.white.withValues(alpha: 0.3)
                              : colors[0].withValues(alpha: 0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        widget.mood.emoji,
                        style: const TextStyle(fontSize: 26),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Mood label
                    Text(
                      widget.mood.label,
                      style: AppTypography.headlineSm.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: widget.selected ? Colors.white : colors[1],
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    // Subtitle tag
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: widget.selected
                            ? Colors.white.withValues(alpha: 0.2)
                            : colors[0].withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        widget.mood.subtitle,
                        style: AppTypography.labelCaps.copyWith(
                          fontSize: 9,
                          color: widget.selected ? Colors.white : colors[1],
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    // Selected check
                    if (widget.selected) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.25),
                            ),
                            child: const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 13,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'SELECTED',
                            style: AppTypography.labelCaps.copyWith(
                              fontSize: 9,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
