import 'package:flutter/material.dart';

import 'theme.dart';

/// MoodScape responsive breakpoints (Step 17).
///
/// - Mobile:  < 600px  — single column, bottom sheets
/// - Tablet:  600–1200px — 2 columns, side panels
/// - Desktop: > 1200px — split view, right drawers
abstract final class ResponsiveBreakpoints {
  static const double mobile = 600;
  static const double tablet = 1200;
}

enum ScreenLayout {
  mobile,
  tablet,
  desktop,
}

/// Layout metrics derived from viewport width.
class ResponsiveData {
  const ResponsiveData(this.width);

  final double width;

  ScreenLayout get layout {
    if (width < ResponsiveBreakpoints.mobile) return ScreenLayout.mobile;
    if (width < ResponsiveBreakpoints.tablet) return ScreenLayout.tablet;
    return ScreenLayout.desktop;
  }

  bool get isMobile => layout == ScreenLayout.mobile;
  bool get isTablet => layout == ScreenLayout.tablet;
  bool get isDesktop => layout == ScreenLayout.desktop;

  /// Place detail opens as a bottom sheet on mobile only.
  bool get useBottomSheet => isMobile;

  /// Place detail opens as an inline side panel on tablet and desktop.
  bool get useSidePanel => !isMobile;

  /// Map + content sit side-by-side on desktop.
  bool get useSplitView => isDesktop;

  /// Wider right drawer on desktop (vs narrower tablet side panel).
  bool get useRightDrawer => isDesktop;

  /// Bottom navigation bar is hidden on desktop.
  bool get showBottomNav => !isDesktop;

  /// Selector preview / split companion panel (tablet+).
  bool get showCompanionPanel => !isMobile;

  /// Results and saved places use a vertical list on mobile.
  bool get useListLayout => isMobile;

  /// Grid layout for results / saved places on tablet+.
  bool get useGridLayout => !isMobile;

  int get moodGridColumns => switch (layout) {
        ScreenLayout.mobile => 1,
        ScreenLayout.tablet => 2,
        ScreenLayout.desktop => 3,
      };

  int get placeGridColumns => switch (layout) {
        ScreenLayout.mobile => 1,
        ScreenLayout.tablet => 2,
        ScreenLayout.desktop => 3,
      };

  double get horizontalPadding =>
      isMobile ? AppSpacing.marginMobile : AppSpacing.marginDesktop;

  double get detailPanelWidth => isDesktop ? 380 : 320;

  double get contentMaxWidth => switch (layout) {
        ScreenLayout.mobile => double.infinity,
        ScreenLayout.tablet => 960,
        ScreenLayout.desktop => 1280,
      };
}

extension ResponsiveContext on BuildContext {
  ResponsiveData get responsive => ResponsiveData(MediaQuery.sizeOf(this).width);
}

/// Builds different UIs from [ResponsiveData] (via [LayoutBuilder] or [MediaQuery]).
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({
    super.key,
    required this.builder,
  });

  final Widget Function(BuildContext context, ResponsiveData data) builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        return builder(context, ResponsiveData(width));
      },
    );
  }
}

/// Picks one of three layout builders for mobile / tablet / desktop.
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  final WidgetBuilder mobile;
  final WidgetBuilder? tablet;
  final WidgetBuilder? desktop;

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, data) {
        return switch (data.layout) {
          ScreenLayout.mobile => mobile(context),
          ScreenLayout.tablet => (tablet ?? mobile)(context),
          ScreenLayout.desktop => (desktop ?? tablet ?? mobile)(context),
        };
      },
    );
  }
}
