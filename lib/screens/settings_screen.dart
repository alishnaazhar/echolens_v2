import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/voice_navigation_mixin.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with VoiceNavigationMixin<SettingsScreen> {
  int _selectedNavIndex = 3; // Active index for Settings
  bool _isDarkMode = true;
  bool _isVibration = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 30),
                    _buildSectionTitle('Preferences'),
                    const SizedBox(height: 12),
                    _buildSettingItem(Icons.language, 'Language', trailingText: 'English'),
                    _buildSettingItem(Icons.settings_voice, 'Voice speed', trailingText: 'Normal'),
                    _buildSettingItem(Icons.person_outline, 'Voice type', trailingText: 'Male'),
                    _buildToggleItem(Icons.dark_mode_outlined, 'Dark Mode', _isDarkMode, (v) => setState(() => _isDarkMode = v)),
                    _buildToggleItem(Icons.notifications_none, 'Vibration', _isVibration, (v) => setState(() => _isVibration = v)),
                    
                    const SizedBox(height: 30),
                    _buildSectionTitle('Support'),
                    const SizedBox(height: 12),
                    _buildSettingItem(Icons.help_outline, 'How to use'),
                    _buildSettingItem(Icons.info_outline, 'Help & Support'),
                    const SizedBox(height: 20),
                  ],
                ),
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
              child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 20),
          const Text(
            'Settings',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w500),
    );
  }

  Widget _buildSettingItem(IconData icon, String title, {String? trailingText}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F2D), // Deep dark purple tint to match your screenshot
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70, size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15)),
          ),
          if (trailingText != null)
            Text(trailingText, style: const TextStyle(color: Colors.white38, fontSize: 13)),
          const SizedBox(width: 8),
          const Icon(Icons.arrow_forward_ios, color: Colors.white38, size: 14),
        ],
      ),
    );
  }

  Widget _buildToggleItem(IconData icon, String title, bool value, ValueChanged<bool> onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F2D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70, size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15)),
          ),
          CupertinoSwitch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.primaryPurple,
            inactiveTrackColor: Colors.white10,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    final navItems = [
      {'icon': Icons.home_outlined, 'activeIcon': Icons.home, 'label': 'Home'},
      {'icon': Icons.insights_outlined, 'activeIcon': Icons.insights, 'label': 'Insights'},
      {'icon': Icons.description_outlined, 'activeIcon': Icons.description, 'label': 'Docs'},
      {'icon': Icons.settings_outlined, 'activeIcon': Icons.settings, 'label': 'Settings'},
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
          final isActive = _selectedNavIndex == i;
          return GestureDetector(
            onTap: () {
              if (i == 0) Navigator.pop(context);
              setState(() => _selectedNavIndex = i);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 36,
                  decoration: isActive ? BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: LinearGradient(colors: [
                      AppColors.primaryBlue.withValues(alpha: 0.25),
                      AppColors.primaryPurple.withValues(alpha: 0.15),
                    ]),
                  ) : null,
                  child: Icon(
                    isActive ? navItems[i]['activeIcon'] as IconData : navItems[i]['icon'] as IconData,
                    color: isActive ? AppColors.primaryBlue : AppColors.textMuted,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  navItems[i]['label'] as String,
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