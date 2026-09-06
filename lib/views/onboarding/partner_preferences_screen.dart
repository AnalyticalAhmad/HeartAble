import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/helpers.dart';
import '../../providers/profile_provider.dart';
import '../../providers/auth_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/custom_button.dart';

class PartnerPreferencesScreen extends ConsumerStatefulWidget {
  const PartnerPreferencesScreen({super.key});

  @override
  ConsumerState<PartnerPreferencesScreen> createState() =>
      _PartnerPreferencesScreenState();
}

class _PartnerPreferencesScreenState
    extends ConsumerState<PartnerPreferencesScreen> {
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
        await ref
            .read(authProvider.notifier)
            .updateOnboardingProgress('photos');
        if (!mounted) return;
        Navigator.pushNamed(context, RouteNames.onboardingPhotos);
      } else if (mounted) {
        final error = ref.read(currentProfileProvider).error ??
            'Failed to save preferences';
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
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 0,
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
                buildOnboardingHeader(
                  context,
                  3,
                  'Your partner preferences',
                  'Tell us what matters most. Nothing here is a hard filter unless you choose.',
                ),
                const SizedBox(height: AppSizes.p24),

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
