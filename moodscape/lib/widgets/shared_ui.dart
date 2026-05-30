import 'dart:ui';

import 'package:flutter/material.dart';

import '../app/theme.dart';

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.borderRadius,
    this.padding,
    this.useWhiteFill = false,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool useWhiteFill;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(AppSpacing.radiusXl),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: useWhiteFill ? AppColors.glassFillWhite : AppColors.glassFill,
            borderRadius: borderRadius ?? BorderRadius.circular(AppSpacing.radiusXl),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            boxShadow: [
              BoxShadow(color: AppColors.ambientShadow, blurRadius: 40, offset: const Offset(0, 10)),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class SosFab extends StatelessWidget {
  const SosFab({super.key, required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 12,
      borderRadius: BorderRadius.circular(999),
      color: AppColors.error,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.emergency_share, color: AppColors.onError, size: 20),
              const SizedBox(width: 8),
              Text('SOS', style: AppTypography.labelCaps.copyWith(color: AppColors.onError, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

enum NavTab { explore, moods, journal, settings }

class MoodscapeBottomNav extends StatelessWidget {
  const MoodscapeBottomNav({super.key, required this.current, required this.onTab});

  final NavTab current;
  final ValueChanged<NavTab> onTab;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          color: AppColors.surface.withValues(alpha: 0.8),
          child: SafeArea(
            top: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _item(NavTab.explore, Icons.explore, 'Explore'),
                _item(NavTab.moods, Icons.psychology, 'Moods'),
                _item(NavTab.journal, Icons.auto_stories, 'Journal'),
                _item(NavTab.settings, Icons.settings, 'Settings'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(NavTab tab, IconData icon, String label) {
    final active = current == tab;
    final color = active ? AppColors.primary : AppColors.onSurfaceVariant.withValues(alpha: 0.6);
    return InkWell(
      onTap: () => onTab(tab),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 4),
            Text(label.toUpperCase(), style: AppTypography.labelCaps.copyWith(color: color, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class MoodscapeHeader extends StatelessWidget implements PreferredSizeWidget {
  const MoodscapeHeader({super.key, this.showBack = false, this.onBack, this.onSos});

  final bool showBack;
  final VoidCallback? onBack;
  final VoidCallback? onSos;

  @override
  Size get preferredSize => Size.fromHeight(AppSpacing.headerHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: showBack
          ? IconButton(icon: const Icon(Icons.arrow_back), onPressed: onBack ?? () => Navigator.pop(context))
          : IconButton(icon: const Icon(Icons.menu), onPressed: () {}),
      title: Text('MoodScape', style: AppTypography.headlineMd),
      actions: [
        if (onSos != null)
          IconButton(
            icon: Icon(Icons.crisis_alert_outlined, color: AppColors.error),
            tooltip: 'Emergency SOS',
            onPressed: onSos,
          ),
        IconButton(icon: const Icon(Icons.bookmark_border), onPressed: () {}),
      ],
    );
  }
}
