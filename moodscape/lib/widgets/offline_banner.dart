import 'package:flutter/material.dart';

import '../app/theme.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.tertiaryFixed.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.cloud_off_outlined, size: 18, color: AppColors.tertiary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'You\'re offline — showing your last saved results.',
                style: AppTypography.bodyMd.copyWith(fontSize: 13, color: AppColors.onSurface),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DiscoveryErrorBanner extends StatelessWidget {
  const DiscoveryErrorBanner({
    super.key,
    required this.message,
    required this.onRetry,
    this.isRetrying = false,
  });

  final String message;
  final VoidCallback onRetry;
  final bool isRetrying;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.errorContainer.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.wifi_off, color: AppColors.error, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(message, style: AppTypography.bodyMd.copyWith(fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: isRetrying ? null : onRetry,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  visualDensity: VisualDensity.compact,
                ),
                icon: isRetrying
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.refresh, size: 18),
                label: Text(
                  isRetrying ? 'RETRYING...' : 'RETRY',
                  style: AppTypography.labelCaps.copyWith(color: AppColors.onPrimary, fontSize: 10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
