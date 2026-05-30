import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../app/theme.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';
import 'shared_ui.dart';
import 'stitch_star_rating.dart';

class FeedbackOverlay extends StatefulWidget {
  const FeedbackOverlay({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  State<FeedbackOverlay> createState() => _FeedbackOverlayState();
}

class _FeedbackOverlayState extends State<FeedbackOverlay> {
  static const _maxCommentLength = 500;

  final _commentController = TextEditingController();
  final _storage = StorageService();

  int _rating = 0;
  bool _submitting = false;
  bool _success = false;
  String? _error;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating < 1) {
      setState(() => _error = 'Please select a star rating.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    await Future<void>.delayed(const Duration(milliseconds: 600));
    await _storage.saveFeedback(
      rating: _rating,
      comment: _commentController.text,
    );

    if (!mounted) return;
    setState(() {
      _submitting = false;
      _success = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CachedNetworkImage(
          imageUrl: AppConstants.feedbackBackdrop,
          fit: BoxFit.cover,
          color: Colors.grey.withValues(alpha: 0.2),
          colorBlendMode: BlendMode.saturation,
        ),
        Container(color: AppColors.primary.withValues(alpha: 0.1)),
        GestureDetector(onTap: widget.onClose, child: Container(color: Colors.black26)),
        Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(AppSpacing.marginMobile),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.95, end: 1).animate(animation),
                    child: child,
                  ),
                );
              },
              child: _success
                  ? _SuccessView(key: const ValueKey('success'), onClose: widget.onClose)
                  : _FeedbackForm(
                      key: const ValueKey('form'),
                      rating: _rating,
                      commentController: _commentController,
                      maxCommentLength: _maxCommentLength,
                      submitting: _submitting,
                      error: _error,
                      onRatingChanged: (r) => setState(() {
                        _rating = r;
                        _error = null;
                      }),
                      onSubmit: _submit,
                      onSkip: widget.onClose,
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FeedbackForm extends StatelessWidget {
  const _FeedbackForm({
    super.key,
    required this.rating,
    required this.commentController,
    required this.maxCommentLength,
    required this.submitting,
    required this.error,
    required this.onRatingChanged,
    required this.onSubmit,
    required this.onSkip,
  });

  final int rating;
  final TextEditingController commentController;
  final int maxCommentLength;
  final bool submitting;
  final String? error;
  final ValueChanged<int> onRatingChanged;
  final VoidCallback onSubmit;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      useWhiteFill: true,
      borderRadius: BorderRadius.circular(32),
      padding: const EdgeInsets.fromLTRB(32, 36, 32, 28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'How was your exploration?',
              style: AppTypography.headlineSm,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Share your thoughts on the serene corners you found today.',
              style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            StitchStarRating(rating: rating, onRatingChanged: onRatingChanged),
            const SizedBox(height: 28),
            Text(
              'COMMENTS',
              style: AppTypography.labelCaps.copyWith(
                color: AppColors.onSurfaceVariant,
                fontSize: 11,
                letterSpacing: 0.12,
              ),
            ),
            const SizedBox(height: 8),
            _CommentField(
              controller: commentController,
              maxLength: maxCommentLength,
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(error!, style: TextStyle(color: AppColors.error, fontSize: 13), textAlign: TextAlign.center),
            ],
            const SizedBox(height: 24),
            SizedBox(
              height: 56,
              child: FilledButton(
                onPressed: submitting ? null : onSubmit,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                ),
                child: submitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(
                        'SUBMIT FEEDBACK',
                        style: AppTypography.labelCaps.copyWith(
                          color: AppColors.onPrimary,
                          letterSpacing: 0.12,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 56,
              child: OutlinedButton(
                onPressed: submitting ? null : onSkip,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.primary.withValues(alpha: 0.12)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                ),
                child: Text(
                  'SKIP FOR NOW',
                  style: AppTypography.labelCaps.copyWith(
                    color: AppColors.onSurfaceVariant,
                    letterSpacing: 0.12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentField extends StatefulWidget {
  const _CommentField({required this.controller, required this.maxLength});

  final TextEditingController controller;
  final int maxLength;

  @override
  State<_CommentField> createState() => _CommentFieldState();
}

class _CommentFieldState extends State<_CommentField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final length = widget.controller.text.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        TextField(
          controller: widget.controller,
          maxLength: widget.maxLength,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Describe the atmosphere...',
            hintStyle: AppTypography.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant.withValues(alpha: 0.45),
            ),
            counterText: '',
            filled: true,
            fillColor: AppColors.surfaceContainerLowest.withValues(alpha: 0.55),
            border: UnderlineInputBorder(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              borderSide: BorderSide(color: AppColors.outlineVariant, width: 2),
            ),
            enabledBorder: UnderlineInputBorder(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              borderSide: BorderSide(color: AppColors.outlineVariant, width: 2),
            ),
            focusedBorder: UnderlineInputBorder(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              borderSide: BorderSide(color: AppColors.tertiary, width: 2),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$length / ${widget.maxLength}',
          style: AppTypography.labelCaps.copyWith(
            fontSize: 10,
            color: length >= widget.maxLength ? AppColors.error : AppColors.outline,
          ),
        ),
      ],
    );
  }
}

class _SuccessView extends StatelessWidget {
  const _SuccessView({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      useWhiteFill: true,
      borderRadius: BorderRadius.circular(32),
      padding: const EdgeInsets.fromLTRB(32, 40, 32, 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primaryFixedDim.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check_circle, color: AppColors.primary, size: 44),
            )
                .animate()
                .scale(
                  begin: const Offset(0.6, 0.6),
                  end: const Offset(1, 1),
                  duration: 600.ms,
                  curve: Curves.elasticOut,
                )
                .fadeIn(duration: 400.ms),
            const SizedBox(height: 24),
            Text(
              'Thank you for helping us find the quiet corners of the world.',
              style: AppTypography.headlineSm,
              textAlign: TextAlign.center,
            )
                .animate()
                .fadeIn(delay: 200.ms, duration: 500.ms)
                .slideY(begin: 0.15, end: 0, curve: Curves.easeOutCubic),
            const SizedBox(height: 12),
            Text(
              'Your contribution keeps our maps alive and secretive.',
              style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 350.ms, duration: 500.ms),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton(
                onPressed: onClose,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                ),
                child: Text(
                  'RETURN TO MAP',
                  style: AppTypography.labelCaps.copyWith(color: AppColors.onPrimary, letterSpacing: 0.12),
                ),
              ),
            ).animate().fadeIn(delay: 450.ms, duration: 400.ms),
          ],
        ),
      ),
    );
  }
}
