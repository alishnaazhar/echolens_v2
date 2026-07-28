import 'package:echolens/services/tts_service.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/voice_navigation_mixin.dart';
import 'settings_screen.dart'; // Added Import
import 'read_document_screen.dart'; // Added Import

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen>
    with TickerProviderStateMixin, VoiceNavigationMixin<LanguageScreen> {
  late AnimationController _entranceController;
  late Animation<double> _entrance;

  String _selectedLanguage = 'English';

  final List<_LanguageOption> _languages = [
    _LanguageOption(name: 'English', nativeName: 'English', flag: '🇬🇧'),
    _LanguageOption(name: 'Urdu', nativeName: 'اردو', flag: '🇵🇰'),
  ];

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();

    _entrance = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      TTSService().speak(
        'Language. What language do you want to set, English or Urdu?',
      );
    });
  }

  @override
  void dispose() {
    TTSService().stop();
    _entranceController.dispose();
    super.dispose();
  }

  // Added helper method for smooth slide transitions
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _entrance,
          builder: (context, child) => Opacity(
            opacity: _entrance.value,
            child: Transform.translate(
              offset: Offset(0, 24 * (1 - _entrance.value)),
              child: child,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(context),
              const SizedBox(height: 8),
              _buildHeader(),
              const SizedBox(height: 20),
              Expanded(child: _buildLanguageList()),
              _buildFooterNote(),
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
            'Language',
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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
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
              Icons.language_outlined,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Language',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Choose your preferred language',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageList() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: _languages.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final lang = _languages[index];
        final isSelected = _selectedLanguage == lang.name;
        return _buildLanguageTile(lang, isSelected);
      },
    );
  }

  Widget _buildLanguageTile(_LanguageOption lang, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() => _selectedLanguage = lang.name);
        TTSService().speak('${lang.name} selected.');
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryBlue.withValues(alpha: 0.12)
              : AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryBlue.withValues(alpha: 0.5)
                : AppColors.cardBorder,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(lang.flag, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lang.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? AppColors.primaryBlue
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    lang.nativeName,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors.primaryBlue
                      : AppColors.cardBorder,
                  width: 2,
                ),
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [
                          AppColors.primaryBlue,
                          AppColors.primaryPurple,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 13)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooterNote() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Row(
        children: [
          Icon(Icons.volume_up_outlined, color: AppColors.textMuted, size: 16),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'All responses will be spoken in your selected language.',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ),
        ],
      ),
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
                Navigator.of(context).popUntil((route) => route.isFirst);
              } else if (i == 2) {
                _navigateTo(const ReadDocumentScreen());
              } else if (i == 3) {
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

class _LanguageOption {
  final String name;
  final String nativeName;
  final String flag;

  const _LanguageOption({
    required this.name,
    required this.nativeName,
    required this.flag,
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

// import 'package:flutter/material.dart';
// import '../theme/app_theme.dart';
// import 'settings_screen.dart';      // Added Import
// import 'read_document_screen.dart'; // Added Import

// class LanguageScreen extends StatefulWidget {
//   const LanguageScreen({super.key});

//   @override
//   State<LanguageScreen> createState() => _LanguageScreenState();
// }

// class _LanguageScreenState extends State<LanguageScreen>
//     with TickerProviderStateMixin {
//   late AnimationController _entranceController;
//   late Animation<double> _entrance;

//   String _selectedLanguage = 'English';

//   final List<_LanguageOption> _languages = [
//     _LanguageOption(code: 'en', name: 'English', nativeName: 'English', flag: '🇬🇧'),
//     _LanguageOption(code: 'ur', name: 'Urdu', nativeName: 'اردو', flag: '🇵🇰'),
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _entranceController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 700),
//     )..forward();

//     _entrance = CurvedAnimation(
//       parent: _entranceController,
//       curve: Curves.easeOutCubic,
//     );
//   }

//   @override
//   void dispose() {
//     _entranceController.dispose();
//     super.dispose();
//   }

//   // Added helper method for smooth slide transitions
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
//         child: AnimatedBuilder(
//           animation: _entrance,
//           builder: (context, child) => Opacity(
//             opacity: _entrance.value,
//             child: Transform.translate(
//               offset: Offset(0, 24 * (1 - _entrance.value)),
//               child: child,
//             ),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildTopBar(context),
//               const SizedBox(height: 8),
//               _buildHeader(),
//               const SizedBox(height: 20),
//               Expanded(child: _buildLanguageList()),
//               _buildFooterNote(),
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
//             'Language',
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

//   Widget _buildHeader() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       child: Row(
//         children: [
//           Container(
//             width: 44,
//             height: 44,
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(12),
//               gradient: const LinearGradient(
//                 colors: [AppColors.primaryBlue, AppColors.primaryPurple],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: AppColors.primaryBlue.withOpacity(0.4),
//                   blurRadius: 12,
//                 ),
//               ],
//             ),
//             child: const Icon(Icons.language_outlined, color: Colors.white, size: 22),
//           ),
//           const SizedBox(width: 14),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text(
//                 'Language',
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w700,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               const SizedBox(height: 2),
//               Text(
//                 'Choose your preferred language',
//                 style: TextStyle(
//                   fontSize: 12,
//                   color: AppColors.textMuted,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildLanguageList() {
//     return ListView.separated(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       itemCount: _languages.length,
//       separatorBuilder: (_, __) => const SizedBox(height: 10),
//       itemBuilder: (context, index) {
//         final lang = _languages[index];
//         final isSelected = _selectedLanguage == lang.name;
//         return _buildLanguageTile(lang, isSelected);
//       },
//     );
//   }

//   Widget _buildLanguageTile(_LanguageOption lang, bool isSelected) {
//     return GestureDetector(
//       onTap: () => setState(() => _selectedLanguage = lang.name),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 200),
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//         decoration: BoxDecoration(
//           color: isSelected
//               ? AppColors.primaryBlue.withOpacity(0.12)
//               : AppColors.cardBg,
//           borderRadius: BorderRadius.circular(14),
//           border: Border.all(
//             color: isSelected
//                 ? AppColors.primaryBlue.withOpacity(0.5)
//                 : AppColors.cardBorder,
//             width: isSelected ? 1.5 : 1,
//           ),
//         ),
//         child: Row(
//           children: [
//             Text(lang.flag, style: const TextStyle(fontSize: 24)),
//             const SizedBox(width: 14),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     lang.name,
//                     style: TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w600,
//                       color: isSelected
//                           ? AppColors.primaryBlue
//                           : AppColors.textPrimary,
//                     ),
//                   ),
//                   const SizedBox(height: 2),
//                   Text(
//                     lang.nativeName,
//                     style: const TextStyle(
//                       fontSize: 12,
//                       color: AppColors.textMuted,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             AnimatedContainer(
//               duration: const Duration(milliseconds: 200),
//               width: 22,
//               height: 22,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 border: Border.all(
//                   color: isSelected
//                       ? AppColors.primaryBlue
//                       : AppColors.cardBorder,
//                   width: 2,
//                 ),
//                 gradient: isSelected
//                     ? const LinearGradient(
//                         colors: [AppColors.primaryBlue, AppColors.primaryPurple],
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                       )
//                     : null,
//               ),
//               child: isSelected
//                   ? const Icon(Icons.check, color: Colors.white, size: 13)
//                   : null,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildFooterNote() {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
//       child: Row(
//         children: [
//           Icon(Icons.volume_up_outlined, color: AppColors.textMuted, size: 16),
//           const SizedBox(width: 8),
//           const Expanded(
//             child: Text(
//               'All responses will be spoken in your selected language.',
//               style: TextStyle(fontSize: 12, color: AppColors.textMuted),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // Updated Bottom Nav with working navigation for Home, Docs, and Settings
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
//           final isActive = false; // Secondary screen context

//           return GestureDetector(
//             onTap: () {
//               if (i == 0) {
//                  Navigator.of(context).popUntil((route) => route.isFirst);
//               } else if (i == 2) {
//                 _navigateTo(const ReadDocumentScreen());
//               } else if (i == 3) {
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

// class _LanguageOption {
//   final String code;
//   final String name;
//   final String nativeName;
//   final String flag;

//   const _LanguageOption({
//     required this.code,
//     required this.name,
//     required this.nativeName,
//     required this.flag,
//   });
// }

// class _NavItem {
//   final IconData icon;
//   final IconData activeIcon;
//   final String label;
//   const _NavItem({required this.icon, required this.activeIcon, required this.label});
// }
