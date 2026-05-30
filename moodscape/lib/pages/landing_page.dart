import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../app/responsive.dart';
import '../utils/constants.dart';
import '../widgets/shared_ui.dart';

/// Stitch landing screen — Phase 3 Step 6.
class LandingPage extends StatefulWidget {
  const LandingPage({
    super.key,
    required this.onExplore,
    required this.onSaved,
    required this.onSettings,
    required this.onFeedback,
    required this.onSos,
  });

  final VoidCallback onExplore;
  final VoidCallback onSaved;
  final VoidCallback onSettings;
  final VoidCallback onFeedback;
  final VoidCallback onSos;

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> with TickerProviderStateMixin {
  static const _entranceDuration = Duration(milliseconds: 800);
  static const _entranceCurve = Curves.easeOutCubic;
  static const _taglineDelay = Duration(milliseconds: 200);
  static const _ctaDelay = Duration(milliseconds: 400);

  late final AnimationController _heroFloatController;
  late final AnimationController _pulseController;
  late final AnimationController _entranceController;

  late final Animation<double> _heroScale;
  late final Animation<double> _heroTranslateY;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoSlideY;
  late final Animation<double> _taglineOpacity;
  late final Animation<double> _taglineSlideY;
  late final Animation<double> _ctaOpacity;
  late final Animation<double> _ctaSlideY;
  late final Animation<double> _pulseScale;
  late final Animation<double> _pulseGlow;

  @override
  void initState() {
    super.initState();

    _heroFloatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat(reverse: true);

    _heroScale = Tween<double>(begin: 1.05, end: 1.08).animate(
      CurvedAnimation(parent: _heroFloatController, curve: Curves.easeInOut),
    );
    _heroTranslateY = Tween<double>(begin: 0, end: -15).animate(
      CurvedAnimation(parent: _heroFloatController, curve: Curves.easeInOut),
    );

    _entranceController = AnimationController(
      vsync: this,
      duration: _entranceDuration + _ctaDelay,
    )..forward();

    _logoOpacity = _fadeInterval(Duration.zero, _entranceDuration);
    _logoSlideY = _slideInterval(Duration.zero, _entranceDuration, begin: 24);

    final taglineStart = _taglineDelay;
    _taglineOpacity = _fadeInterval(taglineStart, _entranceDuration);
    _taglineSlideY = _slideInterval(taglineStart, _entranceDuration, begin: 20);

    final ctaStart = _ctaDelay;
    _ctaOpacity = _fadeInterval(ctaStart, _entranceDuration);
    _ctaSlideY = _slideInterval(ctaStart, _entranceDuration, begin: 20);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _pulseScale = Tween<double>(begin: 1, end: 1.03).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseGlow = Tween<double>(begin: 0.3, end: 0.5).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  Animation<double> _fadeInterval(Duration delay, Duration duration) {
    final total = _entranceController.duration!;
    return Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Interval(
          delay.inMilliseconds / total.inMilliseconds,
          (delay + duration).inMilliseconds / total.inMilliseconds,
          curve: _entranceCurve,
        ),
      ),
    );
  }

  Animation<double> _slideInterval(Duration delay, Duration duration, {required double begin}) {
    final total = _entranceController.duration!;
    return Tween<double>(begin: begin, end: 0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Interval(
          delay.inMilliseconds / total.inMilliseconds,
          (delay + duration).inMilliseconds / total.inMilliseconds,
          curve: _entranceCurve,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _heroFloatController.dispose();
    _pulseController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final layout = context.responsive;
    final horizontalMargin = layout.horizontalPadding;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          _HeroBackground(
            scale: _heroScale,
            translateY: _heroTranslateY,
          ),
          const _MistOverlay(),
          SafeArea(
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  right: horizontalMargin,
                  child: _LandingHeader(
                    onSaved: widget.onSaved,
                    onSettings: widget.onSettings,
                    onFeedback: widget.onFeedback,
                    onSos: widget.onSos,
                  ),
                ),
                Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: horizontalMargin),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 672),
                      child: AnimatedBuilder(
                        animation: _entranceController,
                        builder: (context, child) {
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _AnimatedBlock(
                                opacity: _logoOpacity.value,
                                offsetY: _logoSlideY.value,
                                child: _BrandTitle(isWide: !layout.isMobile),
                              ),
                              const SizedBox(height: 16),
                              _AnimatedBlock(
                                opacity: _taglineOpacity.value,
                                offsetY: _taglineSlideY.value,
                                child: _Tagline(),
                              ),
                              const SizedBox(height: 48),
                              _AnimatedBlock(
                                opacity: _ctaOpacity.value,
                                offsetY: _ctaSlideY.value,
                                child: _ExploreCta(
                                  pulseScale: _pulseScale.value,
                                  pulseGlow: _pulseGlow.value,
                                  onPressed: widget.onExplore,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 48,
                  child: _ScrollHint(),
                ),
                Positioned(
                  right: horizontalMargin,
                  bottom: 48,
                  child: SosFab(onPressed: widget.onSos),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroBackground extends StatelessWidget {
  const _HeroBackground({
    required this.scale,
    required this.translateY,
  });

  final Animation<double> scale;
  final Animation<double> translateY;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([scale, translateY]),
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, translateY.value),
          child: Transform.scale(
            scale: scale.value,
            child: child,
          ),
        );
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          CachedNetworkImage(
            imageUrl: AppConstants.heroForest,
            fit: BoxFit.cover,
            placeholder: (_, __) => ColoredBox(color: AppColors.primaryContainer),
            errorWidget: (_, __, ___) => ColoredBox(
              color: AppColors.primaryContainer,
              child: Icon(Icons.landscape, size: 64, color: AppColors.primaryFixedDim),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppGradients.heroVignette,
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppGradients.heroBottom,
            ),
          ),
        ],
      ),
    );
  }
}

