import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/voice_navigation_mixin.dart';
import '../services/tts_service.dart';
import 'settings_screen.dart';
import 'read_document_screen.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen>
    with TickerProviderStateMixin, VoiceNavigationMixin<AiAssistantScreen> {
  late AnimationController _waveController;
  late AnimationController _pulseController;

  // Navigation State
  int _selectedNavIndex = 0; // Usually 0 represents 'Home' context

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      TTSService().speak(
        'AI Assistant. Ask anything or tap the microphone to speak.',
      );
    });
  }

  @override
  void dispose() {
    TTSService().stop();
    _waveController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  // FIXED: Added the missing helper method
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

  void _onMicTap() {
    TTSService().speak('Listening.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animated Voice Wave
                  SizedBox(
                    height: 120,
                    width: double.infinity,
                    child: AnimatedBuilder(
                      animation: _waveController,
                      builder: (context, child) {
                        return CustomPaint(
                          painter: VoiceWavePainter(
                            progress: _waveController.value,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 40),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      'Ask anything or get help using voice command',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const Spacer(),
                  _buildGlowingMic(),
                  const SizedBox(height: 20),
                  const Text(
                    'Tap to speak',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 60),
                ],
              ),
            ),
            _buildBottomNav(),
          ],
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
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 20),
          const Text(
            'AI Assistant',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlowingMic() {
    return GestureDetector(
      onTap: _onMicTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryBlue.withValues(
                    alpha: 0.3 * _pulseController.value,
                  ),
                  blurRadius: 25,
                  spreadRadius: 12 * _pulseController.value,
                ),
              ],
              gradient: const LinearGradient(
                colors: [AppColors.primaryBlue, AppColors.primaryPurple],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Container(
              margin: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.mic, color: Colors.white, size: 40),
            ),
          );
        },
      ),
    );
  }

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
          final isActive = _selectedNavIndex == i;
          return GestureDetector(
            onTap: () {
              setState(() => _selectedNavIndex = i);
              // FIXED NAVIGATION LOGIC
              if (i == 0) {
                TTSService().speak('Home');
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
              if (i == 2) {
                TTSService().speak('Opening Read Documents');
                _navigateTo(const ReadDocumentScreen());
              }
              if (i == 3) {
                TTSService().speak('Opening Settings');
                _navigateTo(const SettingsScreen());
              }
            },
            behavior: HitTestBehavior.opaque,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 36,
                  decoration: isActive
                      ? BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primaryBlue.withValues(alpha: 0.25),
                              AppColors.primaryPurple.withValues(alpha: 0.15),
                            ],
                          ),
                        )
                      : null,
                  child: Icon(
                    isActive ? item.activeIcon : item.icon,
                    color: isActive
                        ? AppColors.primaryBlue
                        : AppColors.textMuted,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 10,
                    color: isActive
                        ? AppColors.primaryBlue
                        : AppColors.textMuted,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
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

// Support Models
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

class VoiceWavePainter extends CustomPainter {
  final double progress;
  VoiceWavePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final colors = [
      AppColors.primaryBlue,
      AppColors.primaryPurple,
      AppColors.accentPink,
    ];

    for (int j = 0; j < 3; j++) {
      paint.color = colors[j].withValues(alpha: 0.4);
      var path = Path();
      path.moveTo(0, size.height / 2);

      for (double i = 0; i <= size.width; i++) {
        double relativeX = i / size.width;
        double envelope = sin(relativeX * pi);
        double y =
            size.height / 2 +
            (envelope * 40) *
                sin(
                  (relativeX * 4 * pi) + (progress * 2 * pi) + (j * pi / 1.5),
                );
        path.lineTo(i, y);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(VoiceWavePainter oldDelegate) => true;
}
// import 'dart:math';
// import 'package:flutter/material.dart';
// import '../theme/app_theme.dart';
// import 'settings_screen.dart';
// import 'home_screen.dart';
// import 'read_document_screen.dart';

// class AiAssistantScreen extends StatefulWidget {
//   const AiAssistantScreen({super.key});

//   @override
//   State<AiAssistantScreen> createState() => _AiAssistantScreenState();
// }

// class _AiAssistantScreenState extends State<AiAssistantScreen> with TickerProviderStateMixin {
//   late AnimationController _waveController;
//   late AnimationController _pulseController;
  
//   // Navigation State
//   int _selectedNavIndex = 0; // Usually 0 represents 'Home' context

//   @override
//   void initState() {
//     super.initState();
//     _waveController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1500),
//     )..repeat();

//     _pulseController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 2000),
//     )..repeat(reverse: true);
//   }

//   @override
//   void dispose() {
//     _waveController.dispose();
//     _pulseController.dispose();
//     super.dispose();
//   }

//   // FIXED: Added the missing helper method
//   void _navigateTo(Widget screen) {
//     Navigator.of(context).push(
//       PageRouteBuilder(
//         pageBuilder: (_, __, ___) => screen,
//         transitionsBuilder: (_, animation, __, child) {
//           return SlideTransition(
//             position: Tween<Offset>(
//               begin: const Offset(1.0, 0.0),
//               end: Offset.zero,
//             ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
//             child: child,
//           );
//         },
//         transitionDuration: const Duration(milliseconds: 350),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       body: SafeArea(
//         child: Column(
//           children: [
//             _buildTopBar(context), 
//             Expanded(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   // Animated Voice Wave
//                   SizedBox(
//                     height: 120,
//                     width: double.infinity,
//                     child: AnimatedBuilder(
//                       animation: _waveController,
//                       builder: (context, child) {
//                         return CustomPaint(
//                           painter: VoiceWavePainter(progress: _waveController.value),
//                         );
//                       },
//                     ),
//                   ),
//                   const SizedBox(height: 40),
//                   const Padding(
//                     padding: EdgeInsets.symmetric(horizontal: 40),
//                     child: Text(
//                       'Ask anything or get help using voice command',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         color: AppColors.textSecondary,
//                         fontSize: 16,
//                       ),
//                     ),
//                   ),
//                   const Spacer(),
//                   _buildGlowingMic(),
//                   const SizedBox(height: 20),
//                   const Text(
//                     'Tap to speak',
//                     style: TextStyle(color: AppColors.textMuted),
//                   ),
//                   const SizedBox(height: 60),
//                 ],
//               ),
//             ),
//             _buildBottomNav(), 
//           ],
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
//               width: 44,
//               height: 44,
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.1),
//                 shape: BoxShape.circle,
//               ),
//               child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
//             ),
//           ),
//           const SizedBox(width: 20),
//           const Text(
//             'AI Assistant',
//             style: TextStyle(
//               fontSize: 22,
//               fontWeight: FontWeight.bold,
//               color: AppColors.textPrimary,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildGlowingMic() {
//     return AnimatedBuilder(
//       animation: _pulseController,
//       builder: (context, child) {
//         return Container(
//           width: 110,
//           height: 110,
//           decoration: BoxDecoration(
//             shape: BoxShape.circle,
//             boxShadow: [
//               BoxShadow(
//                 color: AppColors.primaryBlue.withOpacity(0.3 * _pulseController.value),
//                 blurRadius: 25,
//                 spreadRadius: 12 * _pulseController.value,
//               ),
//             ],
//             gradient: const LinearGradient(
//               colors: [AppColors.primaryBlue, AppColors.primaryPurple],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//           child: Container(
//             margin: const EdgeInsets.all(3),
//             decoration: const BoxDecoration(
//               color: AppColors.background,
//               shape: BoxShape.circle,
//             ),
//             child: const Icon(Icons.mic, color: Colors.white, size: 40),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildBottomNav() {
//     final navItems = [
//       _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home'),
//       _NavItem(icon: Icons.insights_outlined, activeIcon: Icons.insights, label: 'Insights'),
//       _NavItem(icon: Icons.description_outlined, activeIcon: Icons.description, label: 'Docs'),
//       _NavItem(icon: Icons.settings_outlined, activeIcon: Icons.settings, label: 'Settings'),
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
//           final isActive = _selectedNavIndex == i;
//           return GestureDetector(
//             onTap: () {
//               setState(() => _selectedNavIndex = i);
//               // FIXED NAVIGATION LOGIC
//               if (i == 0) Navigator.of(context).popUntil((route) => route.isFirst);
//               if (i == 2) _navigateTo(const ReadDocumentScreen());
//               if (i == 3) _navigateTo(const SettingsScreen());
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
//                     color: isActive ? AppColors.primaryBlue : AppColors.textMuted,
//                     size: 22,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   item.label,
//                   style: TextStyle(
//                     fontSize: 10,
//                     color: isActive ? AppColors.primaryBlue : AppColors.textMuted,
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

// // Support Models
// class _NavItem {
//   final IconData icon;
//   final IconData activeIcon;
//   final String label;
//   const _NavItem({required this.icon, required this.activeIcon, required this.label});
// }

// class VoiceWavePainter extends CustomPainter {
//   final double progress;
//   VoiceWavePainter({required this.progress});

//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 2.5
//       ..strokeCap = StrokeCap.round;

//     final colors = [AppColors.primaryBlue, AppColors.primaryPurple, AppColors.accentPink];
    
//     for (int j = 0; j < 3; j++) {
//       paint.color = colors[j].withOpacity(0.4);
//       var path = Path();
//       path.moveTo(0, size.height / 2);

//       for (double i = 0; i <= size.width; i++) {
//         double relativeX = i / size.width;
//         double envelope = sin(relativeX * pi); 
//         double y = size.height / 2 +
//             (envelope * 40) * sin((relativeX * 4 * pi) + (progress * 2 * pi) + (j * pi / 1.5));
//         path.lineTo(i, y);
//       }
//       canvas.drawPath(path, paint);
//     }
//   }

//   @override
//   bool shouldRepaint(VoiceWavePainter oldDelegate) => true;
// }