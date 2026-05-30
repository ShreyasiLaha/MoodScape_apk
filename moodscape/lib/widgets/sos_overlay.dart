import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../models/sos_contact.dart';
import '../providers/app_state.dart';
import '../services/sos_service.dart';
import '../utils/constants.dart';
import 'shared_ui.dart';
import 'sos_pin_pad.dart';

enum _PinMode { none, cancel, close }

/// Full-screen emergency SOS flow (Stitch global_sos_flow).
class SosOverlay extends StatefulWidget {
  const SosOverlay({super.key, required this.onExit});

  final VoidCallback onExit;

  @override
  State<SosOverlay> createState() => _SosOverlayState();
}

class _SosOverlayState extends State<SosOverlay> with SingleTickerProviderStateMixin {
  _PinMode _pinMode = _PinMode.none;
  String _pinInput = '';
  String? _pinError;
  late final AnimationController _successController;

  @override
  void initState() {
    super.initState();
    _successController = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  }

  @override
  void dispose() {
    _successController.dispose();
    super.dispose();
  }

  void _handleCancelSafe(AppState state) {
    if (state.hasSosPin) {
      setState(() {
        _pinMode = _PinMode.cancel;
        _pinInput = '';
        _pinError = null;
      });
      state.sos.cancelCountdown();
    } else {
      state.sos.reset();
      widget.onExit();
    }
  }

  void _handleClose(AppState state) {
    if (state.hasSosPin) {
      setState(() {
        _pinMode = _PinMode.close;
        _pinInput = '';
        _pinError = null;
      });
    } else {
      state.sos.reset();
      widget.onExit();
    }
  }

  void _onPinDigit(String digit, AppState state) {
    if (_pinInput.length >= SosPinPad.maxPinLength) return;
    setState(() {
      _pinInput += digit;
      _pinError = null;
    });

    final expectedLen = (state.sosPin?.length ?? SosPinPad.maxPinLength)
        .clamp(SosPinPad.minLength, SosPinPad.maxPinLength);

    if (_pinInput.length >= expectedLen) {
      if (state.validatePin(_pinInput)) {
        state.sos.reset();
        setState(() {
          _pinMode = _PinMode.none;
          _pinInput = '';
        });
        widget.onExit();
      } else {
        setState(() => _pinError = 'Incorrect PIN. Try again or send SOS.');
      }
    }
  }

