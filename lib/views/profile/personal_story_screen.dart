import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/helpers.dart';
import '../../providers/profile_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class PersonalStoryScreen extends ConsumerStatefulWidget {
  const PersonalStoryScreen({super.key});

  @override
  ConsumerState<PersonalStoryScreen> createState() => _PersonalStoryScreenState();
}

class _PersonalStoryScreenState extends ConsumerState<PersonalStoryScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _storyController;
  late TextEditingController _professionController;
  late TextEditingController _occupationController;
  late TextEditingController _heightController;
  late TextEditingController _aboutMeController;

  bool _isInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      final profileState = ref.read(currentProfileProvider);
      _storyController = TextEditingController(text: profileState.profile?.myStory ?? '');
      _professionController = TextEditingController(text: profileState.profile?.profession ?? '');
      _occupationController = TextEditingController(text: profileState.profile?.occupation ?? '');
      _heightController = TextEditingController(text: profileState.profile?.height ?? '');
      _aboutMeController = TextEditingController(text: profileState.profile?.aboutMe ?? '');
      _isInit = true;
    }
  }

  @override
  void dispose() {
    _storyController.dispose();
    _professionController.dispose();
    _occupationController.dispose();
    _heightController.dispose();
    _aboutMeController.dispose();
    super.dispose();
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
        'maritalStatus': currentProfile?.maritalStatus ?? 'Single',
        'education': currentProfile?.education ?? '',
        'languagesSpoken': currentProfile?.languagesSpoken ?? [],
        'familyValues': currentProfile?.familyValues ?? '',
        'interests': currentProfile?.interests ?? '',
        'foodPreference': currentProfile?.foodPreference ?? '',
        'smoking': currentProfile?.smoking ?? '',
        'religiousPreference': currentProfile?.religiousPreference ?? '',
        'profilePicture': currentProfile?.profilePicture ?? '',
        'profession': _professionController.text.trim(),
        'occupation': _occupationController.text.trim(),
        'height': _heightController.text.trim(),
        'aboutMe': _aboutMeController.text.trim(),
        'myStory': _storyController.text.trim(),
      });

      if (success && mounted) {
        Helpers.showSnackBar(context, 'Personal info updated successfully!');
        Navigator.pop(context);
      } else if (mounted) {
        final error = ref.read(currentProfileProvider).error ?? 'Failed to save personal info';
        Helpers.showSnackBar(context, error, isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(currentProfileProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.p24, vertical: AppSizes.p8),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Personal Info 📝',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: AppSizes.p8),
                const Text(
                  'Share your background and tell us a little more about yourself.',
                  style: TextStyle(
                    fontSize: AppSizes.f14,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: AppSizes.p32),

                CustomTextField(
                  label: 'Profession *',
                  hint: 'e.g. Software Engineer, Teacher, Business Owner',
                  controller: _professionController,
                  prefixIcon: Icons.work_outline,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Profession is required';
                    return null;
                  },
                ),
                const SizedBox(height: AppSizes.p20),
                CustomTextField(
                  label: 'Current Employment Status *',
                  hint: 'e.g. Full-time employed, Self-employed, Student',
                  controller: _occupationController,
                  prefixIcon: Icons.badge_outlined,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Employment details are required';
                    return null;
                  },
                ),
                const SizedBox(height: AppSizes.p20),
                CustomTextField(
                  label: 'Height *',
                  hint: 'e.g. 5\'6" or 168 cm',
                  controller: _heightController,
                  prefixIcon: Icons.height_outlined,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Height is required';
                    return null;
                  },
                ),
                const SizedBox(height: AppSizes.p20),
                CustomTextField(
                  label: 'About Me (Interests & Hobbies) *',
                  hint: 'Describe your daily hobbies, what you enjoy doing, etc.',
                  controller: _aboutMeController,
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'About me section is required';
                    return null;
                  },
                ),
                const SizedBox(height: AppSizes.p20),
                CustomTextField(
                  label: 'My Story *',
                  hint: 'Write your personal story here...',
                  controller: _storyController,
                  maxLines: 6,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please add your personal info';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSizes.p32),

                CustomButton(
                  text: 'Save & Complete Profile',
                  isLoading: profileState.isLoading,
                  onPressed: _handleSave,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
