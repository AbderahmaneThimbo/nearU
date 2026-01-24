import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../providers/theme_provider.dart';
import 'package:provider/provider.dart';

class ProfileSettingsCard extends StatelessWidget {
  final bool isVisible;
  final ValueChanged<bool> onVisibilityChanged;
  final VoidCallback onThemeToggle;
  final bool isDark;

  const ProfileSettingsCard({
    super.key,
    required this.isVisible,
    required this.onVisibilityChanged,
    required this.onThemeToggle,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return _buildCard(
      context: context,
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.settings,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Paramètres',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Theme toggle
          _buildSettingTile(
            icon: themeProvider.isSystemMode
                ? Icons.brightness_auto
                : themeProvider.isDarkMode
                    ? Icons.dark_mode
                    : Icons.light_mode,
            title: 'Thème',
            subtitle: themeProvider.isSystemMode
                ? 'Automatique (Système)'
                : themeProvider.isDarkMode
                    ? 'Mode sombre'
                    : 'Mode clair',
            trailing: IconButton(
              icon: const Icon(Icons.arrow_forward_ios, size: 16),
              onPressed: onThemeToggle,
              color: AppColors.primary,
            ),
          ),
          const Divider(height: 24),
          // Visibility toggle
          _buildSettingTile(
            icon: isVisible ? Icons.visibility : Icons.visibility_off,
            title: 'Visibilité',
            subtitle:
                isVisible ? 'Visible sur la carte' : 'Caché sur la carte',
            trailing: Switch(
              value: isVisible,
              onChanged: onVisibilityChanged,
              activeColor: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({
    required BuildContext context,
    required bool isDark,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800.withOpacity(0.5) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.3)
                : Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        trailing,
      ],
    );
  }
}
