import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/helpers.dart';
import '../../providers/profile_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class LifestylePersonalityScreen extends ConsumerStatefulWidget {
  const LifestylePersonalityScreen({super.key});

  @override
  ConsumerState<LifestylePersonalityScreen> createState() => _LifestylePersonalityScreenState();
}

class _LifestylePersonalityScreenState extends ConsumerState<LifestylePersonalityScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _interestsController;

  String _foodPreference = 'Halal';
  String _smoking = 'Non-smoker';
  String _familyValues = 'Moderate';
  String _religiousPreference = 'Moderately religious';

  final List<String> _personalityTags = ['Introvert', 'Extrovert', 'Empathic', 'Creative', 'Organized', 'Spontaneous'];
  List<String> _selectedTags = []; // load below

  bool _isInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      final profile = ref.read(currentProfileProvider).profile;
      _interestsController = TextEditingController(text: profile?.interests ?? '');
      if (profile?.foodPreference.isNotEmpty == true) _foodPreference = profile!.foodPreference;
      if (profile?.smoking.isNotEmpty == true) _smoking = profile!.smoking;
      if (profile?.familyValues.isNotEmpty == true) _familyValues = profile!.familyValues;
      if (profile?.religiousPreference.isNotEmpty == true) _religiousPreference = profile!.religiousPreference;
      if (profile?.personalityTags != null && profile!.personalityTags.isNotEmpty) {
        _selectedTags = List<String>.from(profile.personalityTags);
      } else {
        _selectedTags = ['Empathic', 'Creative'];
      }
      _isInit = true;
    }
  }

  @override
  void dispose() {
    _interestsController.dispose();
    super.dispose();
  }

  void _handleContinue() async {
    if (_formKey.currentState!.validate()) {
      // Setup profile fields under currentProfileProvider
      final success = await ref.read(currentProfileProvider.notifier).setupProfile({
        'familyValues': _familyValues,
        'interests': _interestsController.text.trim(),
        'foodPreference': _foodPreference,
        'smoking': _smoking,
        'religiousPreference': _religiousPreference,
        'personalityTags': _selectedTags,
      });

      if (success && mounted) {
        Helpers.showSnackBar(context, 'Lifestyle & personality updated successfully!');
        Navigator.pop(context);
      } else if (mounted) {
        final error = ref.read(currentProfileProvider).error ?? 'Failed to save lifestyle details';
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

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: AppSizes.f14,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppSizes.r12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
              onChanged: onChanged,
            ),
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
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.p24, vertical: AppSizes.p16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Lifestyle & personality',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: AppSizes.p8),
                const Text(
                  'Show your future partner who you really are.',
                  style: TextStyle(
                    fontSize: AppSizes.f14,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: AppSizes.p24),

                // Interests & Hobbies
                CustomTextField(
                  label: 'Interests & hobbies *',
                  hint: 'e.g. poetry, baking, cricket',
                  controller: _interestsController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please add some interests';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSizes.p20),

                // Food Preference & Smoking Row
                Row(
                  children: [
                    Expanded(
                      child: _buildDropdownField(
                        label: 'Food preference *',
                        value: _foodPreference,
                        items: const ['Halal', 'Vegetarian', 'Vegan', 'Any'],
                        onChanged: (val) {
                          if (val != null) setState(() => _foodPreference = val);
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildDropdownField(
                        label: 'Smoking *',
                        value: _smoking,
                        items: const ['Non-smoker', 'Smoker', 'Occasional'],
                        onChanged: (val) {
                          if (val != null) setState(() => _smoking = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.p20),

                // Family values dropdown
                _buildDropdownField(
                  label: 'Family values *',
                  value: _familyValues,
                  items: const ['Moderate', 'Conservative', 'Liberal'],
                  onChanged: (val) {
                    if (val != null) setState(() => _familyValues = val);
                  },
                ),
                const SizedBox(height: AppSizes.p20),

                // Religious preference dropdown
                _buildDropdownField(
                  label: 'Religious preference *',
                  value: _religiousPreference,
                  items: const ['Moderately religious', 'Very religious', 'Non-religious'],
                  onChanged: (val) {
                    if (val != null) setState(() => _religiousPreference = val);
                  },
                ),
                const SizedBox(height: AppSizes.p24),

                // Personality tags
                const Text(
                  'Personality tags *',
                  style: TextStyle(
                    fontSize: AppSizes.f14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSizes.p12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _personalityTags.map((tag) {
                    final isSelected = _selectedTags.contains(tag);
                    return FilterChip(
                      label: Text(tag),
                      selected: isSelected,
                      selectedColor: AppColors.primary.withValues(alpha: 0.2),
                      checkmarkColor: AppColors.primary,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedTags.add(tag);
                          } else {
                            _selectedTags.remove(tag);
                          }
                        });
                      },
                    );
                  }).toList(),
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
      ),
    );
  }
}
