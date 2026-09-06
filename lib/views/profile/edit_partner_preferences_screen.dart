import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/helpers.dart';
import '../../providers/profile_provider.dart';
import '../../widgets/custom_button.dart';

class EditPartnerPreferencesScreen extends ConsumerStatefulWidget {
  const EditPartnerPreferencesScreen({super.key});

  @override
  ConsumerState<EditPartnerPreferencesScreen> createState() =>
      _EditPartnerPreferencesScreenState();
}

class _EditPartnerPreferencesScreenState
    extends ConsumerState<EditPartnerPreferencesScreen> {
  final _formKey = GlobalKey<FormState>();

  int _minAge = 26;
  int _maxAge = 34;
  String _location = 'Same country';
  String _education = 'Graduate or above';
  String _religion = 'Same religion';
  String _abilityAcceptance = 'Accept all';

  bool _isInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      final prefsState = ref.read(currentProfileProvider).preferences;
      if (prefsState != null) {
        _minAge = prefsState.minAge > 0 ? prefsState.minAge : 26;
        _maxAge = prefsState.maxAge > 0 ? prefsState.maxAge : 34;
        _location = prefsState.preferredCountry.isNotEmpty
            ? prefsState.preferredCountry
            : 'Same country';
        _education = prefsState.educationPreference.isNotEmpty
            ? prefsState.educationPreference
            : 'Graduate or above';
        _religion = prefsState.religionPreference.isNotEmpty
            ? prefsState.religionPreference
            : 'Same religion';
        _abilityAcceptance = (prefsState.disabilityPreference.isNotEmpty)
            ? prefsState.disabilityPreference.first
            : 'Accept all';
      }
      _isInit = true;
    }
  }

  void _handleContinue() async {
    if (_formKey.currentState!.validate()) {
      final success =
          await ref.read(currentProfileProvider.notifier).setupPreferences(
                minAge: _minAge,
                maxAge: _maxAge,
                country: _location,
                city: 'Any',
                religion: _religion,
                maritalStatus: 'Any',
                preferredDisabilities: [_abilityAcceptance],
                education: _education,
                qualities: 'Ability acceptance: $_abilityAcceptance',
              );

      if (success && mounted) {
        Helpers.showSnackBar(
            context, 'Partner preferences updated successfully!');
        Navigator.pop(context);
      } else if (mounted) {
        final error = ref.read(currentProfileProvider).error ??
            'Failed to save preferences';
        Helpers.showSnackBar(context, error, isError: true);
      }
    }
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
              items: items
                  .map((item) =>
                      DropdownMenuItem(value: item, child: Text(item)))
                  .toList(),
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
        title: const Text('Edit Partner Preferences',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.p24, vertical: AppSizes.p16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSizes.p20),

                // Preferred Age Range with dropdown selectors (matches Image 8)
                const Text(
                  'Preferred age range *',
                  style: TextStyle(
                    fontSize: AppSizes.f14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // Min Age selector
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppSizes.r12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: _minAge,
                            items: List.generate(53, (index) => index + 18)
                                .map((age) {
                              return DropdownMenuItem(
                                  value: age, child: Text('$age'));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _minAge = val;
                                  if (_minAge > _maxAge) _maxAge = _minAge;
                                });
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('to',
                          style: TextStyle(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.bold)),
                    ),
                    // Max Age selector
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppSizes.r12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: _maxAge,
                            items: List.generate(53, (index) => index + 18)
                                .map((age) {
                              return DropdownMenuItem(
                                  value: age, child: Text('$age'));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _maxAge = val;
                                  if (_maxAge < _minAge) _minAge = _maxAge;
                                });
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.p20),

                // Location dropdown
                _buildDropdownField(
                  label: 'Location *',
                  value: _location,
                  items: const ['Same country', 'Any country', 'Same city'],
                  onChanged: (val) {
                    if (val != null) setState(() => _location = val);
                  },
                ),
                const SizedBox(height: AppSizes.p20),

                // Education dropdown
                _buildDropdownField(
                  label: 'Education *',
                  value: _education,
                  items: const [
                    'Graduate or above',
                    'High School',
                    'Postgraduate',
                    'Any education'
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _education = val);
                  },
                ),
                const SizedBox(height: AppSizes.p20),

                // Religion/Sect dropdown
                _buildDropdownField(
                  label: 'Religion / Sect *',
                  value: _religion,
                  items: const ['Same religion', 'Any religion', 'Same sect'],
                  onChanged: (val) {
                    if (val != null) setState(() => _religion = val);
                  },
                ),
                const SizedBox(height: AppSizes.p20),

                // Ability Acceptance Preference dropdown
                _buildDropdownField(
                  label: 'Ability acceptance *',
                  value: _abilityAcceptance,
                  items: const [
                    'Accept all',
                    'Any disability',
                    'Matches my ability type',
                    'Specific disabilities only'
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _abilityAcceptance = val);
                  },
                ),
                const SizedBox(height: AppSizes.p32),

                // Save & Continue Button
                CustomButton(
                  text: 'Save Changes',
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
