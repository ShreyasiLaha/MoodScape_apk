import 'package:flutter/material.dart';

import '../app/theme.dart';
import 'shared_ui.dart';

/// Numeric PIN pad with dot indicators (4–6 digits).
class SosPinPad extends StatelessWidget {
  const SosPinPad({
    super.key,
    required this.title,
    required this.subtitle,
    required this.digits,
    required this.maxLength,
    required this.onDigit,
    required this.onBackspace,
    required this.onBack,
    this.errorText,
    this.footerActionLabel,
    this.onFooterAction,
  });

  final String title;
  final String subtitle;
  final String digits;
  final int maxLength;
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onBack;
  final String? errorText;
  final String? footerActionLabel;
  final VoidCallback? onFooterAction;

  static const int minLength = 4;
  static const int maxPinLength = 6;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.82),
      child: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: GlassPanel(
                  useWhiteFill: true,
                  borderRadius: BorderRadius.circular(40),
                  padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(title, style: AppTypography.headlineSm, textAlign: TextAlign.center),
                        const SizedBox(height: 8),
                        Text(
                          subtitle,
                          style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 28),
                        _PinDots(filled: digits.length, max: maxLength),
                        if (errorText != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            errorText!,
                            style: TextStyle(color: AppColors.error, fontSize: 13),
                            textAlign: TextAlign.center,
                          ),
                        ],
                        const SizedBox(height: 28),
                        _Keypad(onDigit: onDigit, onBackspace: onBackspace),
                        if (footerActionLabel != null && onFooterAction != null) ...[
                          const SizedBox(height: 20),
                          TextButton(
                            onPressed: onFooterAction,
                            child: Text(
                              footerActionLabel!,
                              style: AppTypography.labelCaps.copyWith(
                                color: AppColors.tertiary,
                                fontSize: 11,
                                letterSpacing: 0.12,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: onBack,
                          child: Text(
                            'BACK',
                            style: AppTypography.labelCaps.copyWith(
                              color: AppColors.outline,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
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

class _PinDots extends StatelessWidget {
  const _PinDots({required this.filled, required this.max});

  final int filled;
  final int max;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(max, (i) {
        final active = i < filled;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: active ? 14 : 12,
            height: active ? 14 : 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? AppColors.primary : Colors.transparent,
              border: Border.all(color: AppColors.primary, width: 2),
            ),
          ),
        );
      }),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onDigit, required this.onBackspace});

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    const keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', '⌫'];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.35,
      ),
      itemCount: keys.length,
      itemBuilder: (context, i) {
        final key = keys[i];
        if (key.isEmpty) return const SizedBox.shrink();
        if (key == '⌫') {
          return _KeyButton(label: key, onTap: onBackspace, subtle: true);
        }
        return _KeyButton(label: key, onTap: () => onDigit(key));
      },
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({required this.label, required this.onTap, this.subtle = false});

  final String label;
  final VoidCallback onTap;
  final bool subtle;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: subtle ? 0.35 : 0.55),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: label == '⌫' ? 20 : 22,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
