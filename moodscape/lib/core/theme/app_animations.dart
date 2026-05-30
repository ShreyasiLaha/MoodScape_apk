import 'package:flutter/animation.dart';

/// Animation specs from Stitch HTML exports — mirrors [AppAnimations] in `lib/app/theme.dart`.
abstract final class AppAnimations {
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 700);
  static const Duration fadeInUp = Duration(milliseconds: 1200);
  static const Duration heroFloat = Duration(seconds: 20);
  static const Duration softPulse = Duration(seconds: 3);
  static const Duration bottomSheet = Duration(milliseconds: 400);
  static const Duration slideUpSpring = Duration(milliseconds: 600);
  static const Duration shimmer = Duration(seconds: 2);
  static const Duration scrollBounce = Duration(milliseconds: 2500);

  static const Duration pageTransition = Duration(milliseconds: 700);
  static const Offset pageSlideOffset = Offset(0, 0.05);

  static const double cardScaleSelected = 1.05;
  static const double cardScalePressed = 0.98;

  static const Duration heartBounce = Duration(milliseconds: 300);

  static const Duration sosPulseRing = Duration(seconds: 2);
  static const Duration sosCountdownTick = Duration(seconds: 1);
  static const Duration sosBackgroundTransition = Duration(milliseconds: 700);

  static const Curve fadeInUpCurve = Cubic(0.22, 1, 0.36, 1);
  static const Curve slideUpSpringCurve = Cubic(0.34, 1.56, 0.64, 1);
  static const Curve interactiveCardCurve = Cubic(0.34, 1.56, 0.64, 1);
  static const Curve bottomSheetCurve = Cubic(0.4, 0, 0.2, 1);
  static const Curve heartBounceCurve = interactiveCardCurve;
  static const Curve sosPulseRingCurve = Cubic(0.455, 0.03, 0.515, 0.955);
  static const Curve sosCountdownRingCurve = Curves.linear;
}
