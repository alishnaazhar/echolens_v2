import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/tts_service.dart';
import '../services/voice_navigation_mixin.dart';
import 'settings_screen.dart'; // Added Import
import 'read_document_screen.dart'; // Added Import

class ImageUploadScreen extends StatefulWidget {
  const ImageUploadScreen({super.key});

  @override
  State<ImageUploadScreen> createState() => _ImageUploadScreenState();
}

class _ImageUploadScreenState extends State<ImageUploadScreen>
    with TickerProviderStateMixin, VoiceNavigationMixin<ImageUploadScreen> {
  late AnimationController _bracketPulseController;
  late AnimationController _scanController;
  late AnimationController _captureButtonController;
  late AnimationController _entranceController;

  late Animation<double> _bracketPulse;
  late Animation<double> _scanLine;
  late Animation<double> _captureScale;
  late Animation<double> _entrance;

  bool _isCapturing = false;

  @override
  void initState() {
    super.initState();

    _bracketPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    _captureButtonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();

    _bracketPulse = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _bracketPulseController, curve: Curves.easeInOut),
    );

    _scanLine = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scanController, curve: Curves.easeInOut),
    );

    _captureScale = Tween<double>(begin: 0.97, end: 1.03).animate(
      CurvedAnimation(
        parent: _captureButtonController,
        curve: Curves.easeInOut,
      ),
    );

    _entrance = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      TTSService().speak(
        'Image upload. Tap the button to upload an image from your gallery.',
      );
    });
  }

  @override
  void dispose() {
    TTSService().stop();
    _bracketPulseController.dispose();
    _scanController.dispose();
    _captureButtonController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  // Added helper method for smooth navigation transitions
  void _navigateTo(Widget screen) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => screen,
        transitionsBuilder: (_, animation, _, child) {
          return SlideTransition(
            position:
                Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  void _onCapture() {
    setState(() => _isCapturing = true);
    TTSService().speak('Uploading image.');
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() => _isCapturing = false);
        TTSService().speak('Image uploaded.');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _entrance,
          builder: (context, child) {
            return Opacity(
              opacity: _entrance.value,
              child: Transform.translate(
                offset: Offset(0, 24 * (1 - _entrance.value)),
                child: child,
              ),
            );
          },
          child: Column(
            children: [
              _buildTopBar(context),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const SizedBox(height: 32),
                      _buildCameraViewfinder(),
                      const SizedBox(height: 28),
                      _buildHintText(),
                      const Spacer(),
                      _buildCaptureButton(),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
              _buildBottomNav(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: AppColors.textSecondary,
                size: 16,
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Text(
            'Image Upload',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraViewfinder() {
    return AnimatedBuilder(
      animation: _bracketPulseController,
      builder: (context, child) {
        return Transform.scale(scale: _bracketPulse.value, child: child);
      },
      child: Container(
        width: double.infinity,
        height: MediaQuery.of(context).size.height * 0.42,
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.cardBorder, width: 1),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(23),
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primaryBlue.withValues(alpha: 0.06),
                      Colors.transparent,
                    ],
                    radius: 0.8,
                  ),
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) =>
                        AppColors.brandGradient.createShader(bounds),
                    child: const Icon(
                      Icons.camera_alt_outlined,
                      size: 64,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: CustomPaint(
                  painter: _CornerBracketPainter(
                    color: AppColors.primaryBlue,
                    glowOpacity: (_bracketPulse.value - 0.95) / 0.1,
                  ),
                ),
              ),
            ),
            AnimatedBuilder(
              animation: _scanController,
              builder: (context, _) {
                return Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(23),
                    child: CustomPaint(
                      painter: _ScanLinePainter(progress: _scanLine.value),
                    ),
                  ),
                );
              },
            ),
            if (_isCapturing)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(23),
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHintText() {
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) =>
              AppColors.brandGradient.createShader(bounds),
          child: const Icon(
            Icons.upload_outlined,
            size: 28,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Upload image from your gallery',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
      ],
    );
  }

  Widget _buildCaptureButton() {
    return Column(
      children: [
        GestureDetector(
          onTap: _onCapture,
          child: AnimatedBuilder(
            animation: _captureButtonController,
            builder: (context, child) {
              return Transform.scale(
                scale: _isCapturing ? 0.92 : _captureScale.value,
                child: child,
              );
            },
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppColors.primaryBlue, AppColors.primaryPurple],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.5),
                    blurRadius: 24,
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: AppColors.primaryPurple.withValues(alpha: 0.3),
                    blurRadius: 40,
                    spreadRadius: 6,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                        width: 2,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.upload_outlined,
                    color: Colors.white,
                    size: 32,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _isCapturing ? 'Uploading...' : 'Tap to upload',
          style: TextStyle(
            fontSize: 13,
            color: _isCapturing ? AppColors.primaryBlue : AppColors.textMuted,
            fontWeight: _isCapturing ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }

  // Updated Bottom Nav with working navigation for Home, Docs, and Settings
  Widget _buildBottomNav() {
    final navItems = [
      _NavItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home,
        label: 'Home',
      ),
      _NavItem(
        icon: Icons.insights_outlined,
        activeIcon: Icons.insights,
        label: 'Insights',
      ),
      _NavItem(
        icon: Icons.description_outlined,
        activeIcon: Icons.description,
        label: 'Docs',
      ),
      _NavItem(
        icon: Icons.settings_outlined,
        activeIcon: Icons.settings,
        label: 'Settings',
      ),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.cardBorder, width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(navItems.length, (i) {
          final item = navItems[i];
          // This is always a secondary screen relative to the bottom nav,
          // so no tab is ever shown as active here.
          return GestureDetector(
            onTap: () {
              if (i == 0) {
                TTSService().speak('Home');
                Navigator.of(context).popUntil((route) => route.isFirst);
              } else if (i == 2) {
                TTSService().speak('Opening Read Documents');
                _navigateTo(const ReadDocumentScreen());
              } else if (i == 3) {
                TTSService().speak('Opening Settings');
                _navigateTo(const SettingsScreen());
              }
            },
            behavior: HitTestBehavior.opaque,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 42,
                  height: 36,
                  child: Icon(item.icon, color: AppColors.textMuted, size: 22),
                ),
                const SizedBox(height: 2),
                Text(
                  item.label,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _CornerBracketPainter extends CustomPainter {
  final Color color;
  final double glowOpacity;

  _CornerBracketPainter({required this.color, required this.glowOpacity});

  @override
  void paint(Canvas canvas, Size size) {
    const bracketLength = 28.0;
    const strokeWidth = 3.0;
    const radius = 10.0;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.3 * glowOpacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 6
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    _drawCorner(
      canvas,
      paint,
      glowPaint,
      size,
      0,
      0,
      false,
      false,
      bracketLength,
      radius,
    );
    _drawCorner(
      canvas,
      paint,
      glowPaint,
      size,
      size.width,
      0,
      true,
      false,
      bracketLength,
      radius,
    );
    _drawCorner(
      canvas,
      paint,
      glowPaint,
      size,
      0,
      size.height,
      false,
      true,
      bracketLength,
      radius,
    );
    _drawCorner(
      canvas,
      paint,
      glowPaint,
      size,
      size.width,
      size.height,
      true,
      true,
      bracketLength,
      radius,
    );
  }

  void _drawCorner(
    Canvas canvas,
    Paint paint,
    Paint glowPaint,
    Size size,
    double x,
    double y,
    bool flipX,
    bool flipY,
    double len,
    double r,
  ) {
    final dx = flipX ? -1.0 : 1.0;
    final dy = flipY ? -1.0 : 1.0;

    final path = Path();
    path.moveTo(x + dx * len, y);
    path.lineTo(x + dx * r, y);
    path.arcToPoint(
      Offset(x, y + dy * r),
      radius: Radius.circular(r),
      clockwise: flipX == flipY,
    );
    path.lineTo(x, y + dy * len);

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CornerBracketPainter old) =>
      old.glowOpacity != glowOpacity;
}

class _ScanLinePainter extends CustomPainter {
  final double progress;
  _ScanLinePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * progress;

    final gradient = LinearGradient(
      colors: [
        Colors.transparent,
        AppColors.primaryBlue.withValues(alpha: 0.6),
        AppColors.accentCyan.withValues(alpha: 0.8),
        AppColors.primaryBlue.withValues(alpha: 0.6),
        Colors.transparent,
      ],
      stops: const [0.0, 0.3, 0.5, 0.7, 1.0],
    );

    final paint = Paint()
      ..shader = gradient.createShader(Rect.fromLTWH(0, y - 1, size.width, 2));

    canvas.drawRect(Rect.fromLTWH(0, y - 1, size.width, 2), paint);

    final glowPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.primaryBlue.withValues(alpha: 0.15), Colors.transparent],
      ).createShader(Rect.fromLTWH(0, y, size.width, 30));
    canvas.drawRect(Rect.fromLTWH(0, y, size.width, 30), glowPaint);
  }

  @override
  bool shouldRepaint(covariant _ScanLinePainter old) =>
      old.progress != progress;
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

// import 'package:flutter/material.dart';
// import '../theme/app_theme.dart';
// import '../services/tts_service.dart';
// import 'settings_screen.dart'; // Added Import
// import 'read_document_screen.dart'; // Added Import

// class ImageUploadScreen extends StatefulWidget {
//   const ImageUploadScreen({super.key});

//   @override
//   State<ImageUploadScreen> createState() => _ImageUploadScreenState();
// }

// class _ImageUploadScreenState extends State<ImageUploadScreen>
//     with TickerProviderStateMixin {
//   late AnimationController _bracketPulseController;
//   late AnimationController _scanController;
//   late AnimationController _captureButtonController;
//   late AnimationController _entranceController;

//   late Animation<double> _bracketPulse;
//   late Animation<double> _scanLine;
//   late Animation<double> _captureScale;
//   late Animation<double> _entrance;

//   bool _isCapturing = false;

//   @override
//   void initState() {
//     super.initState();

//     _bracketPulseController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 2000),
//     )..repeat(reverse: true);

//     _scanController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 2400),
//     )..repeat();

//     _captureButtonController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1200),
//     )..repeat(reverse: true);

//     _entranceController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 700),
//     )..forward();

//     _bracketPulse = Tween<double>(begin: 0.95, end: 1.05).animate(
//       CurvedAnimation(parent: _bracketPulseController, curve: Curves.easeInOut),
//     );

//     _scanLine = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _scanController, curve: Curves.easeInOut),
//     );

//     _captureScale = Tween<double>(begin: 0.97, end: 1.03).animate(
//       CurvedAnimation(
//         parent: _captureButtonController,
//         curve: Curves.easeInOut,
//       ),
//     );

//     _entrance = CurvedAnimation(
//       parent: _entranceController,
//       curve: Curves.easeOutCubic,
//     );

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       TTSService().speak(
//         'Image upload. Tap the button to upload an image from your gallery.',
//       );
//     });
//   }

//   @override
//   void dispose() {
//     TTSService().stop();
//     _bracketPulseController.dispose();
//     _scanController.dispose();
//     _captureButtonController.dispose();
//     _entranceController.dispose();
//     super.dispose();
//   }

//   // Added helper method for smooth navigation transitions
//   void _navigateTo(Widget screen) {
//     Navigator.of(context).push(
//       PageRouteBuilder(
//         pageBuilder: (_, __, ___) => screen,
//         transitionsBuilder: (_, animation, __, child) {
//           return SlideTransition(
//             position:
//                 Tween<Offset>(
//                   begin: const Offset(1.0, 0.0),
//                   end: Offset.zero,
//                 ).animate(
//                   CurvedAnimation(
//                     parent: animation,
//                     curve: Curves.easeOutCubic,
//                   ),
//                 ),
//             child: child,
//           );
//         },
//         transitionDuration: const Duration(milliseconds: 350),
//       ),
//     );
//   }

//   void _onCapture() {
//     setState(() => _isCapturing = true);
//     TTSService().speak('Uploading image.');
//     Future.delayed(const Duration(milliseconds: 800), () {
//       if (mounted) {
//         setState(() => _isCapturing = false);
//         TTSService().speak('Image uploaded.');
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       body: SafeArea(
//         child: AnimatedBuilder(
//           animation: _entrance,
//           builder: (context, child) {
//             return Opacity(
//               opacity: _entrance.value,
//               child: Transform.translate(
//                 offset: Offset(0, 24 * (1 - _entrance.value)),
//                 child: child,
//               ),
//             );
//           },
//           child: Column(
//             children: [
//               _buildTopBar(context),
//               Expanded(
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 24),
//                   child: Column(
//                     children: [
//                       const SizedBox(height: 32),
//                       _buildCameraViewfinder(),
//                       const SizedBox(height: 28),
//                       _buildHintText(),
//                       const Spacer(),
//                       _buildCaptureButton(),
//                       const SizedBox(height: 40),
//                     ],
//                   ),
//                 ),
//               ),
//               _buildBottomNav(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTopBar(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
//       child: Row(
//         children: [
//           GestureDetector(
//             onTap: () => Navigator.of(context).pop(),
//             child: Container(
//               width: 38,
//               height: 38,
//               decoration: BoxDecoration(
//                 color: AppColors.cardBg,
//                 borderRadius: BorderRadius.circular(10),
//                 border: Border.all(color: AppColors.cardBorder),
//               ),
//               child: const Icon(
//                 Icons.arrow_back_ios_new,
//                 color: AppColors.textSecondary,
//                 size: 16,
//               ),
//             ),
//           ),
//           const SizedBox(width: 14),
//           const Text(
//             'Image Upload',
//             style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.w700,
//               color: AppColors.textPrimary,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCameraViewfinder() {
//     return AnimatedBuilder(
//       animation: _bracketPulseController,
//       builder: (context, child) {
//         return Transform.scale(scale: _bracketPulse.value, child: child);
//       },
//       child: Container(
//         width: double.infinity,
//         height: MediaQuery.of(context).size.height * 0.42,
//         decoration: BoxDecoration(
//           color: AppColors.cardBg,
//           borderRadius: BorderRadius.circular(24),
//           border: Border.all(color: AppColors.cardBorder, width: 1),
//         ),
//         child: Stack(
//           children: [
//             Positioned.fill(
//               child: Container(
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(23),
//                   gradient: RadialGradient(
//                     colors: [
//                       AppColors.primaryBlue.withOpacity(0.06),
//                       Colors.transparent,
//                     ],
//                     radius: 0.8,
//                   ),
//                 ),
//               ),
//             ),
//             Center(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   ShaderMask(
//                     shaderCallback: (bounds) =>
//                         AppColors.brandGradient.createShader(bounds),
//                     child: const Icon(
//                       Icons.camera_alt_outlined,
//                       size: 64,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Positioned.fill(
//               child: Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: CustomPaint(
//                   painter: _CornerBracketPainter(
//                     color: AppColors.primaryBlue,
//                     glowOpacity: (_bracketPulse.value - 0.95) / 0.1,
//                   ),
//                 ),
//               ),
//             ),
//             AnimatedBuilder(
//               animation: _scanController,
//               builder: (context, _) {
//                 return Positioned.fill(
//                   child: ClipRRect(
//                     borderRadius: BorderRadius.circular(23),
//                     child: CustomPaint(
//                       painter: _ScanLinePainter(progress: _scanLine.value),
//                     ),
//                   ),
//                 );
//               },
//             ),
//             if (_isCapturing)
//               Positioned.fill(
//                 child: Container(
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(23),
//                     color: Colors.white.withOpacity(0.12),
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildHintText() {
//     return Column(
//       children: [
//         ShaderMask(
//           shaderCallback: (bounds) =>
//               AppColors.brandGradient.createShader(bounds),
//           child: const Icon(
//             Icons.upload_outlined,
//             size: 28,
//             color: Colors.white,
//           ),
//         ),
//         const SizedBox(height: 10),
//         const Text(
//           'Upload image from your gallery',
//           style: TextStyle(
//             fontSize: 15,
//             fontWeight: FontWeight.w500,
//             color: AppColors.textPrimary,
//           ),
//           textAlign: TextAlign.center,
//         ),
//         const SizedBox(height: 6),
//       ],
//     );
//   }

//   Widget _buildCaptureButton() {
//     return Column(
//       children: [
//         GestureDetector(
//           onTap: _onCapture,
//           child: AnimatedBuilder(
//             animation: _captureButtonController,
//             builder: (context, child) {
//               return Transform.scale(
//                 scale: _isCapturing ? 0.92 : _captureScale.value,
//                 child: child,
//               );
//             },
//             child: Container(
//               width: 72,
//               height: 72,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 gradient: const LinearGradient(
//                   colors: [AppColors.primaryBlue, AppColors.primaryPurple],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//                 boxShadow: [
//                   BoxShadow(
//                     color: AppColors.primaryBlue.withOpacity(0.5),
//                     blurRadius: 24,
//                     spreadRadius: 2,
//                   ),
//                   BoxShadow(
//                     color: AppColors.primaryPurple.withOpacity(0.3),
//                     blurRadius: 40,
//                     spreadRadius: 6,
//                   ),
//                 ],
//               ),
//               child: Stack(
//                 alignment: Alignment.center,
//                 children: [
//                   Container(
//                     width: 72,
//                     height: 72,
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       border: Border.all(
//                         color: Colors.white.withOpacity(0.3),
//                         width: 2,
//                       ),
//                     ),
//                   ),
//                   const Icon(
//                     Icons.upload_outlined,
//                     color: Colors.white,
//                     size: 32,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//         const SizedBox(height: 12),
//         Text(
//           _isCapturing ? 'Uploading...' : 'Tap to upload',
//           style: TextStyle(
//             fontSize: 13,
//             color: _isCapturing ? AppColors.primaryBlue : AppColors.textMuted,
//             fontWeight: _isCapturing ? FontWeight.w600 : FontWeight.w400,
//           ),
//         ),
//       ],
//     );
//   }

//   // Updated Bottom Nav with working navigation for Home, Docs, and Settings
//   Widget _buildBottomNav() {
//     final navItems = [
//       _NavItem(
//         icon: Icons.home_outlined,
//         activeIcon: Icons.home,
//         label: 'Home',
//       ),
//       _NavItem(
//         icon: Icons.insights_outlined,
//         activeIcon: Icons.insights,
//         label: 'Insights',
//       ),
//       _NavItem(
//         icon: Icons.description_outlined,
//         activeIcon: Icons.description,
//         label: 'Docs',
//       ),
//       _NavItem(
//         icon: Icons.settings_outlined,
//         activeIcon: Icons.settings,
//         label: 'Settings',
//       ),
//     ];

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
//       decoration: BoxDecoration(
//         color: AppColors.surface,
//         border: Border(top: BorderSide(color: AppColors.cardBorder, width: 1)),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: List.generate(navItems.length, (i) {
//           final item = navItems[i];
//           final isActive =
//               false; // secondary page, usually none active or just highlight the tab context
//           return GestureDetector(
//             onTap: () {
//               if (i == 0) {
//                 TTSService().speak('Home');
//                 Navigator.of(context).popUntil((route) => route.isFirst);
//               } else if (i == 2) {
//                 TTSService().speak('Opening Read Documents');
//                 _navigateTo(const ReadDocumentScreen());
//               } else if (i == 3) {
//                 TTSService().speak('Opening Settings');
//                 _navigateTo(const SettingsScreen());
//               }
//             },
//             behavior: HitTestBehavior.opaque,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Container(
//                   width: 42,
//                   height: 36,
//                   decoration: isActive
//                       ? BoxDecoration(
//                           borderRadius: BorderRadius.circular(10),
//                           gradient: LinearGradient(
//                             colors: [
//                               AppColors.primaryBlue.withOpacity(0.25),
//                               AppColors.primaryPurple.withOpacity(0.15),
//                             ],
//                           ),
//                         )
//                       : null,
//                   child: Icon(
//                     isActive ? item.activeIcon : item.icon,
//                     color: isActive
//                         ? AppColors.primaryBlue
//                         : AppColors.textMuted,
//                     size: 22,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   item.label,
//                   style: TextStyle(
//                     fontSize: 10,
//                     color: isActive
//                         ? AppColors.primaryBlue
//                         : AppColors.textMuted,
//                     fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
//                   ),
//                 ),
//               ],
//             ),
//           );
//         }),
//       ),
//     );
//   }
// }

// class _CornerBracketPainter extends CustomPainter {
//   final Color color;
//   final double glowOpacity;

//   _CornerBracketPainter({required this.color, required this.glowOpacity});

//   @override
//   void paint(Canvas canvas, Size size) {
//     const bracketLength = 28.0;
//     const strokeWidth = 3.0;
//     const radius = 10.0;

//     final paint = Paint()
//       ..color = color
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = strokeWidth
//       ..strokeCap = StrokeCap.round;

//     final glowPaint = Paint()
//       ..color = color.withOpacity(0.3 * glowOpacity)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = strokeWidth + 6
//       ..strokeCap = StrokeCap.round
//       ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

//     _drawCorner(
//       canvas,
//       paint,
//       glowPaint,
//       size,
//       0,
//       0,
//       false,
//       false,
//       bracketLength,
//       radius,
//     );
//     _drawCorner(
//       canvas,
//       paint,
//       glowPaint,
//       size,
//       size.width,
//       0,
//       true,
//       false,
//       bracketLength,
//       radius,
//     );
//     _drawCorner(
//       canvas,
//       paint,
//       glowPaint,
//       size,
//       0,
//       size.height,
//       false,
//       true,
//       bracketLength,
//       radius,
//     );
//     _drawCorner(
//       canvas,
//       paint,
//       glowPaint,
//       size,
//       size.width,
//       size.height,
//       true,
//       true,
//       bracketLength,
//       radius,
//     );
//   }

//   void _drawCorner(
//     Canvas canvas,
//     Paint paint,
//     Paint glowPaint,
//     Size size,
//     double x,
//     double y,
//     bool flipX,
//     bool flipY,
//     double len,
//     double r,
//   ) {
//     final dx = flipX ? -1.0 : 1.0;
//     final dy = flipY ? -1.0 : 1.0;

//     final path = Path();
//     path.moveTo(x + dx * len, y);
//     path.lineTo(x + dx * r, y);
//     path.arcToPoint(
//       Offset(x, y + dy * r),
//       radius: Radius.circular(r),
//       clockwise: flipX == flipY,
//     );
//     path.lineTo(x, y + dy * len);

//     canvas.drawPath(path, glowPaint);
//     canvas.drawPath(path, paint);
//   }

//   @override
//   bool shouldRepaint(covariant _CornerBracketPainter old) =>
//       old.glowOpacity != glowOpacity;
// }

// class _ScanLinePainter extends CustomPainter {
//   final double progress;
//   _ScanLinePainter({required this.progress});

//   @override
//   void paint(Canvas canvas, Size size) {
//     final y = size.height * progress;

//     final gradient = LinearGradient(
//       colors: [
//         Colors.transparent,
//         AppColors.primaryBlue.withOpacity(0.6),
//         AppColors.accentCyan.withOpacity(0.8),
//         AppColors.primaryBlue.withOpacity(0.6),
//         Colors.transparent,
//       ],
//       stops: const [0.0, 0.3, 0.5, 0.7, 1.0],
//     );

//     final paint = Paint()
//       ..shader = gradient.createShader(Rect.fromLTWH(0, y - 1, size.width, 2));

//     canvas.drawRect(Rect.fromLTWH(0, y - 1, size.width, 2), paint);

//     final glowPaint = Paint()
//       ..shader = LinearGradient(
//         begin: Alignment.topCenter,
//         end: Alignment.bottomCenter,
//         colors: [AppColors.primaryBlue.withOpacity(0.15), Colors.transparent],
//       ).createShader(Rect.fromLTWH(0, y, size.width, 30));
//     canvas.drawRect(Rect.fromLTWH(0, y, size.width, 30), glowPaint);
//   }

//   @override
//   bool shouldRepaint(covariant _ScanLinePainter old) =>
//       old.progress != progress;
// }

// class _NavItem {
//   final IconData icon;
//   final IconData activeIcon;
//   final String label;
//   const _NavItem({
//     required this.icon,
//     required this.activeIcon,
//     required this.label,
//   });
// }