  void _sendSosAnyway(AppState state) {
    setState(() {
      _pinMode = _PinMode.none;
      _pinInput = '';
      _pinError = null;
    });
    state.sos.sendNow();
    _successController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final sos = state.sos;

    return Material(
      child: StreamBuilder<SosStatus>(
        stream: sos.statusStream,
        initialData: sos.status,
        builder: (context, statusSnap) {
          final status = statusSnap.data ?? sos.status;
          final counting = status == SosStatus.countingDown;
          final sent = status == SosStatus.alertSent;

          if (sent && _successController.status == AnimationStatus.dismissed) {
            _successController.forward();
          }

          return AnimatedContainer(
            duration: AppAnimations.sosBackgroundTransition,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: counting
                    ? [const Color(0xFF800000), AppColors.error, const Color(0xFF4D0000)]
                    : [AppColors.primaryContainer, AppColors.primary, Colors.black],
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                _AtmospherePulse(active: counting),
                SafeArea(
                  child: sent
                      ? _AlertSentView(
                          state: state,
                          successAnimation: _successController,
                          onSendSms: () => sos.openSms(
                            contacts: state.emergencyContacts,
                            location: state.location,
                          ),
                          onClose: () => _handleClose(state),
                        )
                      : StreamBuilder<int>(
                          stream: sos.tickStream,
                          initialData: sos.secondsRemaining,
                          builder: (context, tick) {
                            return _CountdownView(
                              seconds: tick.data ?? sos.secondsRemaining,
                              total: AppConstants.sosCountdownSeconds,
                              onSendNow: () {
                                sos.sendNow();
                                _successController.forward(from: 0);
                              },
                              onCancelSafe: () => _handleCancelSafe(state),
                            );
                          },
                        ),
                ),
                if (_pinMode != _PinMode.none)
                  SosPinPad(
                    title: 'Enter PIN',
                    subtitle: _pinMode == _PinMode.cancel
                        ? 'Confirm identity to cancel emergency alert'
                        : 'Confirm identity to close emergency session',
                    digits: _pinInput,
                    maxLength: SosPinPad.maxPinLength,
                    errorText: _pinError,
                    onDigit: (d) => _onPinDigit(d, state),
                    onBackspace: () {
                      if (_pinInput.isEmpty) return;
                      setState(() {
                        _pinInput = _pinInput.substring(0, _pinInput.length - 1);
                        _pinError = null;
                      });
                    },
                    onBack: () {
                      final wasCancel = _pinMode == _PinMode.cancel;
                      final resumeCountdown = wasCancel && status != SosStatus.alertSent;
                      setState(() {
                        _pinMode = _PinMode.none;
                        _pinInput = '';
                        _pinError = null;
                      });
                      if (resumeCountdown) {
                        sos.startCountdown();
                      }
                    },
                    footerActionLabel: 'SEND SOS ANYWAY',
                    onFooterAction: () => _sendSosAnyway(state),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AtmospherePulse extends StatelessWidget {
  const _AtmospherePulse({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    if (!active) return const SizedBox.shrink();

    return Stack(
      children: [
        Positioned(
          top: -MediaQuery.sizeOf(context).height * 0.1,
          left: -MediaQuery.sizeOf(context).width * 0.1,
          child: _PulseBlob(color: AppColors.errorContainer.withValues(alpha: 0.35), size: 280),
        ),
        Positioned(
          bottom: -MediaQuery.sizeOf(context).height * 0.1,
          right: -MediaQuery.sizeOf(context).width * 0.1,
          child: _PulseBlob(color: AppColors.primary.withValues(alpha: 0.25), size: 260),
        ),
      ],
    );
  }
}

class _PulseBlob extends StatefulWidget {
  const _PulseBlob({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  State<_PulseBlob> createState() => _PulseBlobState();
}

class _PulseBlobState extends State<_PulseBlob> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppAnimations.sosPulseRing)
      ..repeat(reverse: true);
    _scale = Tween<double>(begin: 0.8, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: AppAnimations.sosPulseRingCurve),
    );
    _opacity = Tween<double>(begin: 0.5, end: 0.3).animate(
      CurvedAnimation(parent: _controller, curve: AppAnimations.sosPulseRingCurve),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scale.value,
          child: Opacity(
            opacity: _opacity.value,
            child: child,
          ),
        );
      },
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color),
      ),
    );
  }
}

class _CountdownView extends StatelessWidget {
  const _CountdownView({
    required this.seconds,
    required this.total,
    required this.onSendNow,
    required this.onCancelSafe,
  });

  final int seconds;
  final int total;
  final VoidCallback onSendNow;
  final VoidCallback onCancelSafe;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const Spacer(),
          Text(
            'EMERGENCY SOS',
            style: AppTypography.headlineMd.copyWith(color: AppColors.primaryFixed),
          ),
          const SizedBox(height: 8),
          Text(
            'Local authorities and emergency contacts will be notified.',
            style: AppTypography.bodyMd.copyWith(color: Colors.white.withValues(alpha: 0.8)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          _SosCountdownTimer(seconds: seconds, total: total),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onSendNow,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size.fromHeight(56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                'SEND ALERT NOW',
                style: AppTypography.labelCaps.copyWith(color: AppColors.onPrimary),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onCancelSafe,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: AppColors.glassFillWhite,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                "CANCEL — I'M SAFE",
                style: AppTypography.labelCaps.copyWith(color: AppColors.tertiaryFixed),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SosCountdownTimer extends StatefulWidget {
  const _SosCountdownTimer({required this.seconds, required this.total});

  final int seconds;
  final int total;

  @override
  State<_SosCountdownTimer> createState() => _SosCountdownTimerState();
}

class _SosCountdownTimerState extends State<_SosCountdownTimer> with TickerProviderStateMixin {
  late final AnimationController _pulseRing;
  late final AnimationController _tickBump;

  @override
  void initState() {
    super.initState();
    _pulseRing = AnimationController(vsync: this, duration: AppAnimations.sosPulseRing)..repeat();
    _tickBump = AnimationController(vsync: this, duration: AppAnimations.fast);
  }

  @override
  void didUpdateWidget(covariant _SosCountdownTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seconds != widget.seconds) {
      _tickBump.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pulseRing.dispose();
    _tickBump.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = 1 - (widget.seconds / widget.total);
    final tickScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.12), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.12, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _tickBump, curve: AppAnimations.interactiveCardCurve));

    return SizedBox(
      width: 256,
      height: 256,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _pulseRing,
            builder: (context, child) {
              final wave = math.sin(_pulseRing.value * math.pi);
              final scale = 0.8 + (0.3 * wave);
              final opacity = 0.5 - (0.2 * wave);
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: 230,
                  height: 230,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withValues(alpha: opacity), width: 2),
                  ),
                ),
              );
            },
          ),
          CustomPaint(
            size: const Size(256, 256),
            painter: _RingPainter(progress: progress),
          ),
          ScaleTransition(
            scale: tickScale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${widget.seconds}',
                  style: AppTypography.displayLg.copyWith(color: Colors.white, fontSize: 56),
                ),
                Text(
                  'SECONDS',
                  style: AppTypography.labelCaps.copyWith(
                    color: Colors.white.withValues(alpha: 0.7),
                    letterSpacing: 0.14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const radius = 110.0;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) => oldDelegate.progress != progress;
}

class _AlertSentView extends StatelessWidget {
  const _AlertSentView({
    required this.state,
    required this.successAnimation,
    required this.onSendSms,
    required this.onClose,
  });

