import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/helpers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import 'package:flutter/services.dart';

class DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    // Remove all non-digits
    final text = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (text.length > 8) return oldValue;

    var newText = '';
    for (int i = 0; i < text.length; i++) {
      if (i == 2 || i == 4) {
        newText += '/';
      }
      newText += text[i];
    }

    // Keep cursor at the end
    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}

class BasicProfileScreen extends ConsumerStatefulWidget {
  const BasicProfileScreen({super.key});

  @override
  ConsumerState<BasicProfileScreen> createState() => _BasicProfileScreenState();
}

class _BasicProfileScreenState extends ConsumerState<BasicProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _dobController;
  late TextEditingController _countryController;
  late TextEditingController _cityController;
  late TextEditingController _languagesController;
  late TextEditingController _religionController;
  late TextEditingController _educationController;

  String _selectedGender = 'Female';
  Uint8List? _imageBytes;
  final _picker = ImagePicker();
  bool _isUploadingPhoto = false;
  String _photoUrl = '';

  bool _isInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      final profileState = ref.read(currentProfileProvider);
      _dobController =
          TextEditingController(text: profileState.profile?.dateOfBirth ?? '');
      _countryController =
          TextEditingController(text: profileState.profile?.country ?? '');
      _cityController =
          TextEditingController(text: profileState.profile?.city ?? '');
      _languagesController = TextEditingController(
          text: (profileState.profile?.languagesSpoken ?? []).join(', '));
      _religionController =
          TextEditingController(text: profileState.profile?.religion ?? '');
      _educationController =
          TextEditingController(text: profileState.profile?.education ?? '');
      _selectedGender = profileState.profile?.gender ?? 'Female';
      _isInit = true;
    }
  }

  @override
  void dispose() {
    _dobController.dispose();
    _countryController.dispose();
    _cityController.dispose();
    _languagesController.dispose();
    _religionController.dispose();
    _educationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _picker.pickImage(
          source: ImageSource.gallery, imageQuality: 70);
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _imageBytes = bytes;
          _isUploadingPhoto = true;
        });

        // DEBUG: Dump all SharedPreferences keys to find the token
        final prefs = await SharedPreferences.getInstance();
        final allKeys = prefs.getKeys();
        print('=== SharedPreferences DUMP ===');
        for (final key in allKeys) {
          final val = prefs.get(key);
          print(
              '  key="$key" value="${val.toString().substring(0, val.toString().length > 50 ? 50 : val.toString().length)}..."');
        }
        final token = prefs.getString('token');
        print(
            '=== token directly from prefs: ${token != null ? "FOUND (${token.substring(0, 20)}...)" : "NULL"} ===');

        // Force-set the token on the ApiClient
        if (token != null) {
          ref.read(apiClientProvider).setToken(token);
        }

        final success = await ref
            .read(currentProfileProvider.notifier)
            .uploadPhoto(bytes, pickedFile.name);
        if (success && mounted) {
          final updatedProfile = ref.read(currentProfileProvider).profile;
          setState(() {
            _photoUrl = updatedProfile?.profilePicture ?? '';
            _isUploadingPhoto = false;
          });
          Helpers.showSnackBar(context, 'Photo uploaded successfully 📸');
        } else if (mounted) {
          setState(() {
            _isUploadingPhoto = false;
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
    if (_formKey.currentState!.validate()) {
      if (_photoUrl.isEmpty) {
        Helpers.showSnackBar(
            context, 'Please upload a profile photo to continue',
            isError: true);
        return;
      }

      final List<String> languages = _languagesController.text
          .split(',')
          .map((lang) => lang.trim())
          .where((lang) => lang.isNotEmpty)
          .toList();

      final success =
          await ref.read(currentProfileProvider.notifier).setupProfile({
        'dateOfBirth': _dobController.text.trim(),
        'gender': _selectedGender,
        'country': _countryController.text.trim(),
        'city': _cityController.text.trim(),
        'religion': _religionController.text.trim(),
        'education': _educationController.text.trim(),
        'languagesSpoken': languages,
        'profilePicture': _photoUrl,
      });

      if (success && mounted) {
        await ref
            .read(authProvider.notifier)
            .updateOnboardingProgress('disability');
        if (!mounted) return;
        Navigator.pushNamed(context, RouteNames.onboardingDisability);
      } else if (mounted) {
        final error =
            ref.read(currentProfileProvider).error ?? 'Failed to save profile';
        Helpers.showSnackBar(context, error, isError: true);
      }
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

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(currentProfileProvider);
    final authState = ref.watch(authProvider);
    final String fullName = authState.user?.fullName ?? 'User';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 0, // hide appbar to use inline header
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.p24, vertical: AppSizes.p16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                buildOnboardingHeader(
                  context,
                  1,
                  'Tell us about yourself',
                  'Let’s set up your basic matrimonial profile, $fullName.',
                ),
                const SizedBox(height: AppSizes.p32),

                // Photo Picker Circle
                GestureDetector(
                  onTap: _pickImage,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        height: 120,
                        width: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.inputBackground,
                          border:
                              Border.all(color: AppColors.primary, width: 2),
                          image: _imageBytes != null
                              ? DecorationImage(
                                  image: MemoryImage(_imageBytes!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: _imageBytes == null
                            ? const Icon(Icons.add_a_photo_outlined,
                                color: AppColors.primary, size: 40)
                            : null,
                      ),
                      if (_isUploadingPhoto)
                        Container(
                          height: 120,
                          width: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black.withValues(alpha: 0.4),
                          ),
                          child: const CircularProgressIndicator(
                              color: Colors.white),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.p8),
                const Text(
                  'Upload Profile Photo *',
                  style: TextStyle(
                      fontSize: AppSizes.f12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSizes.p32),

                // Date of Birth Field
                CustomTextField(
                  label: 'Date of Birth *',
                  hint: 'e.g. DD/MM/YYYY',
                  controller: _dobController,
                  prefixIcon: Icons.calendar_today_outlined,
                  keyboardType: TextInputType.number,
                  inputFormatters: [DateInputFormatter()],
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.edit_calendar_rounded,
                        color: AppColors.primary),
                    onPressed: () async {
                      // Parse existing date if valid
                      DateTime initialDate = DateTime(2000, 1, 1);
                      if (_dobController.text.length == 10) {
                        final parts = _dobController.text.split('/');
                        if (parts.length == 3) {
                          final day = int.tryParse(parts[0]);
                          final month = int.tryParse(parts[1]);
                          final year = int.tryParse(parts[2]);
                          if (day != null && month != null && year != null) {
                            initialDate = DateTime(year, month, day);
                          }
                        }
                      }

                      showCupertinoModalPopup(
                        context: context,
                        builder: (BuildContext builderContext) {
                          return Container(
                            height: 250,
                            color: Colors.white,
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    CupertinoButton(
                                      child: const Text('Cancel',
                                          style: TextStyle(color: Colors.red)),
                                      onPressed: () =>
                                          Navigator.of(builderContext).pop(),
                                    ),
                                    CupertinoButton(
                                      child: const Text('Done',
                                          style: TextStyle(
                                              color: AppColors.primary)),
                                      onPressed: () =>
                                          Navigator.of(builderContext).pop(),
                                    ),
                                  ],
                                ),
                                Expanded(
                                  child: CupertinoDatePicker(
                                    mode: CupertinoDatePickerMode.date,
                                    initialDateTime: initialDate,
                                    minimumDate: DateTime(1950),
                                    maximumDate: DateTime.now().subtract(
                                        const Duration(days: 365 * 18)),
                                    onDateTimeChanged: (DateTime newDate) {
                                      final day = newDate.day
                                          .toString()
                                          .padLeft(2, '0');
                                      final month = newDate.month
                                          .toString()
                                          .padLeft(2, '0');
                                      final year = newDate.year.toString();
                                      setState(() {
                                        _dobController.text =
                                            "$day/$month/$year";
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty)
                      return 'Date of Birth is required';
                    return null;
                  },
                ),
                const SizedBox(height: AppSizes.p20),

                // Gender Select Field
                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Gender *',
                        style: TextStyle(
                          fontSize: AppSizes.f14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.p8),
                      Row(
                        children: ['Male', 'Female', 'Other'].map((gender) {
                          final isSelected = _selectedGender == gender;
                          return Padding(
                            padding: const EdgeInsets.only(right: AppSizes.p8),
                            child: ChoiceChip(
                              label: Text(gender),
                              selected: isSelected,
                              onSelected: (selected) {
                                if (selected) {
                                  setState(() {
                                    _selectedGender = gender;
                                  });
                                }
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.p20),

                // Country
                CustomTextField(
                  label: 'Country *',
                  hint: 'e.g. Pakistan',
                  controller: _countryController,
                  prefixIcon: Icons.public_outlined,
                  validator: (value) =>
                      Validators.validateRequired(value, 'Country'),
                ),
                const SizedBox(height: AppSizes.p20),

                // City
                CustomTextField(
                  label: 'City *',
                  hint: 'e.g. Lahore',
                  controller: _cityController,
                  prefixIcon: Icons.location_city_outlined,
                  validator: (value) =>
                      Validators.validateRequired(value, 'City'),
                ),
                const SizedBox(height: AppSizes.p20),

                // Religion
                CustomTextField(
                  label: 'Religion *',
                  hint: 'e.g. Islam',
                  controller: _religionController,
                  prefixIcon: Icons.church_outlined,
                  validator: (value) =>
                      Validators.validateRequired(value, 'Religion'),
                ),
                const SizedBox(height: AppSizes.p20),

                // Education
                CustomTextField(
                  label: 'Education *',
                  hint: 'e.g. Bachelors in Computer Science',
                  controller: _educationController,
                  prefixIcon: Icons.school_outlined,
                  validator: (value) =>
                      Validators.validateRequired(value, 'Education'),
                ),
                const SizedBox(height: AppSizes.p20),

                // Languages
                CustomTextField(
                  label: 'Languages Spoken (comma-separated) *',
                  hint: 'e.g. English, Urdu, Punjabi',
                  controller: _languagesController,
                  prefixIcon: Icons.translate_outlined,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty)
                      return 'Please add at least one language';
                    return null;
                  },
                ),
                const SizedBox(height: AppSizes.p32),

                // Save Button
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
