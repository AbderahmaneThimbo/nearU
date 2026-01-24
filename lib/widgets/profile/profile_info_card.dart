import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_text_field.dart';

class ProfileInfoCard extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController bioController;
  final bool isDark;

  const ProfileInfoCard({
    super.key,
    required this.nameController,
    required this.bioController,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return _buildCard(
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
                  Icons.person,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Informations personnelles',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          AppTextField(
            controller: nameController,
            label: 'Nom d\'affichage',
            icon: Icons.person_outline,
            validator: (v) => v?.isEmpty ?? true ? 'Requis' : null,
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: bioController,
            label: 'Bio',
            icon: Icons.edit_note,
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildCard({required bool isDark, required Widget child}) {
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
}