class _MistOverlay extends StatelessWidget {
  const _MistOverlay();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 0.85,
            colors: [
              AppColors.secondaryFixed.withValues(alpha: 0.15),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}

class _LandingHeader extends StatelessWidget {
  const _LandingHeader({
    required this.onSaved,
    required this.onSettings,
    required this.onFeedback,
    required this.onSos,
  });

  final VoidCallback onSaved;
  final VoidCallback onSettings;
  final VoidCallback onFeedback;
  final VoidCallback onSos;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _HeaderIconButton(
          icon: Icons.favorite_border,
          semanticLabel: 'Saved places',
          onPressed: onSaved,
        ),
        const SizedBox(width: 24),
        _HeaderIconButton(
          icon: Icons.settings_outlined,
          semanticLabel: 'Settings',
          onPressed: onSettings,
        ),
        const SizedBox(width: 24),
        _HeaderIconButton(
          icon: Icons.star_outline,
          semanticLabel: 'Feedback',
          onPressed: onFeedback,
        ),
        const SizedBox(width: 24),
        _HeaderIconButton(
          icon: Icons.crisis_alert_outlined,
          semanticLabel: 'Emergency SOS',
          onPressed: onSos,
          iconColor: AppColors.secondaryFixed,
        ),
      ],
    );
  }
}

class _HeaderIconButton extends StatefulWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.iconColor,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onPressed;
  final Color? iconColor;

  @override
  State<_HeaderIconButton> createState() => _HeaderIconButtonState();
}

class _HeaderIconButtonState extends State<_HeaderIconButton> {
  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: IconButton(
        onPressed: widget.onPressed,
        iconSize: 28,
        splashRadius: 24,
        color: widget.iconColor ?? AppColors.secondaryFixed,
        style: IconButton.styleFrom(
          foregroundColor: AppColors.secondaryFixed,
        ),
        icon: Icon(widget.icon),
      ),
    );
  }
}

class _BrandTitle extends StatelessWidget {
  const _BrandTitle({required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final style = (isWide ? AppTypography.displayLg : AppTypography.displayLgMobile).copyWith(
      color: AppColors.tertiaryFixedDim,
      shadows: const [
        Shadow(blurRadius: 24, color: Colors.black26),
        Shadow(blurRadius: 8, offset: Offset(0, 2), color: Colors.black12),
      ],
    );

    return Text(
      'MoodScape',
      textAlign: TextAlign.center,
      style: style,
    );
  }
}

class _Tagline extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text(
      'Discover secret places. Feel the city differently.',
      textAlign: TextAlign.center,
      style: AppTypography.bodyLg.copyWith(
        color: AppColors.secondaryFixed.withValues(alpha: 0.9),
        letterSpacing: 0.5,
      ),
    );
  }
}

class _ExploreCta extends StatelessWidget {
  const _ExploreCta({
    required this.pulseScale,
    required this.pulseGlow,
    required this.onPressed,
  });

  final double pulseScale;
  final double pulseGlow;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: pulseScale,
      child: Material(
        elevation: 0,
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: Ink(
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppRadius.full),
              boxShadow: [
                BoxShadow(
                  color: AppColors.tertiaryContainer.withValues(alpha: pulseGlow),
                  blurRadius: 20 + pulseGlow * 20,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'EXPLORE NOW',
                    style: AppTypography.labelCaps.copyWith(
                      color: AppColors.secondaryFixed,
                      letterSpacing: 2.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.east, color: AppColors.secondaryFixed, size: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScrollHint extends StatefulWidget {
  const _ScrollHint();

  @override
  State<_ScrollHint> createState() => _ScrollHintState();
}

class _ScrollHintState extends State<_ScrollHint> with SingleTickerProviderStateMixin {
  late final AnimationController _bounce;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(vsync: this, duration: AppAnimations.scrollBounce)..repeat();
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _bounce,
      builder: (context, child) {
        final t = _bounce.value;
        double offset = 0;
        if (t < 0.2) {
          offset = 0;
        } else if (t < 0.4) {
          offset = -8 * ((t - 0.2) / 0.2);
        } else if (t < 0.6) {
          offset = -8 + 4 * ((t - 0.4) / 0.2);
        } else {
          offset = -4 * (1 - (t - 0.6) / 0.4);
        }
        return Transform.translate(offset: Offset(0, offset), child: child);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'SCROLL TO BEGIN',
            style: AppTypography.labelCaps.copyWith(
              color: AppColors.secondaryFixed.withValues(alpha: 0.7),
              letterSpacing: 2,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 8),
          Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.secondaryFixed.withValues(alpha: 0.7),
          ),
        ],
      ),
    );
  }
}

class _AnimatedBlock extends StatelessWidget {
  const _AnimatedBlock({
    required this.opacity,
    required this.offsetY,
    required this.child,
  });

  final double opacity;
  final double offsetY;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity.clamp(0, 1),
      child: Transform.translate(
        offset: Offset(0, offsetY),
        child: child,
      ),
    );
  }
}
