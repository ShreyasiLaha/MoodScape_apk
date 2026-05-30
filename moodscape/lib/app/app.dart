import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../pages/landing_page.dart';
import '../pages/results_page.dart';
import '../pages/saved_places_page.dart';
import '../pages/selector_page.dart';
import '../providers/app_state.dart';
import '../widgets/feedback_overlay.dart';
import '../widgets/moodscape_page_transition.dart';
import '../widgets/settings_overlay.dart';
import '../widgets/shared_ui.dart';
import '../widgets/sos_overlay.dart';
import 'theme.dart';

enum AppPage { landing, selector, results, saved }

class MoodscapeAppShell extends StatelessWidget {
  const MoodscapeAppShell({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MoodScape',
      debugShowCheckedModeBanner: false,
      theme: MoodscapeTheme.light,
      darkTheme: MoodscapeTheme.dark,
      themeMode: ThemeMode.light,
      home: const _RootNavigator(),
    );
  }
}

class _RootNavigator extends StatefulWidget {
  const _RootNavigator();

  @override
  State<_RootNavigator> createState() => _RootNavigatorState();
}

class _RootNavigatorState extends State<_RootNavigator> {
  AppPage _page = AppPage.landing;

  void _go(AppPage page) => setState(() => _page = page);

  Future<void> _discover() async {
    await context.read<AppState>().discoverPlaces();
    if (mounted) _go(AppPage.results);
  }

  void _onNav(NavTab tab) {
    final state = context.read<AppState>();
    switch (tab) {
      case NavTab.explore:
        if (state.filteredPlaces.isEmpty) {
          _discover();
        } else {
          _go(AppPage.results);
        }
      case NavTab.moods:
        _go(AppPage.selector);
      case NavTab.journal:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Journal — save places from Details')),
        );
      case NavTab.settings:
        state.openSettingsOverlay();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Stack(
      children: [
        MoodscapeAnimatedPage(
          pageKey: _page,
          child: _pageContent(state),
        ),
        if (state.showSettingsOverlay)
          SettingsOverlay(onClose: state.closeSettingsOverlay),
        if (state.showFeedbackOverlay) FeedbackOverlay(onClose: state.closeFeedbackOverlay),
        if (state.showSosOverlay)
          SosOverlay(onExit: state.closeSosOverlay),
      ],
    );
  }

  Widget _pageContent(AppState state) {
    return switch (_page) {
      AppPage.landing => LandingPage(
          onExplore: () => _go(AppPage.selector),
          onSaved: () => _go(AppPage.saved),
          onSettings: state.openSettingsOverlay,
          onFeedback: state.openFeedbackOverlay,
          onSos: state.openSosOverlay,
        ),
      AppPage.selector => SelectorPage(
          onFindPlaces: _discover,
          onNav: _onNav,
          onSos: state.openSosOverlay,
        ),
      AppPage.results => ResultsPage(
          onBack: () => _go(AppPage.selector),
          onNav: _onNav,
          onSos: state.openSosOverlay,
          onResetFilters: () => _go(AppPage.selector),
        ),
      AppPage.saved => SavedPlacesPage(
          onBack: () => _go(AppPage.landing),
          onExplore: () => _go(AppPage.selector),
          onSos: state.openSosOverlay,
        ),
    };
  }
}
