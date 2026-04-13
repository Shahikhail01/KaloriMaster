import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class ScanButton extends StatefulWidget {
  final VoidCallback onTap;
  final bool isScanning;

  const ScanButton({super.key, required this.onTap, required this.isScanning});

  @override
  State<ScanButton> createState() => _ScanButtonState();
}

class _ScanButtonState extends State<ScanButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.isScanning ? null : widget.onTap,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) {
          return Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: widget.isScanning
                  ? AppColors.primaryLight
                  : AppColors.primary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withAlpha(
                    widget.isScanning
                        ? (80 + (_pulse.value * 80)).toInt()
                        : 80,
                  ),
                  blurRadius: widget.isScanning ? 20 + _pulse.value * 10 : 16,
                  spreadRadius: widget.isScanning ? _pulse.value * 4 : 0,
                ),
              ],
            ),
            child: widget.isScanning
                ? const Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.camera_alt, color: Colors.white, size: 32),
          );
        },
      ),
    );
  }
}
