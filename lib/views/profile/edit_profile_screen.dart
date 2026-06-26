import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/helpers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../../models/profile_model.dart';
import '../../routes/route_names.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import '../../core/network/api_endpoints.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _professionController;
  late TextEditingController _occupationController;
  late TextEditingController _heightController;
  late TextEditingController _aboutController;
  late TextEditingController _storyController;

  bool _isInit = false;
  final _picker = ImagePicker();
  bool _isUploadingPhoto = false;

  @override
  void initState() {
    super.initState();
    _professionController = TextEditingController();
    _occupationController = TextEditingController();
    _heightController = TextEditingController();
    _aboutController = TextEditingController();
    _storyController = TextEditingController();
  }

  void _populateControllers(ProfileModel profile) {
    if (_professionController.text.isEmpty && profile.profession.isNotEmpty) {
      _professionController.text = profile.profession;
    }
    if (_occupationController.text.isEmpty && profile.occupation.isNotEmpty) {
      _occupationController.text = profile.occupation;
    }
    if (_heightController.text.isEmpty && profile.height.isNotEmpty) {
      _heightController.text = profile.height;
    }
    if (_aboutController.text.isEmpty && profile.aboutMe.isNotEmpty) {
      _aboutController.text = profile.aboutMe;
    }
    if (_storyController.text.isEmpty && profile.myStory.isNotEmpty) {
      _storyController.text = profile.myStory;
    }
  }

  @override
  void dispose() {
    _professionController.dispose();
    _occupationController.dispose();
    _heightController.dispose();
    _aboutController.dispose();
    _storyController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _isUploadingPhoto = true;
        });
        
        final success = await ref.read(currentProfileProvider.notifier).uploadPhoto(bytes, pickedFile.name);
        if (success && mounted) {
          setState(() {
            _isUploadingPhoto = false;
          });
          Helpers.showSnackBar(context, 'Profile photo updated successfully 📸');
        } else if (mounted) {
          setState(() {
            _isUploadingPhoto = false;
          });
          Helpers.showSnackBar(context, 'Failed to upload photo', isError: true);
        }
      }
    } catch (e) {
      print('Pick image error: $e');
    }
  }

  void _handleSave() async {
    if (_formKey.currentState!.validate()) {
      final currentProfile = ref.read(currentProfileProvider).profile;
      
      final success = await ref.read(currentProfileProvider.notifier).setupProfile({
        'dateOfBirth': currentProfile?.dateOfBirth ?? '',
        'gender': currentProfile?.gender ?? 'Female',
        'city': currentProfile?.city ?? '',
        'country': currentProfile?.country ?? '',
        'religion': currentProfile?.religion ?? '',
        'profilePicture': currentProfile?.profilePicture ?? '',
        'maritalStatus': currentProfile?.maritalStatus ?? 'Single',
        
        // Edited details
        'education': currentProfile?.education ?? '',
        'profession': _professionController.text.trim(),
        'occupation': _occupationController.text.trim(),
        'height': _heightController.text.trim(),
        'languagesSpoken': currentProfile?.languagesSpoken ?? [],
        'aboutMe': _aboutController.text.trim(),
        'myStory': _storyController.text.trim(),
      });

      if (success && mounted) {
        Helpers.showSnackBar(context, 'Profile updated successfully! ✨');
      } else if (mounted) {
        final error = ref.read(currentProfileProvider).error ?? 'Failed to save changes';
        Helpers.showSnackBar(context, error, isError: true);
      }
    }
  }

  void _handleLogout() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.r12)),
          title: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No', style: TextStyle(color: AppColors.textSecondary)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Yes', style: TextStyle(color: AppColors.rejectedText, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await ref.read(authProvider.notifier).logout();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, RouteNames.splash, (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(currentProfileProvider);
    final authState = ref.watch(authProvider);

    // Populate controllers when profile data arrives from backend
    if (profileState.profile != null) {
      _populateControllers(profileState.profile!);
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('My Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.rejectedText),
            onPressed: _handleLogout,
          )
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.p24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Top user info summary
                GestureDetector(
                  onTap: _isUploadingPhoto ? null : _pickImage,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                        backgroundImage: profileState.profile?.profilePicture.isNotEmpty == true
                            ? NetworkImage('${ApiEndpoints.serverUrl}${profileState.profile!.profilePicture}')
                            : null,
                        child: _isUploadingPhoto
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : profileState.profile?.profilePicture.isEmpty == true
                                ? Text(
                                    authState.user?.fullName.substring(0, 1).toUpperCase() ?? 'U',
                                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary),
                                  )
                                : null,
                      ),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.p12),
                Text(
                  authState.user?.fullName ?? 'User Name',
                  style: const TextStyle(fontSize: AppSizes.f20, fontWeight: FontWeight.bold),
                ),
                Text(
                  authState.user?.email ?? 'user@email.com',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSizes.p24),
                const Divider(),
                const SizedBox(height: AppSizes.p16),
                
                // Form Fields
                CustomTextField(
                  label: 'Profession',
                  controller: _professionController,
                  prefixIcon: Icons.work_outline,
                ),
                const SizedBox(height: AppSizes.p20),
                
                CustomTextField(
                  label: 'Employment status',
                  controller: _occupationController,
                  prefixIcon: Icons.badge_outlined,
                ),
                const SizedBox(height: AppSizes.p20),
                
                CustomTextField(
                  label: 'Height',
                  controller: _heightController,
                  prefixIcon: Icons.height_outlined,
                ),
                const SizedBox(height: AppSizes.p20),
                
                CustomTextField(
                  label: 'About Me',
                  controller: _aboutController,
                  maxLines: 3,
                ),
                const SizedBox(height: AppSizes.p20),
                
                CustomTextField(
                  label: '💬 My Story',
                  controller: _storyController,
                  maxLines: 5,
                ),
                const SizedBox(height: AppSizes.p32),
                
                CustomButton(
                  text: 'Save Changes',
                  isLoading: profileState.isLoading,
                  onPressed: _handleSave,
                ),
                const SizedBox(height: AppSizes.p16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