  final AppState state;
  final AnimationController successAnimation;
  final VoidCallback onSendSms;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final contacts = state.emergencyContacts;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          ScaleTransition(
            scale: CurvedAnimation(parent: successAnimation, curve: Curves.elasticOut),
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 24),
                ],
              ),
              child: const Icon(Icons.check_circle, color: Colors.white, size: 52),
            ),
          ),
          const SizedBox(height: 16),
          Text('Alert Sent', style: AppTypography.headlineMd.copyWith(color: Colors.white)),
          const SizedBox(height: 8),
          Text(
            'Emergency contacts have been notified. Your live location is ready to share.',
            style: AppTypography.bodyMd.copyWith(color: Colors.white.withValues(alpha: 0.7)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 160,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(imageUrl: AppConstants.sosMap, fit: BoxFit.cover),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Colors.black.withValues(alpha: 0.6), Colors.transparent],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: AppColors.error,
                              shape: BoxShape.circle,
                            ),
                          ).animate(onPlay: (c) => c.repeat(reverse: true)).fade(begin: 0.4, end: 1),
                          const SizedBox(width: 8),
                          Text(
                            'LIVE LOCATION SHARING',
                            style: AppTypography.labelCaps.copyWith(color: Colors.white, fontSize: 9),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          GlassPanel(
            useWhiteFill: true,
            borderRadius: BorderRadius.circular(24),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'EMERGENCY CONTACTS',
                  style: AppTypography.labelCaps.copyWith(
                    color: AppColors.primary.withValues(alpha: 0.6),
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 16),
                if (contacts.isEmpty)
                  Text(
                    'No contacts configured. Add them in Settings.',
                    style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                  )
                else
                  ...contacts.asMap().entries.map((e) {
                    final c = e.value;
                    return Padding(
                      padding: EdgeInsets.only(bottom: e.key < contacts.length - 1 ? 12 : 0),
                      child: _ContactRow(contact: c, index: e.key),
                    );
                  }),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onSendSms,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.error,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              ),
              icon: const Icon(Icons.sms_outlined),
              label: Text(
                'SEND SMS',
                style: AppTypography.labelCaps.copyWith(color: AppColors.onError),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onClose,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                side: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              ),
              child: Text(
                'CLOSE',
                style: AppTypography.labelCaps.copyWith(color: Colors.white.withValues(alpha: 0.85)),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.contact, required this.index});

  final SosContact contact;
  final int index;

  @override
  Widget build(BuildContext context) {
    final initial = contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?';
    final role = contact.isPrimary ? 'Primary Contact' : 'Emergency Contact ${index + 1}';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.secondaryFixed,
            foregroundColor: AppColors.onSecondaryContainer,
            child: Text(initial, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(contact.name, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.bold)),
                Text(
                  contact.phone,
                  style: TextStyle(fontSize: 13, color: AppColors.onSurface.withValues(alpha: 0.65)),
                ),
                Text(role, style: TextStyle(fontSize: 11, color: AppColors.onSurface.withValues(alpha: 0.5))),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'NOTIFIED',
                style: AppTypography.labelCaps.copyWith(color: AppColors.tertiary, fontSize: 9),
              ),
              const SizedBox(width: 4),
              Icon(Icons.done_all, size: 16, color: AppColors.tertiary),
            ],
          ),
        ],
      ),
    );
  }
}
