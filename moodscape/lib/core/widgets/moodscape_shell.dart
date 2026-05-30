import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

enum MoodscapeNavTab { explore, moods, journal, settings }

class MoodscapeHeader extends StatelessWidget implements PreferredSizeWidget {
  const MoodscapeHeader({
    super.key,
    this.showBack = false,
    this.onBack,
    this.trailing,
    this.showSearch = false,
  });

  final bool showBack;
  final VoidCallback? onBack;
  final List<Widget>? trailing;
  final bool showSearch;

  @override
  Size get preferredSize => const Size.fromHeight(AppSpacing.headerHeight);

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: AppBar(
          leading: showBack
              ? IconButton(
                  icon: const Icon(Icons.arrow_back, color: AppColors.primary),
                  onPressed: onBack ?? () => Navigator.maybePop(context),
                )
              : IconButton(
                  icon: const Icon(Icons.menu, color: AppColors.primary),
                  onPressed: () {},
                ),
          title: Text('MoodScape', style: AppTypography.headlineMd),
          actions: [
            if (showSearch)
              IconButton(
                icon: const Icon(Icons.search, color: AppColors.primary),
                onPressed: () {},
              ),
            ...(trailing ?? [
              IconButton(
                icon: const Icon(Icons.bookmark_border, color: AppColors.primary),
                onPressed: () {},
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class MoodscapeBottomNav extends StatelessWidget {
  const MoodscapeBottomNav({
    super.key,
    required this.current,
    required this.onTabSelected,
  });

  final MoodscapeNavTab current;
  final ValueChanged<MoodscapeNavTab> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.8),
            border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
            boxShadow: const [
              BoxShadow(
                color: AppColors.ambientShadow,
                blurRadius: 40,
                offset: Offset(0, -10),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavItem(
                    icon: Icons.explore_outlined,
                    activeIcon: Icons.explore,
                    label: 'Explore',
                    active: current == MoodscapeNavTab.explore,
                    onTap: () => onTabSelected(MoodscapeNavTab.explore),
                  ),
                  _NavItem(
                    icon: Icons.psychology_outlined,
                    activeIcon: Icons.psychology,
                    label: 'Moods',
                    active: current == MoodscapeNavTab.moods,
                    onTap: () => onTabSelected(MoodscapeNavTab.moods),
                  ),
                  _NavItem(
                    icon: Icons.auto_stories_outlined,
                    activeIcon: Icons.auto_stories,
                    label: 'Journal',
                    active: current == MoodscapeNavTab.journal,
                    onTap: () => onTabSelected(MoodscapeNavTab.journal),
                  ),
                  _NavItem(
                    icon: Icons.settings_outlined,
                    activeIcon: Icons.settings,
                    label: 'Settings',
                    active: current == MoodscapeNavTab.settings,
                    onTap: () => onTabSelected(MoodscapeNavTab.settings),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.onSurfaceVariant.withValues(alpha: 0.6);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(active ? activeIcon : icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label.toUpperCase(),
              style: AppTypography.labelCaps.copyWith(
                color: color,
                fontSize: 10,
                fontWeight: active ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
