import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Stitch page transition: fade + slide (`duration-700`, `fadeInUpCurve`).
abstract final class MoodscapePageTransition {
  static Widget build(Widget child, Animation<double> animation) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: AppAnimations.fadeInUpCurve,
      reverseCurve: AppAnimations.fadeInUpCurve,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: AppAnimations.pageSlideOffset,
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

/// AnimatedSwitcher configured with MoodScape page transition tokens.
class MoodscapeAnimatedPage extends StatelessWidget {
  const MoodscapeAnimatedPage({
    super.key,
    required this.pageKey,
    required this.child,
  });

  final Object pageKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppAnimations.pageTransition,
      switchInCurve: AppAnimations.fadeInUpCurve,
      switchOutCurve: AppAnimations.fadeInUpCurve,
      transitionBuilder: MoodscapePageTransition.build,
      layoutBuilder: (currentChild, previousChildren) => Stack(
        fit: StackFit.expand,
        children: [
          ...previousChildren,
          if (currentChild != null) currentChild,
        ],
      ),
      child: KeyedSubtree(
        key: ValueKey(pageKey),
        child: child,
      ),
    );
  }
}
