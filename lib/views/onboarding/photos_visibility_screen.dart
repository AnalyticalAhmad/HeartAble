import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/helpers.dart';
import '../../providers/profile_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/custom_button.dart';

class PhotosVisibilityScreen extends ConsumerStatefulWidget {
  const PhotosVisibilityScreen({super.key});

  @override
  ConsumerState<PhotosVisibilityScreen> createState() => _PhotosVisibilityScreenState();
}

class _PhotosVisibilityScreenState extends ConsumerState<PhotosVisibilityScreen> {
  File? _mainPhotoFile;
  File? _optionalPhotoFile;
  Uint8List? _mainPhotoBytes;
  Uint8List? _optionalPhotoBytes;
  final _picker = ImagePicker();
  
  bool _isUploadingMain = false;
  bool _isUploadingOptional = false;
  
  String _mainPhotoUrl = '';
  String _optionalPhotoUrl = '';
  
  String _selectedVisibility = 'approval'; // default matching mockup

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = ref.read(currentProfileProvider).profile;
      if (profile?.profilePicture != null && profile!.profilePicture.isNotEmpty) {
        setState(() {
          _mainPhotoUrl = profile.profilePicture;
        });
      }
    });
  }

  Future<void> _pickImage(bool isMain) async {
    try {
      final pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          if (isMain) {
            _mainPhotoFile = File(pickedFile.path);
            _mainPhotoBytes = bytes;
            _isUploadingMain = true;
          } else {
            _optionalPhotoFile = File(pickedFile.path);
            _optionalPhotoBytes = bytes;
            _isUploadingOptional = true;
          }
        });

        // Upload to server
        final success = await ref.read(currentProfileProvider.notifier).uploadPhoto(bytes, pickedFile.name);
        if (success && mounted) {
          final updatedProfile = ref.read(currentProfileProvider).profile;
          setState(() {
            if (isMain) {
              _mainPhotoUrl = updatedProfile?.profilePicture ?? '';
              _isUploadingMain = false;
            } else {
              _optionalPhotoUrl = updatedProfile?.profilePicture ?? '';
              _isUploadingOptional = false;
            }
          });
          Helpers.showSnackBar(context, 'Photo uploaded successfully 📸');
        } else if (mounted) {
          setState(() {
            if (isMain) {
              _isUploadingMain = false;
            } else {
              _isUploadingOptional = false;
            }
          });
          Helpers.showSnackBar(context, 'Failed to upload photo', isError: true);
        }
      }
    } catch (e) {
      print('Pick image error: $e');
    }
  }

  void _handleContinue() async {
    if (_mainPhotoUrl.isEmpty) {
      Helpers.showSnackBar(context, 'Please upload at least a profile photo to continue', isError: true);
      return;
    }

    // Set photo visibility and update profile state
    final success = await ref.read(currentProfileProvider.notifier).setupProfile({
      'profilePicture': _mainPhotoUrl,
      'height': _selectedVisibility == 'approval' ? 'private' : 'public', // mock visibility in height field or similar
    });

    if (success && mounted) {
      Navigator.pushNamed(context, RouteNames.onboardingPrivacy);
    } else if (mounted) {
      final error = ref.read(currentProfileProvider).error ?? 'Failed to update visibility settings';
      Helpers.showSnackBar(context, error, isError: true);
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
                  value: step / 5.0,
                  backgroundColor: Colors.grey.shade100,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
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
    required bool isMain,
    required bool isLoading,
    Uint8List? bytes,
    String? photoUrl,
  }) {
    ImageProvider? imageProvider;
    if (bytes != null) {
      imageProvider = MemoryImage(bytes);
    } else if (photoUrl != null && photoUrl.isNotEmpty) {
      // In production, prepend the backend base URL if it's a relative path.
      // Since HeartAble backend might run locally or use absolute URLs, we handle it appropriately.
      // E.g., NetworkImage('http://localhost:5001$photoUrl') or similar.
      // For now we assume photoUrl is a complete URL or the app handles it.
      imageProvider = NetworkImage(photoUrl.startsWith('http') ? photoUrl : 'http://localhost:5001$photoUrl');
    }

    return Expanded(
      child: GestureDetector(
        onTap: () => _pickImage(isMain),
        child: Container(
          height: 160,
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(AppSizes.r16),
            border: Border.all(color: Colors.grey.shade200),
            image: imageProvider != null 
                ? DecorationImage(
                    image: imageProvider, 
                    fit: BoxFit.cover
                  ) 
                : null,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (imageProvider == null && !isLoading)
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isMain ? Icons.camera_alt_outlined : Icons.add_rounded,
                      color: AppColors.primary,
                      size: 28,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      title,
                      style: const TextStyle(fontSize: AppSizes.f14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              if (isLoading)
                Container(
                  color: Colors.black.withValues(alpha: 0.3),
                  child: const Center(child: CircularProgressIndicator(color: Colors.white)),
                ),
            ],
          ),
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
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.p24, vertical: AppSizes.p16),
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

              // Photo Picker Row (matches Image 9)
              Row(
                children: [
                  _buildPhotoPickerBox(
                    title: 'Profile photo',
                    subtitle: 'Main',
                    isMain: true,
                    isLoading: _isUploadingMain,
                    bytes: _mainPhotoBytes,
                    photoUrl: _mainPhotoUrl,
                  ),
                  const SizedBox(width: 16),
                  _buildPhotoPickerBox(
                    title: 'Family-approved',
                    subtitle: 'Optional',
                    isMain: false,
                    isLoading: _isUploadingOptional,
                    bytes: _optionalPhotoBytes,
                    photoUrl: _optionalPhotoUrl,
                  ),
                ],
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
                    color: _selectedVisibility == 'everyone' ? Colors.pink.shade50.withValues(alpha: 0.2) : Colors.white,
                    borderRadius: BorderRadius.circular(AppSizes.r16),
                    border: Border.all(
                      color: _selectedVisibility == 'everyone' ? AppColors.primary : Colors.grey.shade200,
                      width: _selectedVisibility == 'everyone' ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.remove_red_eye_outlined, color: AppColors.textSecondary, size: 24),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Show to everyone',
                              style: TextStyle(fontSize: AppSizes.f14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Visible on your match card.',
                              style: TextStyle(fontSize: AppSizes.f12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Radio<String>(
                        value: 'everyone',
                        groupValue: _selectedVisibility,
                        activeColor: AppColors.primary,
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedVisibility = val);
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
                    color: _selectedVisibility == 'approval' ? Colors.pink.shade50.withValues(alpha: 0.2) : Colors.white,
                    borderRadius: BorderRadius.circular(AppSizes.r16),
                    border: Border.all(
                      color: _selectedVisibility == 'approval' ? AppColors.primary : Colors.grey.shade200,
                      width: _selectedVisibility == 'approval' ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.shield_outlined, color: AppColors.textSecondary, size: 24),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Show after approval',
                              style: TextStyle(fontSize: AppSizes.f14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Visible once you accept a request.',
                              style: TextStyle(fontSize: AppSizes.f12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Radio<String>(
                        value: 'approval',
                        groupValue: _selectedVisibility,
                        activeColor: AppColors.primary,
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedVisibility = val);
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
