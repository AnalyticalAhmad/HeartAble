import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/helpers.dart';
import '../../providers/profile_provider.dart';
import '../../providers/auth_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/custom_button.dart';
import '../../core/network/api_endpoints.dart';

class PhotosVisibilityScreen extends ConsumerStatefulWidget {
  const PhotosVisibilityScreen({super.key});

  @override
  ConsumerState<PhotosVisibilityScreen> createState() =>
      _PhotosVisibilityScreenState();
}

class _PhotosVisibilityScreenState
    extends ConsumerState<PhotosVisibilityScreen> {
  Uint8List? _mainPhotoBytes;
  final _picker = ImagePicker();

  bool _isUploadingMain = false;

  String _mainPhotoUrl = '';

  String _selectedVisibility = 'approval'; // default matching mockup

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = ref.read(currentProfileProvider).profile;
      if (profile?.profilePicture != null &&
          profile!.profilePicture.isNotEmpty) {
        setState(() {
          _mainPhotoUrl = profile.profilePicture;
        });
      }
    });
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _picker.pickImage(
          source: ImageSource.gallery, imageQuality: 70);
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _mainPhotoBytes = bytes;
          _isUploadingMain = true;
        });

        // Upload to server
        final success = await ref
            .read(currentProfileProvider.notifier)
            .uploadPhoto(bytes, pickedFile.name);
        if (success && mounted) {
          final updatedProfile = ref.read(currentProfileProvider).profile;
          setState(() {
            _mainPhotoUrl = updatedProfile?.profilePicture ?? '';
            _isUploadingMain = false;
          });
          Helpers.showSnackBar(context, 'Photo uploaded successfully 📸');
        } else if (mounted) {
          setState(() {
            _isUploadingMain = false;
          });
          Helpers.showSnackBar(context, 'Failed to upload photo',
              isError: true);
        }
      }
    } catch (e) {
      print('Pick image error: $e');
    }
  }

  void _handleContinue() async {
    if (_mainPhotoUrl.isEmpty) {
      Helpers.showSnackBar(
          context, 'Please upload at least a profile photo to continue',
          isError: true);
      return;
    }

    // Set photo visibility and update profile state
    final success =
        await ref.read(currentProfileProvider.notifier).setupProfile({
      'profilePicture': _mainPhotoUrl,
      'photoVisibility': _selectedVisibility,
    });

    if (success && mounted) {
      await ref.read(authProvider.notifier).updateOnboardingProgress('privacy');
      if (!mounted) return;
      Navigator.pushNamed(context, RouteNames.onboardingPrivacy);
    } else if (mounted) {
      final error = ref.read(currentProfileProvider).error ??
          'Failed to update visibility settings';
      Helpers.showSnackBar(context, error, isError: true);
    }
  }

  Widget buildOnboardingHeader(
      BuildContext context, int step, String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_rounded,
                  color: AppColors.textPrimary),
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
                  value: step / 5.0,
                  backgroundColor: Colors.grey.shade100,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.primary),
                  minHeight: 6,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$step/5',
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
          'STEP $step OF 5',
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

  Widget _buildPhotoPickerBox({
    required String title,
    required String subtitle,
    required bool isLoading,
    Uint8List? bytes,
    String? photoUrl,
  }) {
    ImageProvider? imageProvider;
    if (bytes != null) {
      imageProvider = MemoryImage(bytes);
    } else if (photoUrl != null && photoUrl.isNotEmpty) {
      final baseUrl = ApiEndpoints.serverUrl;
      imageProvider = NetworkImage(
          photoUrl.startsWith('http') ? photoUrl : '$baseUrl$photoUrl');
    }

    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(AppSizes.r16),
          border: Border.all(
              color: Colors.grey.shade300,
              width: 1.5,
              style: BorderStyle.solid),
          image: imageProvider != null
              ? DecorationImage(image: imageProvider, fit: BoxFit.cover)
              : null,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (imageProvider == null && !isLoading)
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.add_a_photo,
                    color: AppColors.primary,
                    size: 32,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: const TextStyle(
                        fontSize: AppSizes.f14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
            if (isLoading)
              Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(AppSizes.r16),
                ),
                child: const Center(
                    child: CircularProgressIndicator(color: Colors.white)),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(currentProfileProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.p24, vertical: AppSizes.p16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildOnboardingHeader(
                context,
                4,
                'Photos & visibility',
                'A warm, recent photo helps you feel real and trusted.',
              ),
              const SizedBox(height: AppSizes.p24),

              // Main Photo Picker
              _buildPhotoPickerBox(
                title: 'Profile photo',
                subtitle: 'Tap to upload a clear photo',
                isLoading: _isUploadingMain,
                bytes: _mainPhotoBytes,
                photoUrl: _mainPhotoUrl,
              ),
              const SizedBox(height: AppSizes.p32),

              // Visibility selection header
              const Text(
                'Who can see your photo?',
                style: TextStyle(
                  fontSize: AppSizes.f14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSizes.p16),

              // Visibility Options (matches Image 9)
              GestureDetector(
                onTap: () => setState(() => _selectedVisibility = 'everyone'),
                child: Container(
                  padding: const EdgeInsets.all(AppSizes.p16),
                  decoration: BoxDecoration(
                    color: _selectedVisibility == 'everyone'
                        ? Colors.pink.shade50.withValues(alpha: 0.2)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(AppSizes.r16),
                    border: Border.all(
                      color: _selectedVisibility == 'everyone'
                          ? AppColors.primary
                          : Colors.grey.shade200,
                      width: _selectedVisibility == 'everyone' ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.remove_red_eye_outlined,
                          color: AppColors.textSecondary, size: 24),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Show to everyone',
                              style: TextStyle(
                                  fontSize: AppSizes.f14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Visible on your match card.',
                              style: TextStyle(
                                  fontSize: AppSizes.f12,
                                  color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Radio<String>(
                        value: 'everyone',
                        groupValue: _selectedVisibility,
                        activeColor: AppColors.primary,
                        onChanged: (val) {
                          if (val != null)
                            setState(() => _selectedVisibility = val);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              GestureDetector(
                onTap: () => setState(() => _selectedVisibility = 'approval'),
                child: Container(
                  padding: const EdgeInsets.all(AppSizes.p16),
                  decoration: BoxDecoration(
                    color: _selectedVisibility == 'approval'
                        ? Colors.pink.shade50.withValues(alpha: 0.2)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(AppSizes.r16),
                    border: Border.all(
                      color: _selectedVisibility == 'approval'
                          ? AppColors.primary
                          : Colors.grey.shade200,
                      width: _selectedVisibility == 'approval' ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.shield_outlined,
                          color: AppColors.textSecondary, size: 24),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Show after approval',
                              style: TextStyle(
                                  fontSize: AppSizes.f14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Visible once you accept a request.',
                              style: TextStyle(
                                  fontSize: AppSizes.f12,
                                  color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Radio<String>(
                        value: 'approval',
                        groupValue: _selectedVisibility,
                        activeColor: AppColors.primary,
                        onChanged: (val) {
                          if (val != null)
                            setState(() => _selectedVisibility = val);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.p32),

              // Save & Continue Button
              CustomButton(
                text: 'Continue',
                isLoading: profileState.isLoading,
                onPressed: _handleContinue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
