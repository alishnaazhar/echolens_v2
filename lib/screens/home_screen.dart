import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/tts_service.dart';
import '../services/voice_assistant_service.dart';
import '../services/voice_navigation_service.dart';
import '../services/command_processor.dart';
import '../services/voice_navigation_mixin.dart';
import 'image_capture_screen.dart';
import 'image_upload_screen.dart';
import 'language_screen.dart';
import 'read_document_screen.dart';
import 'login_screen.dart';
import 'ai_assistant_screen.dart'; // Added Import
import 'settings_screen.dart'; // Added Import

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin, VoiceNavigationMixin<HomeScreen> {
  late AnimationController _micPulseController;
  late AnimationController _waveController;
  late AnimationController _entranceController;

  late Animation<double> _micPulse;
  late Animation<double> _cardEntrance;

  final VoiceAssistantService _voiceAssistant = VoiceAssistantService();
  final VoiceNavigationService _voiceNavigation = VoiceNavigationService();
  int _selectedNavIndex = 0;
  bool _homeGreetingFinished = false;
  
  @override
  void initState() {
    super.initState();

    _micPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();

    _micPulse = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _micPulseController, curve: Curves.easeInOut),
    );

    _cardEntrance = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    );

    // Greet the user with TTS once the Home screen is ready.
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   TTSService().speak('Hello! How can I assist you today?');
    // });
    // WidgetsBinding.instance.addPostFrameCallback((_) async {
    //   await Future.delayed(const Duration(milliseconds: 500));
    //   await TTSService().speak('Hello! How can I assist you today?');
    // });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      await TTSService().speak('Hello! How can I assist you today?');

      // if (!mounted) return;

      // await Future.delayed(const Duration(milliseconds: 300));

      // await _voiceNavigation.startListening(context);
      _homeGreetingFinished = true;

      if (!mounted) return;

      await Future.delayed(const Duration(milliseconds: 300));

      await _voiceNavigation.startListening(context);
    });
  }

  @override
  void dispose() {
    TTSService().stop();
    _micPulseController.dispose();
    _waveController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  // Helper method for smooth slide navigation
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

  // Speaks an announcement, then navigates - used for every actionable
  // element on this screen so EchoLens stays consistent with its
  // accessibility-first purpose.
  // void _announceAndNavigate(String announcement, Widget screen) {
  //   TTSService().speak(announcement);
  //   _navigateTo(screen);
  // }
  Future<void> _announceAndNavigate(String announcement, Widget screen) async {
    await TTSService().speak(announcement);

    if (!mounted) return;

    _navigateTo(screen);
  }

  // Future<void> _testSpeechRecognizer() async {
  //   final voiceAssistant = VoiceAssistantService();

  //   await voiceAssistant.startListening(
  //     onResult: (text) {
  //       print('HOME SCREEN RECEIVED: $text');
  //     },
  //   );
  // }

  void _onMicTap() {
    TTSService().speak('Opening AI Assistant. Listening.');
    _navigateTo(const AiAssistantScreen());
    //   _testSpeechRecognizer();
  }
  // Future<void> _onMicTap() async {
  //   await TTSService().speak('Listening. How can I help you?');

  //   await _voiceAssistant.startListening(onResult: _handleVoiceCommand);
  // }

  // Future<void> _handleVoiceCommand(String speech) async {
  //   print('User Said: $speech');

  //   final command = CommandProcessor.process(speech);

  //   print('Detected Command: $command');

  //   switch (command) {
  //     case VoiceCommand.openCamera:
  //       await _openCamera();
  //       break;

  //     case VoiceCommand.openUpload:
  //       await _openUpload();
  //       break;

  //     case VoiceCommand.openDocuments:
  //       await _openDocuments();
  //       break;

  //     case VoiceCommand.openLanguage:
  //       await _openLanguage();
  //       break;

  //     case VoiceCommand.openSettings:
  //       await _openSettings();
  //       break;

  //     case VoiceCommand.openLogin:
  //       await _openLogin();
  //       break;

  //     case VoiceCommand.openAiAssistant:
  //       await _openAiAssistant();
  //       break;

  //     case VoiceCommand.back:
  //       await _goBack();
  //       break;

  //     case VoiceCommand.goHome:
  //       await _goHome();
  //       break;

  //     case VoiceCommand.unknown:
  //       await TTSService().speak('Sorry, I did not understand that command.');
  //       break;
  //   }
  // }

  // Future<void> _openCamera() async {
  //   await TTSService().speak('Opening Image Capture.');

  //   if (!mounted) return;

  //   _navigateTo(const ImageCaptureScreen());
  // }

  // Future<void> _openUpload() async {
  //   await TTSService().speak('Opening Image Upload.');

  //   if (!mounted) return;

  //   _navigateTo(const ImageUploadScreen());
  // }

  // Future<void> _openDocuments() async {
  //   await TTSService().speak('Opening Read Documents.');

  //   if (!mounted) return;

  //   _navigateTo(const ReadDocumentScreen());
  // }

  // Future<void> _openLanguage() async {
  //   await TTSService().speak('Opening Language Settings.');

  //   if (!mounted) return;

  //   _navigateTo(const LanguageScreen());
  // }

  // Future<void> _openSettings() async {
  //   await TTSService().speak('Opening Settings.');

  //   if (!mounted) return;

  //   _navigateTo(const SettingsScreen());
  // }

  // Future<void> _openLogin() async {
  //   await TTSService().speak('Opening Login.');

  //   if (!mounted) return;

  //   _navigateTo(const LoginScreen());
  // }

  // Future<void> _openAiAssistant() async {
  //   await TTSService().speak('Opening AI Assistant.');

  //   if (!mounted) return;

  //   _navigateTo(const AiAssistantScreen());
  // }

  // Future<void> _goBack() async {
  //   await TTSService().speak('Going back.');

  //   if (!mounted) return;

  //   Navigator.of(context).pop();
  // }

  // Future<void> _goHome() async {
  //   await TTSService().speak('Going to Home.');

  //   if (!mounted) return;

  //   Navigator.of(context).popUntil((route) => route.isFirst);
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            _buildSearchBar(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      _buildMicSection(),
                      const SizedBox(height: 28),
                      _buildFeaturesGrid(),
                      const SizedBox(height: 24),
                      _buildAiAssistantBanner(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
            _buildBottomNav(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Hello! ',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Text('👋', style: TextStyle(fontSize: 20)),
                ],
              ),
              const SizedBox(height: 2),
              const Text(
                'How can I assist you today?',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ],
          ),
          GestureDetector(
            onTap: () => _announceAndNavigate(
              'Opening login screen',
              const LoginScreen(),
            ),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppColors.primaryBlue, AppColors.primaryPurple],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.4),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: const Icon(
                Icons.person_outline,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            const SizedBox(width: 14),
            Icon(Icons.search, color: AppColors.textMuted, size: 20),
            const SizedBox(width: 10),
            const Text(
              'Search...',
              style: TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMicSection() {
    return AnimatedBuilder(
      animation: _waveController,
      builder: (context, child) {
        return Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 44,
              child: CustomPaint(
                painter: _HomeSoundWavePainter(
                  progress: _waveController.value,
                  color1: AppColors.primaryBlue,
                  color2: AppColors.accentPink,
                ),
              ),
            ),
            const SizedBox(height: 16),
            AnimatedBuilder(
              animation: _micPulseController,
              builder: (context, child) {
                return GestureDetector(
                  onTap: _onMicTap,
                  behavior: HitTestBehavior.opaque,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 100 * _micPulse.value,
                        height: 100 * _micPulse.value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primaryBlue.withValues(alpha: 0.2),
                            width: 1,
                          ),
                        ),
                      ),
                      Container(
                        width: 80 * _micPulse.value,
                        height: 80 * _micPulse.value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primaryBlue.withValues(
                              alpha: 0.35,
                            ),
                            width: 1.5,
                          ),
                        ),
                      ),
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.primaryBlue,
                              AppColors.primaryPurple,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryBlue.withValues(
                                alpha: 0.5,
                              ),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                            BoxShadow(
                              color: AppColors.primaryPurple.withValues(
                                alpha: 0.3,
                              ),
                              blurRadius: 30,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.mic,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: CustomPaint(
                painter: _HomeSoundWavePainter(
                  progress: _waveController.value + 0.5,
                  color1: AppColors.primaryPurple,
                  color2: AppColors.accentCyan,
                  flip: true,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap to speak',
              style: TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFeaturesGrid() {
    final features = [
      _FeatureCard(
        icon: Icons.camera_alt_outlined,
        title: 'Image\nCapture',
        bgColor: AppColors.cardBlue,
        accentColor: AppColors.primaryBlue,
        iconBg: const Color(0xFF2A3A7E),
        onTap: () => _announceAndNavigate(
          'Opening Image Capture',
          const ImageCaptureScreen(),
        ),
      ),
      _FeatureCard(
        icon: Icons.upload_outlined,
        title: 'Image\nUpload',
        bgColor: AppColors.cardPurple,
        accentColor: AppColors.primaryPurple,
        iconBg: const Color(0xFF3D2A7E),
        onTap: () => _announceAndNavigate(
          'Opening Image Upload',
          const ImageUploadScreen(),
        ),
      ),
      _FeatureCard(
        icon: Icons.description_outlined,
        title: 'Read\nDocuments',
        bgColor: AppColors.cardGreen,
        accentColor: const Color(0xFF34D399),
        iconBg: const Color(0xFF1E4A3A),
        onTap: () => _announceAndNavigate(
          'Opening Read Documents',
          const ReadDocumentScreen(),
        ),
      ),
      _FeatureCard(
        icon: Icons.language_outlined,
        title: 'Language\nSettings',
        bgColor: AppColors.cardOrange,
        accentColor: const Color(0xFFFBBF24),
        iconBg: const Color(0xFF4A3A1E),
        onTap: () => _announceAndNavigate(
          'Opening Language Settings',
          const LanguageScreen(),
        ),
      ),
    ];

    return AnimatedBuilder(
      animation: _cardEntrance,
      builder: (context, child) {
        return Opacity(
          opacity: _cardEntrance.value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - _cardEntrance.value)),
            child: child,
          ),
        );
      },
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 1.55,
        children: features.map(_buildFeatureTile).toList(),
      ),
    );
  }

  Widget _buildFeatureTile(_FeatureCard card) {
    return GestureDetector(
      onTap: card.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: card.bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: card.accentColor.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: card.iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(card.icon, color: card.accentColor, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  card.title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAiAssistantBanner() {
    return AnimatedBuilder(
      animation: _cardEntrance,
      builder: (context, child) {
        return Opacity(opacity: _cardEntrance.value, child: child);
      },
      child: GestureDetector(
        onTap: () => _announceAndNavigate(
          'Opening AI Assistant',
          const AiAssistantScreen(),
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primaryBlue.withValues(alpha: 0.25),
                AppColors.primaryPurple.withValues(alpha: 0.2),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.primaryBlue.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryBlue, AppColors.primaryPurple],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryBlue.withValues(alpha: 0.4),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.psychology_outlined,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'AI Assistant',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Ask anything or get help using voice commands',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.primaryBlue,
                size: 16,
              ),
            ],
          ),
        ),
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
              // Logic for navigation from bottom bar
              if (i == 0) TTSService().speak('Home');
              if (i == 1) TTSService().speak('Insights');
              if (i == 2) {
                TTSService().speak('Opening Read Documents');
                _navigateTo(const ReadDocumentScreen());
              }
              if (i == 3) {
                TTSService().speak('Opening Settings');
                _navigateTo(
                  const SettingsScreen(),
                ); // Navigate to Settings Screen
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

class _FeatureCard {
  final IconData icon;
  final String title;
  final Color bgColor;
  final Color accentColor;
  final Color iconBg;
  final VoidCallback? onTap;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.bgColor,
    required this.accentColor,
    required this.iconBg,
    this.onTap,
  });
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

class _HomeSoundWavePainter extends CustomPainter {
  final double progress;
  final Color color1;
  final Color color2;
  final bool flip;

  _HomeSoundWavePainter({
    required this.progress,
    required this.color1,
    required this.color2,
    this.flip = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (flip) {
      canvas.save();
      canvas.translate(0, size.height);
      canvas.scale(1, -1);
    }

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    const barCount = 36;
    final barWidth = size.width / barCount;
    final centerY = size.height / 2;

    for (int i = 0; i < barCount; i++) {
      final x = i * barWidth + barWidth / 2;
      final phase = (i / barCount * 2 * pi) + (progress * 2 * pi);
      final envelope = sin(i / barCount * pi);
      final barHeight = (size.height * 0.85 * envelope * ((sin(phase) + 1) / 2))
          .clamp(3.0, size.height * 0.9);

      final t = i / barCount;
      final color = Color.lerp(color1, color2, t)!;
      paint.color = color.withValues(alpha: 0.7);

      canvas.drawLine(
        Offset(x, centerY - barHeight / 2),
        Offset(x, centerY + barHeight / 2),
        paint,
      );
    }

    if (flip) canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HomeSoundWavePainter old) =>
      old.progress != progress;
}











































// import 'dart:math';
// import 'package:flutter/material.dart';
// import '../theme/app_theme.dart';
// import 'image_capture_screen.dart';
// import 'image_upload_screen.dart';
// import 'language_screen.dart'; 
// import 'read_document_screen.dart'; 
// import 'login_screen.dart'; 
// import 'ai_assistant_screen.dart'; // Added Import
// import 'settings_screen.dart';     // Added Import

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
//   late AnimationController _micPulseController;
//   late AnimationController _waveController;
//   late AnimationController _entranceController;

//   late Animation<double> _micPulse;
//   late Animation<double> _cardEntrance;

//   int _selectedNavIndex = 0;

//   @override
//   void initState() {
//     super.initState();

//     _micPulseController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1400),
//     )..repeat(reverse: true);

//     _waveController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 2200),
//     )..repeat();

//     _entranceController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 900),
//     )..forward();

//     _micPulse = Tween<double>(begin: 0.92, end: 1.08).animate(
//       CurvedAnimation(parent: _micPulseController, curve: Curves.easeInOut),
//     );

//     _cardEntrance = CurvedAnimation(
//       parent: _entranceController,
//       curve: Curves.easeOutCubic,
//     );
//   }

//   @override
//   void dispose() {
//     _micPulseController.dispose();
//     _waveController.dispose();
//     _entranceController.dispose();
//     super.dispose();
//   }

//   // Helper method for smooth slide navigation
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
//             _buildTopBar(),
//             _buildSearchBar(),
//             Expanded(
//               child: SingleChildScrollView(
//                 physics: const BouncingScrollPhysics(),
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 20),
//                   child: Column(
//                     children: [
//                       const SizedBox(height: 24),
//                       _buildMicSection(),
//                       const SizedBox(height: 28),
//                       _buildFeaturesGrid(),
//                       const SizedBox(height: 24),
//                       _buildAiAssistantBanner(),
//                       const SizedBox(height: 24),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             _buildBottomNav(),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildTopBar() {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   const Text(
//                     'Hello! ',
//                     style: TextStyle(
//                       fontSize: 22,
//                       fontWeight: FontWeight.w700,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                   const Text('👋', style: TextStyle(fontSize: 20)),
//                 ],
//               ),
//               const SizedBox(height: 2),
//               const Text(
//                 'How can I assist you today?',
//                 style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
//               ),
//             ],
//           ),
//           GestureDetector(
//             onTap: () => _navigateTo(const LoginScreen()),
//             child: Container(
//               width: 42,
//               height: 42,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 gradient: const LinearGradient(
//                   colors: [AppColors.primaryBlue, AppColors.primaryPurple],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//                 boxShadow: [
//                   BoxShadow(
//                     color: AppColors.primaryBlue.withOpacity(0.4),
//                     blurRadius: 12,
//                     spreadRadius: 1,
//                   ),
//                 ],
//               ),
//               child: const Icon(Icons.person_outline, color: Colors.white, size: 22),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSearchBar() {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
//       child: Container(
//         height: 46,
//         decoration: BoxDecoration(
//           color: AppColors.cardBg,
//           borderRadius: BorderRadius.circular(14),
//           border: Border.all(color: AppColors.cardBorder),
//         ),
//         child: Row(
//           children: [
//             const SizedBox(width: 14),
//             Icon(Icons.search, color: AppColors.textMuted, size: 20),
//             const SizedBox(width: 10),
//             const Text(
//               'Search...',
//               style: TextStyle(color: AppColors.textMuted, fontSize: 14),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildMicSection() {
//     return AnimatedBuilder(
//       animation: _waveController,
//       builder: (context, child) {
//         return Column(
//           children: [
//             SizedBox(
//               width: double.infinity,
//               height: 44,
//               child: CustomPaint(
//                 painter: _HomeSoundWavePainter(
//                   progress: _waveController.value,
//                   color1: AppColors.primaryBlue,
//                   color2: AppColors.accentPink,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 16),
//             AnimatedBuilder(
//               animation: _micPulseController,
//               builder: (context, child) {
//                 return Stack(
//                   alignment: Alignment.center,
//                   children: [
//                     Container(
//                       width: 100 * _micPulse.value,
//                       height: 100 * _micPulse.value,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         border: Border.all(
//                           color: AppColors.primaryBlue.withOpacity(0.2),
//                           width: 1,
//                         ),
//                       ),
//                     ),
//                     Container(
//                       width: 80 * _micPulse.value,
//                       height: 80 * _micPulse.value,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         border: Border.all(
//                           color: AppColors.primaryBlue.withOpacity(0.35),
//                           width: 1.5,
//                         ),
//                       ),
//                     ),
//                     Container(
//                       width: 64,
//                       height: 64,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         gradient: const LinearGradient(
//                           colors: [AppColors.primaryBlue, AppColors.primaryPurple],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         boxShadow: [
//                           BoxShadow(
//                             color: AppColors.primaryBlue.withOpacity(0.5),
//                             blurRadius: 20,
//                             spreadRadius: 2,
//                           ),
//                           BoxShadow(
//                             color: AppColors.primaryPurple.withOpacity(0.3),
//                             blurRadius: 30,
//                             spreadRadius: 5,
//                           ),
//                         ],
//                       ),
//                       child: const Icon(Icons.mic, color: Colors.white, size: 30),
//                     ),
//                   ],
//                 );
//               },
//             ),
//             const SizedBox(height: 16),
//             SizedBox(
//               width: double.infinity,
//               height: 44,
//               child: CustomPaint(
//                 painter: _HomeSoundWavePainter(
//                   progress: _waveController.value + 0.5,
//                   color1: AppColors.primaryPurple,
//                   color2: AppColors.accentCyan,
//                   flip: true,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               'Tap to speak',
//               style: TextStyle(fontSize: 13, color: AppColors.textMuted),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildFeaturesGrid() {
//     final features = [
//       _FeatureCard(
//         icon: Icons.camera_alt_outlined,
//         title: 'Image\nCapture',
//         bgColor: AppColors.cardBlue,
//         accentColor: AppColors.primaryBlue,
//         iconBg: const Color(0xFF2A3A7E),
//         onTap: () => _navigateTo(const ImageCaptureScreen()),
//       ),
//       _FeatureCard(
//         icon: Icons.upload_outlined,
//         title: 'Image\nUpload',
//         bgColor: AppColors.cardPurple,
//         accentColor: AppColors.primaryPurple,
//         iconBg: const Color(0xFF3D2A7E),
//         onTap: () => _navigateTo(const ImageUploadScreen()),
//       ),
//       _FeatureCard(
//         icon: Icons.description_outlined,
//         title: 'Read\nDocuments',
//         bgColor: AppColors.cardGreen,
//         accentColor: const Color(0xFF34D399),
//         iconBg: const Color(0xFF1E4A3A),
//         onTap: () => _navigateTo(const ReadDocumentScreen()),
//       ),
//       _FeatureCard(
//         icon: Icons.language_outlined,
//         title: 'Language\nSettings',
//         bgColor: AppColors.cardOrange,
//         accentColor: const Color(0xFFFBBF24),
//         iconBg: const Color(0xFF4A3A1E),
//         onTap: () => _navigateTo(const LanguageScreen()),
//       ),
//     ];

//     return AnimatedBuilder(
//       animation: _cardEntrance,
//       builder: (context, child) {
//         return Opacity(
//           opacity: _cardEntrance.value,
//           child: Transform.translate(
//             offset: Offset(0, 20 * (1 - _cardEntrance.value)),
//             child: child,
//           ),
//         );
//       },
//       child: GridView.count(
//         crossAxisCount: 2,
//         shrinkWrap: true,
//         physics: const NeverScrollableScrollPhysics(),
//         mainAxisSpacing: 14,
//         crossAxisSpacing: 14,
//         childAspectRatio: 1.55,
//         children: features.map(_buildFeatureTile).toList(),
//       ),
//     );
//   }

//   Widget _buildFeatureTile(_FeatureCard card) {
//     return GestureDetector(
//       onTap: card.onTap,
//       child: Container(
//         decoration: BoxDecoration(
//           color: card.bgColor,
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(
//             color: card.accentColor.withOpacity(0.25),
//             width: 1,
//           ),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(14),
//           child: Row(
//             children: [
//               Container(
//                 width: 42,
//                 height: 42,
//                 decoration: BoxDecoration(
//                   color: card.iconBg,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Icon(card.icon, color: card.accentColor, size: 22),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Text(
//                   card.title,
//                   style: const TextStyle(
//                     fontSize: 13,
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.textPrimary,
//                     height: 1.3,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildAiAssistantBanner() {
//     return AnimatedBuilder(
//       animation: _cardEntrance,
//       builder: (context, child) {
//         return Opacity(opacity: _cardEntrance.value, child: child);
//       },
//       child: GestureDetector(
//         onTap: () => _navigateTo(const AiAssistantScreen()), // Navigate to Assistant Screen
//         child: Container(
//           width: double.infinity,
//           padding: const EdgeInsets.all(18),
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: [
//                 AppColors.primaryBlue.withOpacity(0.25),
//                 AppColors.primaryPurple.withOpacity(0.2),
//               ],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//             borderRadius: BorderRadius.circular(18),
//             border: Border.all(
//               color: AppColors.primaryBlue.withOpacity(0.3),
//               width: 1,
//             ),
//           ),
//           child: Row(
//             children: [
//               Container(
//                 width: 48,
//                 height: 48,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   gradient: const LinearGradient(
//                     colors: [AppColors.primaryBlue, AppColors.primaryPurple],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: AppColors.primaryBlue.withOpacity(0.4),
//                       blurRadius: 12,
//                     ),
//                   ],
//                 ),
//                 child: const Icon(Icons.psychology_outlined, color: Colors.white, size: 26),
//               ),
//               const SizedBox(width: 14),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'AI Assistant',
//                       style: TextStyle(
//                         fontSize: 15,
//                         fontWeight: FontWeight.w700,
//                         color: AppColors.textPrimary,
//                       ),
//                     ),
//                     const SizedBox(height: 3),
//                     Text(
//                       'Ask anything or get help using voice commands',
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: AppColors.textSecondary,
//                         height: 1.3,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const Icon(Icons.arrow_forward_ios, color: AppColors.primaryBlue, size: 16),
//             ],
//           ),
//         ),
//       ),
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
//               // Logic for navigation from bottom bar
//               if (i == 2) _navigateTo(const ReadDocumentScreen());
//               if (i == 3) _navigateTo(const SettingsScreen()); // Navigate to Settings Screen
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

// class _FeatureCard {
//   final IconData icon;
//   final String title;
//   final Color bgColor;
//   final Color accentColor;
//   final Color iconBg;
//   final VoidCallback? onTap;

//   const _FeatureCard({
//     required this.icon,
//     required this.title,
//     required this.bgColor,
//     required this.accentColor,
//     required this.iconBg,
//     this.onTap,
//   });
// }

// class _NavItem {
//   final IconData icon;
//   final IconData activeIcon;
//   final String label;
//   const _NavItem({required this.icon, required this.activeIcon, required this.label});
// }

// class _HomeSoundWavePainter extends CustomPainter {
//   final double progress;
//   final Color color1;
//   final Color color2;
//   final bool flip;

//   _HomeSoundWavePainter({
//     required this.progress,
//     required this.color1,
//     required this.color2,
//     this.flip = false,
//   });

//   @override
//   void paint(Canvas canvas, Size size) {
//     if (flip) {
//       canvas.save();
//       canvas.translate(0, size.height);
//       canvas.scale(1, -1);
//     }

//     final paint = Paint()
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 2.2
//       ..strokeCap = StrokeCap.round;

//     const barCount = 36;
//     final barWidth = size.width / barCount;
//     final centerY = size.height / 2;

//     for (int i = 0; i < barCount; i++) {
//       final x = i * barWidth + barWidth / 2;
//       final phase = (i / barCount * 2 * pi) + (progress * 2 * pi);
//       final envelope = sin(i / barCount * pi);
//       final barHeight = (size.height * 0.85 * envelope * ((sin(phase) + 1) / 2))
//           .clamp(3.0, size.height * 0.9);

//       final t = i / barCount;
//       final color = Color.lerp(color1, color2, t)!;
//       paint.color = color.withOpacity(0.7);

//       canvas.drawLine(
//         Offset(x, centerY - barHeight / 2),
//         Offset(x, centerY + barHeight / 2),
//         paint,
//       );
//     }

//     if (flip) canvas.restore();
//   }

//   @override
//   bool shouldRepaint(covariant _HomeSoundWavePainter old) =>
//       old.progress != progress;
// }