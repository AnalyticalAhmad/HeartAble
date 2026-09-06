import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/network/api_endpoints.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import 'edit_profile_screen.dart';
import 'edit_disability_screen.dart';
import 'edit_partner_preferences_screen.dart';
import 'edit_lifestyle_screen.dart';
import 'edit_basic_info_screen.dart';
import 'settings_screen.dart';
import '../../widgets/circular_profile_photo_preview.dart';

class ProfileMenuScreen extends ConsumerWidget {
  const ProfileMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final profileState = ref.watch(currentProfileProvider);

    final fullName = authState.user?.fullName ?? 'User';
    final photoUrl = profileState.profile?.profilePicture ?? '';
    final fullPhotoUrl =
        photoUrl.isNotEmpty ? '${ApiEndpoints.serverUrl}$photoUrl' : '';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('My Profile',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: AppSizes.p24),
            // Profile Picture
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                GestureDetector(
                  onTap: fullPhotoUrl.isEmpty
                      ? null
                      : () => showCircularProfilePhotoPreview(
                          context, fullPhotoUrl),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    backgroundImage: fullPhotoUrl.isNotEmpty
                        ? NetworkImage(fullPhotoUrl)
                        : null,
                    child: fullPhotoUrl.isEmpty
                        ? Text(
                            fullName.isNotEmpty
                                ? fullName.substring(0, 1).toUpperCase()
                                : 'U',
                            style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary),
                          )
                        : null,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const EditBasicInfoScreen()))
                        .then((_) {
                      ref.invalidate(currentProfileProvider);
                      ref.invalidate(authProvider);
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary, width: 2),
                    ),
                    child: const Icon(
                      Icons.edit,
                      color: AppColors.primary,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.p16),
            Text(
              fullName,
              style: const TextStyle(
                  fontSize: AppSizes.f24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 0),
            Text(
              authState.user?.email ?? '',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSizes.p32),

            // Menu Items
            _buildMenuItem(
              icon: Icons.person_outline,
              title: 'Personal Info',
              subtitle: 'Edit about me, story, height & profession',
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const EditProfileScreen()));
              },
            ),
            const Divider(height: 1),
            _buildMenuItem(
              icon: Icons.accessible_rounded,
              title: 'Disability Info',
              subtitle: 'View your disability details',
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const EditDisabilityScreen()));
              },
            ),
            const Divider(height: 1),
            _buildMenuItem(
              icon: Icons.favorite_border_rounded,
              title: 'Partner Preferences',
              subtitle: 'View your partner requirements',
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const EditPartnerPreferencesScreen()));
              },
            ),
            const Divider(height: 1),
            _buildMenuItem(
              icon: Icons.psychology_outlined,
              title: 'Lifestyle & Personality',
              subtitle: 'Food, smoking, values & traits',
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const EditLifestyleScreen()));
              },
            ),
            const Divider(height: 1),
            _buildMenuItem(
              icon: Icons.settings_outlined,
              title: 'Settings',
              subtitle: 'Logout and manage your account',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
            const SizedBox(height: AppSizes.p32),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
      {required IconData icon,
      required String title,
      required String subtitle,
      required VoidCallback onTap}) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSizes.p24, vertical: AppSizes.p8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.primary),
      ),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      subtitle: Text(subtitle,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
      onTap: onTap,
    );
  }
}
