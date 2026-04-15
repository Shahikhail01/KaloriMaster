import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../bloc/scanner_cubit.dart';
import '../bloc/scanner_state.dart';
import '../widgets/camera_widget.dart';
import '../widgets/scan_button.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  final GlobalKey<CameraWidgetState> _cameraKey = GlobalKey();

  List<Widget> _buildCornerAccents() {
    const size = 22.0;
    const thick = 3.0;
    const color = AppColors.primary;
    Widget corner(AlignmentGeometry align, BorderRadius br) => Align(
          alignment: align,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              border: Border(
                top: br ==
                            const BorderRadius.only(
                                topLeft: Radius.circular(10)) ||
                        br ==
                            const BorderRadius.only(
                                topRight: Radius.circular(10))
                    ? const BorderSide(color: color, width: thick)
                    : BorderSide.none,
                bottom: br ==
                            const BorderRadius.only(
                                bottomLeft: Radius.circular(10)) ||
                        br ==
                            const BorderRadius.only(
                                bottomRight: Radius.circular(10))
                    ? const BorderSide(color: color, width: thick)
                    : BorderSide.none,
                left: br ==
                            const BorderRadius.only(
                                topLeft: Radius.circular(10)) ||
                        br ==
                            const BorderRadius.only(
                                bottomLeft: Radius.circular(10))
                    ? const BorderSide(color: color, width: thick)
                    : BorderSide.none,
                right: br ==
                            const BorderRadius.only(
                                topRight: Radius.circular(10)) ||
                        br ==
                            const BorderRadius.only(
                                bottomRight: Radius.circular(10))
                    ? const BorderSide(color: color, width: thick)
                    : BorderSide.none,
              ),
              borderRadius: br,
            ),
          ),
        );
    return [
      corner(Alignment.topLeft,
          const BorderRadius.only(topLeft: Radius.circular(10))),
      corner(Alignment.topRight,
          const BorderRadius.only(topRight: Radius.circular(10))),
      corner(Alignment.bottomLeft,
          const BorderRadius.only(bottomLeft: Radius.circular(10))),
      corner(Alignment.bottomRight,
          const BorderRadius.only(bottomRight: Radius.circular(10))),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ScannerCubit, ScannerState>(
      listener: (context, state) {
        if (state is ScannerSuccess) {
          context.push(AppRoutes.menuResults, extra: state.menu);
        } else if (state is ScannerError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () => context.pop(),
          ),
          title: const Text('Scan Menu', style: TextStyle(color: Colors.white)),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            BlocBuilder<ScannerCubit, ScannerState>(
              builder: (context, state) {
                return CameraWidget(
                  key: _cameraKey,
                  isScanning: state is ScannerScanning,
                  onCapture: (path) =>
                      context.read<ScannerCubit>().scanImage(path),
                );
              },
            ),
            // Scan frame overlay — glowing corner accent
            Center(
              child: SizedBox(
                width: 280,
                height: 180,
                child: Stack(
                  children: [
                    // Glow container
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 18,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                    // Border frame
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.6),
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    // Corner accents
                    ..._buildCornerAccents(),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 36),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withAlpha(180),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Point camera at the menu',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 20),
                    BlocBuilder<ScannerCubit, ScannerState>(
                      builder: (context, state) {
                        final isScanning = state is ScannerScanning;
                        return FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Gallery button
                              _GalleryButton(
                                isScanning: isScanning,
                                onTap: () => context
                                    .read<ScannerCubit>()
                                    .pickFromGallery(),
                              ),
                              const SizedBox(width: 24),
                              // Camera capture button
                              ScanButton(
                                isScanning: isScanning,
                                onTap: () => _cameraKey.currentState?.capture(),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GalleryButton extends StatelessWidget {
  final bool isScanning;
  final VoidCallback onTap;

  const _GalleryButton({required this.isScanning, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isScanning ? null : onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: isScanning ? Colors.white24 : Colors.white.withAlpha(30),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white54, width: 2),
        ),
        child: Icon(
          Icons.photo_library_outlined,
          color: isScanning ? Colors.white38 : Colors.white,
          size: 26,
        ),
      ),
    );
  }
}
