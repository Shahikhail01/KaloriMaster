import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Stub camera widget — actual camera/OCR is not supported on web.
class CameraWidget extends StatefulWidget {
  final Function(String imagePath) onCapture;
  final bool isScanning;

  const CameraWidget({
    super.key,
    required this.onCapture,
    required this.isScanning,
  });

  @override
  State<CameraWidget> createState() => CameraWidgetState();
}

class CameraWidgetState extends State<CameraWidget> {
  /// No-op on web — camera not available.
  void capture() {}

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black87,
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.no_photography, color: Colors.white54, size: 64),
            SizedBox(height: 16),
            Text(
              'Camera not available on web',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

