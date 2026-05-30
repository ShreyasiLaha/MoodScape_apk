import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../app/responsive.dart';
import '../app/theme.dart';
import '../models/place.dart';
import '../providers/app_state.dart';
import '../widgets/companion_card.dart';
import '../widgets/location_picker.dart';
import '../widgets/mood_card.dart';
import '../widgets/selector_preview_panel.dart';
import '../widgets/shared_ui.dart';
import '../widgets/time_card.dart';

class SelectorPage extends StatefulWidget {
  const SelectorPage({
    super.key,
    required this.onFindPlaces,
    required this.onNav,
    required this.onSos,
  });

  final VoidCallback onFindPlaces;
  final ValueChanged<NavTab> onNav;
  final VoidCallback onSos;

  @override
  State<SelectorPage> createState() => _SelectorPageState();
}

class _SelectorPageState extends State<SelectorPage> {
  bool _showFooter = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _showFooter = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final layout = context.responsive;

    return Scaffold(
      appBar: MoodscapeHeader(onSos: widget.onSos),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Theme.of(context).colorScheme.surface,
                  AppColors.primaryFixed.withValues(alpha: 0.3),
                  AppColors.tertiaryFixedDim.withValues(alpha: 0.1),
                ],
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: layout.showCompanionPanel ? 4 : 10,
                  child: _SelectorScrollContent(
                    layout: layout,
                    state: state,
                    onSelection: () => setState(() => _showFooter = true),
                  ),
                ),
                if (layout.showCompanionPanel)
                  const Expanded(flex: 6, child: SelectorPreviewPanel()),
              ],
            ),
          ),
          AnimatedSlide(
            offset: _showFooter ? Offset.zero : const Offset(0, 1.2),
            duration: AppAnimations.slideUpSpring,
            curve: AppAnimations.slideUpSpringCurve,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: _SelectorStickyFooter(
                state: state,
                horizontalPad: layout.horizontalPadding,
                onFindPlaces: state.canDiscoverPlaces ? widget.onFindPlaces : null,
              ),
            ),
          ),
          if (layout.showBottomNav)
            Positioned(
              right: layout.horizontalPadding,
              bottom: 170, // Increased bottom margin so it clears the sticky footer
              child: SosFab(onPressed: widget.onSos),
            ),
        ],
      ),
      bottomNavigationBar: layout.showBottomNav
          ? MoodscapeBottomNav(current: NavTab.moods, onTab: widget.onNav)
          : null,
    );
  }
}

class _SelectorScrollContent extends StatelessWidget {
  const _SelectorScrollContent({
    required this.layout,
    required this.state,
    required this.onSelection,
  });

  final ResponsiveData layout;
  final AppState state;
  final VoidCallback onSelection;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(
        layout.horizontalPadding,
        8,
        layout.horizontalPadding,
        layout.showBottomNav ? 160 : 120,
      ),
      children: [
        const _SosWarningBanner(),
        const SizedBox(height: 24),
        const LocationPicker(),
        const SizedBox(height: 32),
        Text('Select your Resonance', style: AppTypography.headlineSm),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: layout.moodGridColumns,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: layout.isMobile ? 1.35 : 0.75,
          ),
          itemCount: MoodType.values.length,
          itemBuilder: (_, i) {
            final mood = MoodType.values[i];
            return MoodCard(
              mood: mood,
              selected: state.selectedMoodType == mood,
              onTap: () {
                onSelection();
                state.setMood(mood);
              },
            );
          },
        ),
        const SizedBox(height: 32),
        Text('With whom?', style: AppTypography.headlineSm),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: CompanionType.values.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final c = CompanionType.values[i];
              return CompanionCard(
                type: c,
                selected: state.companion == c,
                onTap: () {
                  onSelection();
                  state.setCompanion(c);
                },
              );
            },
          ),
        ),
        const SizedBox(height: 32),
        Text('At what hour?', style: AppTypography.headlineSm),
        const SizedBox(height: 12),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: TimeOfDaySlot.values.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final slot = TimeOfDaySlot.values[i];
              return TimeCard(
                slot: slot,
                selected: state.timeSlot == slot,
                onTap: () {
                  onSelection();
                  state.setTimeSlot(slot);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SosWarningBanner extends StatelessWidget {
  const _SosWarningBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.errorContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: [
          Icon(Icons.warning, color: AppColors.error, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'EMERGENCY SERVICES ARE ONE TAP AWAY.',
              style: AppTypography.labelCaps.copyWith(
                fontSize: 10,
                color: AppColors.onSurfaceVariant,
                letterSpacing: 0.12,
              ),
            ),
          ),
        ],
      ),
    )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .fade(begin: 0.85, end: 1, duration: 1500.ms, curve: Curves.easeInOut);
  }
}

class _SelectorStickyFooter extends StatelessWidget {
  const _SelectorStickyFooter({
    required this.state,
    required this.horizontalPad,
    required this.onFindPlaces,
  });

  final AppState state;
  final double horizontalPad;
  final VoidCallback? onFindPlaces;

  @override
  Widget build(BuildContext context) {
    final enabled = onFindPlaces != null;
    final layout = context.responsive;

    return Padding(
      padding: EdgeInsets.only(
        bottom: layout.showBottomNav ? 88 : 24,
        left: horizontalPad,
        right: horizontalPad,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: layout.contentMaxWidth),
        child: GlassPanel(
          borderRadius: BorderRadius.circular(999),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      if (state.hasValidLocation) _SummaryChip(text: state.locationChip, filled: true),
                      if (state.selectedMoodType != null)
                        _SummaryChip(text: state.moodChipLabel, filled: false),
                      _SummaryChip(text: state.companion.chipLabel, filled: false, muted: true),
                      _SummaryChip(text: state.timeSlot.chipLabel, filled: false, muted: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _FindPlacesButton(enabled: enabled, onPressed: onFindPlaces),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.text,
    required this.filled,
    this.muted = false,
  });

  final String text;
  final bool filled;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: filled
              ? AppColors.primary
              : (muted ? AppColors.secondaryContainer : AppColors.primaryFixed),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          text,
          style: AppTypography.labelCaps.copyWith(
            fontSize: 10,
            color: filled
                ? AppColors.onPrimary
                : (muted ? AppColors.onSecondaryContainer : AppColors.primary),
          ),
        ),
      ),
    );
  }
}

class _FindPlacesButton extends StatelessWidget {
  const _FindPlacesButton({required this.enabled, this.onPressed});

  final bool enabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.explore_outlined,
          color: enabled ? AppColors.onPrimary : AppColors.onPrimary.withValues(alpha: 0.5),
          size: 16,
        ),
        const SizedBox(width: 8),
        Text(
          'FIND HIDDEN PLACES',
          style: AppTypography.labelCaps.copyWith(
            color: enabled ? AppColors.onPrimary : AppColors.onPrimary.withValues(alpha: 0.5),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );

    if (!enabled) {
      return Material(
        color: AppColors.outline.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: child,
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryContainer,
            AppColors.primary,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        elevation: 0,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: child,
          ),
        ),
      ),
    );
  }
}
