import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/helpers.dart';
import '../../providers/profile_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/custom_button.dart';

class DisabilityInfoScreen extends ConsumerStatefulWidget {
  const DisabilityInfoScreen({super.key});

  @override
  ConsumerState<DisabilityInfoScreen> createState() => _DisabilityInfoScreenState();
}

class _DisabilityInfoScreenState extends ConsumerState<DisabilityInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final List<String> _categories = [
    'Mobility',
    'Hearing',
    'Vision',
    'Speech',
    'Cognitive',
    'Chronic condition',
    'Other'
  ];
  List<String> _selectedCategories = []; // Load properly below
  String _mobilitySupport = 'No support needed';
  
  bool _isInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      final disabilityState = ref.read(currentProfileProvider).disability;
      if (disabilityState != null && disabilityState.disabilityCategory.isNotEmpty) {
        _selectedCategories = List.from(disabilityState.disabilityCategory);
      } else {
        _selectedCategories = ['Mobility'];
      }
      _isInit = true;
    }
  }

  void _handleContinue() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedCategories.isEmpty) {
        Helpers.showSnackBar(context, 'Please select at least one ability need category', isError: true);
        return;
      }

      final success = await ref.read(currentProfileProvider.notifier).setupDisability(
            categories: _selectedCategories,
            description: _selectedCategories.contains('Mobility') ? 'Mobility support: $_mobilitySupport' : 'General support',
            wheelchair: _mobilitySupport == 'Wheelchair user' || _mobilitySupport == 'Wheelchair',
            independentLiving: true,
            notes: '',
          );

      if (success && mounted) {
        Navigator.pushNamed(context, RouteNames.onboardingPreferences);
      } else if (mounted) {
        final error = ref.read(currentProfileProvider).error ?? 'Failed to save ability info';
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
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildOnboardingHeader(
                  context,
                  2,
                  'Tell us about your ability needs',
                  'This helps us suggest people who truly understand you.',
                ),
                const SizedBox(height: AppSizes.p20),

                // Lock banner (matches mockup Image 6)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16, vertical: AppSizes.p12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFDE7), // Soft gold/yellow
                    borderRadius: BorderRadius.circular(AppSizes.r12),
                    border: Border.all(color: const Color(0xFFFFF59D)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.lock_outline_rounded, color: Color(0xFFF57F17), size: 20),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Only share what you are comfortable sharing. Every field here is optional.',
                          style: TextStyle(
                            color: Color(0xFF5D4037),
                            fontSize: AppSizes.f12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.p24),

                // Chip select heading
                const Text(
                  'Type of ability need (select all that apply) *',
                  style: TextStyle(
                    fontSize: AppSizes.f14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSizes.p12),

                // Category Chips (matches Image 6)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _categories.map((cat) {
                    final isSelected = _selectedCategories.contains(cat);
                    return ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: Colors.grey.shade50,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.r24),
                        side: BorderSide(
                          color: isSelected ? AppColors.primary : Colors.grey.shade200,
                        ),
                      ),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedCategories.add(cat);
                          } else {
                            _selectedCategories.remove(cat);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSizes.p24),

                // Mobility support dropdown (if Mobility is selected, matches Image 6)
                if (_selectedCategories.contains('Mobility')) ...[
                  const Text(
                    'Mobility support *',
                    style: TextStyle(
                      fontSize: AppSizes.f14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSizes.p8),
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
                        value: _mobilitySupport,
                        isExpanded: true,
                        items: const [
                          DropdownMenuItem(value: 'No support needed', child: Text('No support needed')),
                          DropdownMenuItem(value: 'Wheelchair user', child: Text('Wheelchair user')),
                          DropdownMenuItem(value: 'Crutches', child: Text('Crutches')),
                          DropdownMenuItem(value: 'Walker', child: Text('Walker')),
                          DropdownMenuItem(value: 'Other support', child: Text('Other support')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _mobilitySupport = val;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.p32),
                ],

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
