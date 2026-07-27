import 'package:flutter/material.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _fadeController;
  late AnimationController _glowController;
  late AnimationController _pulseController;

  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _textOpacity;
  late Animation<double> _subtitleOpacity;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    // This is the line that was likely causing your error:
    _logoScale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: Curves.easeOut, // Changed to easeOut for maximum compatibility
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
      ),
    );

    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.4, 0.7, curve: Curves.easeIn),
      ),
    );

    _subtitleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.7, 1.0, curve: Curves.easeIn),
      ),
    );

    _glowAnimation = Tween<double>(begin: 0.5, end: 1.2).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    _logoController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      TTSService().speak(
        "Welcome to EchoLens. Accessibility assistant for visually impaired users.",
      );
    });

    // Navigate to Home after 4 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        _fadeController.forward().then((_) {
          Navigator.of(context).pushReplacement(
            PageRouteBuilder(
              pageBuilder: (_, _, _) => const HomeScreen(),
              transitionsBuilder: (_, animation, _, child) {
                return FadeTransition(opacity: animation, child: child);
              },
              transitionDuration: const Duration(milliseconds: 80),
            ),
          );
        });
      }
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _fadeController.dispose();
    _glowController.dispose();
    _pulseController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: _fadeController,
        builder: (context, child) =>
            Opacity(opacity: 1.0 - _fadeController.value, child: child),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.1),
                    radius: 1.2,
                    colors: [
                      AppColors.primaryBlue.withValues(alpha: 0.12),
                      AppColors.primaryPurple.withValues(alpha: 0.05),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _logoController,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _logoOpacity.value,
                      child: Transform.scale(
                        scale: _logoScale.value,
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: CustomPaint(
                      painter: _EchoLensLogoPainter(
                        glow: _glowAnimation.value,
                        pulse: _pulseController.value,
                      ),
                      child: Container(
                        height: 220,
                        width: double.infinity,
                        alignment: Alignment.center,
                        child: Image.asset(
                          'assets/images/logo.png',
                          height: 110,
                          fit: BoxFit.contain,
                          // Handle missing image gracefully
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.person,
                                color: Colors.white,
                                size: 80,
                              ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                AnimatedBuilder(
                  animation: _logoController,
                  builder: (context, child) =>
                      Opacity(opacity: _textOpacity.value, child: child),
                  child: ShaderMask(
                    shaderCallback: (bounds) =>
                        AppColors.brandGradient.createShader(bounds),
                    child: const Text(
                      'EchoLens',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                AnimatedBuilder(
                  animation: _logoController,
                  builder: (context, child) =>
                      Opacity(opacity: _subtitleOpacity.value, child: child),
                  child: const Text(
                    'AI-Powered Accessibility Assistant',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EchoLensLogoPainter extends CustomPainter {
  final double glow;
  final double pulse;
  _EchoLensLogoPainter({required this.glow, required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = 75.0;

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..shader = const LinearGradient(
        colors: [AppColors.primaryBlue, AppColors.primaryPurple],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(
      center,
      radius,
      ringPaint..maskFilter = MaskFilter.blur(BlurStyle.normal, 8 * glow),
    );
    canvas.drawCircle(center, radius, ringPaint..maskFilter = null);

    final orbPaint = Paint()..style = PaintingStyle.fill;
    orbPaint.color = AppColors.primaryPurple;
    canvas.drawCircle(Offset(center.dx - 55, center.dy - 55), 6, orbPaint);
    orbPaint.color = AppColors.primaryBlue;
    canvas.drawCircle(Offset(center.dx + 55, center.dy + 55), 6, orbPaint);

    _drawWaves(canvas, center, radius, true);
    _drawWaves(canvas, center, radius, false);
  }

  void _drawWaves(Canvas canvas, Offset center, double radius, bool isLeft) {
    final wavePaint = Paint()
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    const barCount = 7;
    final spacing = 12.0;
    final startX = isLeft ? center.dx - radius - 15 : center.dx + radius + 15;

    for (int i = 0; i < barCount; i++) {
      final x = isLeft ? startX - (i * spacing) : startX + (i * spacing);
      double hFactor = (1 - (i / barCount)) * 40;
      double h = hFactor * (0.8 + (0.2 * pulse * (i % 2 == 0 ? 1 : -1)));
      wavePaint.color = Color.lerp(
        isLeft ? AppColors.primaryBlue : AppColors.primaryPurple,
        Colors.white,
        0.2,
      )!.withValues(alpha: 0.8 - (i * 0.1));
      canvas.drawLine(
        Offset(x, center.dy - h / 2),
        Offset(x, center.dy + h / 2),
        wavePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EchoLensLogoPainter old) => true;
}

// import 'package:flutter/material.dart';
// import '../services/tts_service.dart';
// import '../theme/app_theme.dart';
// import 'home_screen.dart';

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});

//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen>
//     with TickerProviderStateMixin {
//   late AnimationController _logoController;
//   late AnimationController _fadeController;
//   late AnimationController _glowController;
//   late AnimationController _pulseController;

//   late Animation<double> _logoScale;
//   late Animation<double> _logoOpacity;
//   late Animation<double> _textOpacity;
//   late Animation<double> _subtitleOpacity;
//   late Animation<double> _glowAnimation;

//   @override
//   void initState() {
//     super.initState();

//     _logoController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1500),
//     );

//     _fadeController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 800),
//     );

//     _glowController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 2000),
//     )..repeat(reverse: true);

//     _pulseController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1500),
//     )..repeat(reverse: true);

//     // This is the line that was likely causing your error:
//     _logoScale = Tween<double>(begin: 0.7, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _logoController,
//         curve: Curves.easeOut, // Changed to easeOut for maximum compatibility
//       ),
//     );

//     _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _logoController,
//         curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
//       ),
//     );

//     _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _logoController,
//         curve: const Interval(0.4, 0.7, curve: Curves.easeIn),
//       ),
//     );

//     _subtitleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _logoController,
//         curve: const Interval(0.7, 1.0, curve: Curves.easeIn),
//       ),
//     );

//     _glowAnimation = Tween<double>(begin: 0.5, end: 1.2).animate(
//       CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
//     );

//     _logoController.forward();
//     Future.delayed(const Duration(milliseconds: 500), () {
//       TTSService().speak(
//         "Welcome to EchoLens. Accessibility assistant for visually impaired users.",
//       );
//     });

//     // Navigate to Home after 4 seconds
//     Future.delayed(const Duration(seconds: 3), () {
//       if (mounted) {
//         _fadeController.forward().then((_) {
//           Navigator.of(context).pushReplacement(
//             PageRouteBuilder(
//               pageBuilder: (_, __, ___) => const HomeScreen(),
//               transitionsBuilder: (_, animation, __, child) {
//                 return FadeTransition(opacity: animation, child: child);
//               },
//               transitionDuration: const Duration(milliseconds: 80),
//             ),
//           );
//         });
//       }
//     });
//   }

//   @override
//   void dispose() {
//     TTSService().stop();

//     _logoController.dispose();
//     _fadeController.dispose();
//     _glowController.dispose();
//     _pulseController.dispose();

//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       body: AnimatedBuilder(
//         animation: _fadeController,
//         builder: (context, child) =>
//             Opacity(opacity: 1.0 - _fadeController.value, child: child),
//         child: Stack(
//           alignment: Alignment.center,
//           children: [
//             Positioned.fill(
//               child: DecoratedBox(
//                 decoration: BoxDecoration(
//                   gradient: RadialGradient(
//                     center: const Alignment(0, -0.1),
//                     radius: 1.2,
//                     colors: [
//                       AppColors.primaryBlue.withOpacity(0.12),
//                       AppColors.primaryPurple.withOpacity(0.05),
//                       Colors.transparent,
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 AnimatedBuilder(
//                   animation: _logoController,
//                   builder: (context, child) {
//                     return Opacity(
//                       opacity: _logoOpacity.value,
//                       child: Transform.scale(
//                         scale: _logoScale.value,
//                         child: child,
//                       ),
//                     );
//                   },
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 20),
//                     child: CustomPaint(
//                       painter: _EchoLensLogoPainter(
//                         glow: _glowAnimation.value,
//                         pulse: _pulseController.value,
//                       ),
//                       child: Container(
//                         height: 220,
//                         width: double.infinity,
//                         alignment: Alignment.center,
//                         child: Image.asset(
//                           'assets/images/logo.png',
//                           height: 110,
//                           fit: BoxFit.contain,
//                           // Handle missing image gracefully
//                           errorBuilder: (context, error, stackTrace) =>
//                               const Icon(
//                                 Icons.person,
//                                 color: Colors.white,
//                                 size: 80,
//                               ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 30),
//                 AnimatedBuilder(
//                   animation: _logoController,
//                   builder: (context, child) =>
//                       Opacity(opacity: _textOpacity.value, child: child),
//                   child: ShaderMask(
//                     shaderCallback: (bounds) =>
//                         AppColors.brandGradient.createShader(bounds),
//                     child: const Text(
//                       'EchoLens',
//                       style: TextStyle(
//                         fontSize: 48,
//                         fontWeight: FontWeight.w800,
//                         color: Colors.white,
//                         letterSpacing: 1.5,
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 AnimatedBuilder(
//                   animation: _logoController,
//                   builder: (context, child) =>
//                       Opacity(opacity: _subtitleOpacity.value, child: child),
//                   child: const Text(
//                     'AI-Powered Accessibility Assistant',
//                     style: TextStyle(
//                       fontSize: 14,
//                       color: AppColors.textSecondary,
//                       letterSpacing: 0.8,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _EchoLensLogoPainter extends CustomPainter {
//   final double glow;
//   final double pulse;
//   _EchoLensLogoPainter({required this.glow, required this.pulse});

//   @override
//   void paint(Canvas canvas, Size size) {
//     final center = Offset(size.width / 2, size.height / 2);
//     final radius = 75.0;

//     final ringPaint = Paint()
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 3
//       ..shader = const LinearGradient(
//         colors: [AppColors.primaryBlue, AppColors.primaryPurple],
//       ).createShader(Rect.fromCircle(center: center, radius: radius));

//     canvas.drawCircle(
//       center,
//       radius,
//       ringPaint..maskFilter = MaskFilter.blur(BlurStyle.normal, 8 * glow),
//     );
//     canvas.drawCircle(center, radius, ringPaint..maskFilter = null);

//     final orbPaint = Paint()..style = PaintingStyle.fill;
//     orbPaint.color = AppColors.primaryPurple;
//     canvas.drawCircle(Offset(center.dx - 55, center.dy - 55), 6, orbPaint);
//     orbPaint.color = AppColors.primaryBlue;
//     canvas.drawCircle(Offset(center.dx + 55, center.dy + 55), 6, orbPaint);

//     _drawWaves(canvas, center, radius, true);
//     _drawWaves(canvas, center, radius, false);
//   }

//   void _drawWaves(Canvas canvas, Offset center, double radius, bool isLeft) {
//     final wavePaint = Paint()
//       ..strokeWidth = 3.5
//       ..strokeCap = StrokeCap.round;
//     const barCount = 7;
//     final spacing = 12.0;
//     final startX = isLeft ? center.dx - radius - 15 : center.dx + radius + 15;

//     for (int i = 0; i < barCount; i++) {
//       final x = isLeft ? startX - (i * spacing) : startX + (i * spacing);
//       double hFactor = (1 - (i / barCount)) * 40;
//       double h = hFactor * (0.8 + (0.2 * pulse * (i % 2 == 0 ? 1 : -1)));
//       wavePaint.color = Color.lerp(
//         isLeft ? AppColors.primaryBlue : AppColors.primaryPurple,
//         Colors.white,
//         0.2,
//       )!.withOpacity(0.8 - (i * 0.1));
//       canvas.drawLine(
//         Offset(x, center.dy - h / 2),
//         Offset(x, center.dy + h / 2),
//         wavePaint,
//       );
//     }
//   }

//   @override
//   bool shouldRepaint(covariant _EchoLensLogoPainter old) => true;
// }
