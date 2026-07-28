import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/voice_navigation_mixin.dart';
import 'settings_screen.dart'; // Added Import

class ReadDocumentScreen extends StatefulWidget {
  const ReadDocumentScreen({super.key});

  @override
  State<ReadDocumentScreen> createState() => _ReadDocumentScreenState();
}

class _ReadDocumentScreenState extends State<ReadDocumentScreen>
    with TickerProviderStateMixin, VoiceNavigationMixin<ReadDocumentScreen> {
  late AnimationController _entranceController;
  late Animation<double> _entrance;

  // State for Hover/Selection and Footer
  int _hoverIndex = -1;
  int _selectedNavIndex = 2; // Defaulting to 'Docs' index

  final List<_DocTypeOption> _docTypes = [
    _DocTypeOption(
      title: 'PDF',
      subtitle: 'Read PDF documents',
      icon: Icons.picture_as_pdf,
      iconColor: Colors.redAccent,
    ),
    _DocTypeOption(
      title: 'WORD',
      subtitle: 'Read word documents',
      icon: Icons.description,
      iconColor: Colors.blueAccent,
    ),
    _DocTypeOption(
      title: 'Excel',
      subtitle: 'Read excel spreadsheets',
      icon: Icons.table_chart,
      iconColor: Colors.greenAccent,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();

    _entrance = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  // Helper method for smooth slide transitions (Added for consistency)
  void _navigateTo(Widget screen) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => screen,
        transitionsBuilder: (_, animation, _, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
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
              const SizedBox(height: 30),
              _buildSectionTitle('Select document type'),
              const SizedBox(height: 16),
              ...List.generate(_docTypes.length, (index) => _buildDocTile(index)),
              const Spacer(),
              _buildBrowseButton(),
              const SizedBox(height: 40),
              _buildBottomNav(), // Functional navigation bar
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
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 20),
          const Text(
            'Read Documents',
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

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          color: AppColors.textSecondary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildDocTile(int index) {
    final doc = _docTypes[index];
    bool isHovered = _hoverIndex == index;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: InkWell(
        onTapDown: (_) => setState(() => _hoverIndex = index),
        onTapUp: (_) => setState(() => _hoverIndex = -1),
        onTapCancel: () => setState(() => _hoverIndex = -1),
        onTap: () {},
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.all(16),
          transform: isHovered ? (Matrix4.identity()..scale(0.98)) : Matrix4.identity(),
          decoration: BoxDecoration(
            color: isHovered ? const Color(0xFF151529) : const Color(0xFF0A0A1A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isHovered ? doc.iconColor.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.05),
              width: isHovered ? 1.5 : 1,
            ),
            boxShadow: isHovered 
              ? [BoxShadow(color: doc.iconColor.withValues(alpha: 0.1), blurRadius: 10)] 
              : [],
          ),
          child: Row(
            children: [
              Icon(doc.icon, color: doc.iconColor, size: 30),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doc.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    doc.subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 12,
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBrowseButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: 0.1),
              Colors.black.withValues(alpha: 0.5),
            ],
          ),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            const Icon(Icons.folder, color: Colors.amber, size: 36),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BROWSE FILE',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  'SELECT FILE FROM DEVICE',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // UPDATED: Fully functional bottom navigation bar
  Widget _buildBottomNav() {
    final navItems = [
      _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home'),
      _NavItem(icon: Icons.insights_outlined, activeIcon: Icons.insights, label: 'Insights'),
      _NavItem(icon: Icons.description_outlined, activeIcon: Icons.description, label: 'Docs'),
      _NavItem(icon: Icons.settings_outlined, activeIcon: Icons.settings, label: 'Settings'),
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
              if (i == 0) {
                 // Clears the stack and goes back to Home
                 Navigator.of(context).popUntil((route) => route.isFirst);
              } else if (i == 3) {
                 // Navigates to Settings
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
                    color: isActive ? AppColors.primaryBlue : AppColors.textMuted,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 10,
                    color: isActive ? AppColors.primaryBlue : AppColors.textMuted,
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

class _DocTypeOption {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;

  const _DocTypeOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
  });
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({required this.icon, required this.activeIcon, required this.label});
}