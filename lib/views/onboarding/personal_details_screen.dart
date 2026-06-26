import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/helpers.dart';
import '../../providers/profile_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class PersonalDetailsScreen extends ConsumerStatefulWidget {
  const PersonalDetailsScreen({super.key});

  @override
  ConsumerState<PersonalDetailsScreen> createState() => _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends ConsumerState<PersonalDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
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
      _professionController = TextEditingController(text: profileState.profile?.profession ?? '');
      _occupationController = TextEditingController(text: profileState.profile?.occupation ?? '');
      _heightController = TextEditingController(text: profileState.profile?.height ?? '');
      _aboutMeController = TextEditingController(text: profileState.profile?.aboutMe ?? '');
      _isInit = true;
    }
  }

  @override
  void dispose() {
    _professionController.dispose();
    _occupationController.dispose();
    _heightController.dispose();
    _aboutMeController.dispose();
    super.dispose();
  }

  void _handleContinue() async {
    if (_formKey.currentState!.validate()) {
      final currentProfile = ref.read(currentProfileProvider).profile;

      final success = await ref.read(currentProfileProvider.notifier).setupProfile({
        'dateOfBirth': currentProfile?.dateOfBirth ?? '',
        'gender': currentProfile?.gender ?? 'Female',
        'city': currentProfile?.city ?? '',
        'country': currentProfile?.country ?? '',
        'religion': currentProfile?.religion ?? '',
        'profilePicture': currentProfile?.profilePicture ?? '',
        'maritalStatus': 'Single',
        
        // Personal details
        'education': currentProfile?.education ?? '',
        'languagesSpoken': currentProfile?.languagesSpoken ?? [],
        'profession': _professionController.text.trim(),
        'occupation': _occupationController.text.trim(),
        'height': _heightController.text.trim(),
        'aboutMe': _aboutMeController.text.trim(),
        'myStory': currentProfile?.myStory ?? '',
      });

      if (success && mounted) {
        Helpers.showSnackBar(context, 'Work & Background updated successfully!');
        Navigator.pop(context);
      } else if (mounted) {
        final error = ref.read(currentProfileProvider).error ?? 'Failed to save personal details';
        Helpers.showSnackBar(context, error, isError: true);
      }
    }
  }

  Widget buildOnboardingHeader(BuildContext context, int step, String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
              onPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushReplacementNamed(context, RouteNames.splash);
                }
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: step / 6.0,
                  backgroundColor: Colors.grey.shade100,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                  minHeight: 6,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$step/6',
              style: const TextStyle(
                fontSize: AppSizes.f12,
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.p24),
        Text(
          'STEP $step OF 6',
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: AppSizes.f12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: AppSizes.p8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
            height: 1.2,
          ),
        ),
        const SizedBox(height: AppSizes.p8),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: AppSizes.f14,
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
      ],
    );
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
          padding: const EdgeInsets.all(AppSizes.p24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Work & Background 📝',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: AppSizes.p8),
                const Text(
                  'Share your profession and hobbies.',
                  style: TextStyle(
                    fontSize: AppSizes.f14,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: AppSizes.p24),
                
                // Profession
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
                
                // Occupation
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
                
                // Height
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
                
                // About Me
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
                
                // Continue Button
                CustomButton(
                  text: 'Save & Continue',
                  isLoading: profileState.isLoading,
                  onPressed: _handleContinue,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
