import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/helpers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../../core/network/api_endpoints.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class EditBasicInfoScreen extends ConsumerStatefulWidget {
  const EditBasicInfoScreen({super.key});

  @override
  ConsumerState<EditBasicInfoScreen> createState() => _EditBasicInfoScreenState();
}

class _EditBasicInfoScreenState extends ConsumerState<EditBasicInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  
  final _picker = ImagePicker();
  bool _isUploadingPhoto = false;
  bool _isSavingName = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = ref.read(authProvider);
      if (authState.user != null && authState.user!.fullName.isNotEmpty) {
        _nameController.text = authState.user!.fullName;
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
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

  void _handleSaveName() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSavingName = true;
      });
      
      final success = await ref.read(currentProfileProvider.notifier).updateName(_nameController.text.trim());
      
      if (success && mounted) {
        setState(() {
          _isSavingName = false;
        });
        Helpers.showSnackBar(context, 'Name updated successfully! ✨');
        Navigator.pop(context);
      } else if (mounted) {
        setState(() {
          _isSavingName = false;
        });
        final error = ref.read(currentProfileProvider).error ?? 'Failed to update name';
        Helpers.showSnackBar(context, error, isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(currentProfileProvider);
    final profilePicture = profileState.profile?.profilePicture ?? '';
    final initials = _nameController.text.isNotEmpty 
        ? _nameController.text.substring(0, 1).toUpperCase() 
        : 'US';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Basic Info', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.p20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: AppSizes.p20),
              // Profile Picture Editing
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary, width: 3),
                      color: AppColors.secondary.withValues(alpha: 0.2),
                    ),
                    child: _isUploadingPhoto
                        ? const Center(child: CircularProgressIndicator())
                        : profilePicture.isNotEmpty
                            ? ClipOval(
                                child: Image.network(
                                  '${ApiEndpoints.serverUrl}$profilePicture',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Center(
                                      child: Text(initials, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: AppColors.primary)),
                                    );
                                  },
                                ),
                              )
                            : Center(
                                child: Text(initials, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: AppColors.primary)),
                              ),
                  ),
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 24),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.p40),
              
              // Name Editing
              CustomTextField(
                controller: _nameController,
                label: 'Full Name',
                hint: 'Enter your full name',
                prefixIcon: Icons.person_outline,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 60),
              CustomButton(
                text: 'Save Changes',
                onPressed: _handleSaveName,
                isLoading: _isSavingName,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
