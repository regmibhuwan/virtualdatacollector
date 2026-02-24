// ─────────────────────────────────────────────────────────────────────────────
// weight_display.dart – Big bold weight readout overlay.
// ─────────────────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import '../utils/constants.dart';

class WeightDisplay extends StatelessWidget {
  final double? weight;
  final bool stable;
  final String? logMessage;
  final int ocrFailCount;

  const WeightDisplay({
    super.key,
    required this.weight,
    required this.stable,
    this.logMessage,
    this.ocrFailCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    // Show error if OCR is failing repeatedly
    if (ocrFailCount > 5) {
      return _buildContainer(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: AppColors.accent, size: 48),
            const SizedBox(height: 8),
            const Text(
              '📷 Point camera at the scale display',
              style: TextStyle(
                color: AppColors.accent,
                fontSize: AppFonts.subheading,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              '⬇️  Adjust angle or distance',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppFonts.body,
              ),
            ),
          ],
        ),
      );
    }

    // Show log confirmation toast
    if (logMessage != null) {
      return _buildContainer(
        color: AppColors.primary.withValues(alpha: 0.85),
        child: Text(
          logMessage!,
          style: const TextStyle(
            color: Colors.white,
            fontSize: AppFonts.subheading,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    // Show detected weight
    if (weight == null) {
      return _buildContainer(
        child: const Text(
          'Scanning...',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppFonts.subheading,
          ),
        ),
      );
    }

    return _buildContainer(
      color: stable
          ? AppColors.primary.withValues(alpha: 0.85)
          : Colors.black.withValues(alpha: 0.7),
      child: Text(
        '${weight!.toStringAsFixed(2)} kg',
        style: TextStyle(
          color: stable ? Colors.white : AppColors.accent,
          fontSize: AppFonts.weightDisplay,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
          shadows: const [
            Shadow(color: Colors.black, blurRadius: 8, offset: Offset(2, 2)),
          ],
        ),
      ),
    );
  }

  Widget _buildContainer({required Widget child, Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: color ?? Colors.black.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppSizes.borderRadius),
      ),
      child: child,
    );
  }
}
