// ─────────────────────────────────────────────────────────────────────────────
// camera_preview_widget.dart – Live camera feed with weight overlay.
// ─────────────────────────────────────────────────────────────────────────────
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shift_provider.dart';
import '../utils/constants.dart';
import 'weight_display.dart';

class CameraPreviewWidget extends StatelessWidget {
  const CameraPreviewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ShiftProvider>(
      builder: (context, provider, _) {
        final controller = provider.cameraController;

        if (controller == null || !provider.cameraReady) {
          return Container(
            height: 260,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(AppSizes.borderRadius),
            ),
            alignment: Alignment.center,
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.videocam_off, color: AppColors.textSecondary, size: 48),
                SizedBox(height: 12),
                Text(
                  'Camera initialising...',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppFonts.body,
                  ),
                ),
              ],
            ),
          );
        }

        return ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.borderRadius),
          child: SizedBox(
            height: 260,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Camera feed
                CameraPreview(controller),

                // Semi-transparent gradient at bottom
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: 100,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.8),
                        ],
                      ),
                    ),
                  ),
                ),

                // Weight overlay at bottom centre
                Positioned(
                  bottom: 12,
                  left: 12,
                  right: 12,
                  child: Center(
                    child: WeightDisplay(
                      weight: provider.lastDetectedWeight,
                      stable: provider.weightStable,
                      logMessage: provider.lastLogMessage,
                      ocrFailCount: provider.ocrFailCount,
                    ),
                  ),
                ),

                // "LIVE" indicator
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.fiber_manual_record,
                            color: Colors.white, size: 10),
                        SizedBox(width: 4),
                        Text(
                          'LIVE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
