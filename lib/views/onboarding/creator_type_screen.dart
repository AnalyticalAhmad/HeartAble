import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../routes/route_names.dart';
import '../../widgets/custom_button.dart';

class CreatorTypeScreen extends StatefulWidget {
  const CreatorTypeScreen({super.key});

  @override
  State<CreatorTypeScreen> createState() => _CreatorTypeScreenState();
}

class _CreatorTypeScreenState extends State<CreatorTypeScreen> {
  String _selectedOption = 'own'; // default option

  final List<Map<String, String>> _options = [
    {
      'id': 'own',
      'title': 'I am creating my own profile',
      'subtitle': "You'll fill in and control your own details.",
      'icon': '0',
    },
    {
      'id': 'parent',
      'title': 'Parent / Guardian',
      'subtitle': 'Creating a profile for your child.',
      'icon': '1',
    },
    {
      'id': 'sibling',
      'title': 'Sibling / Family member',
      'subtitle': 'Helping a brother or sister.',
      'icon': '2',
    },
    {
      'id': 'helper',
      'title': 'Marriage bureau / verified helper',
      'subtitle': 'A registered, verified helper.',
      'icon': '3',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacementNamed(context, RouteNames.splash);
            }
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.p24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSizes.p16),
              const Text(
                'Who is creating this profile?',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSizes.p8),
              const Text(
                'This helps us tailor the experience. You can change it later.',
                style: TextStyle(
                  fontSize: AppSizes.f14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSizes.p32),

              // Options list
              Expanded(
                child: ListView.builder(
                  itemCount: _options.length,
                  itemBuilder: (context, index) {
                    final opt = _options[index];
                    final isSelected = _selectedOption == opt['id'];
                    IconData leadIcon = Icons.person_outline_rounded;
                    if (opt['id'] == 'parent') {
                      leadIcon = Icons.supervisor_account_outlined;
                    } else if (opt['id'] == 'sibling') {
                      leadIcon = Icons.favorite_border_rounded;
                    } else if (opt['id'] == 'helper') {
                      leadIcon = Icons.verified_user_outlined;
                    }

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedOption = opt['id']!;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: AppSizes.p16),
                        padding: const EdgeInsets.all(AppSizes.p16),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.pink.shade50.withValues(alpha: 0.3) : Colors.white,
                          borderRadius: BorderRadius.circular(AppSizes.r16),
                          border: Border.all(
                            color: isSelected ? AppColors.primary : Colors.grey.shade200,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(AppSizes.p8),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : Colors.grey.shade100,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                leadIcon,
                                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: AppSizes.p16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    opt['title']!,
                                    style: TextStyle(
                                      fontSize: AppSizes.f16,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected ? AppColors.primary : AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    opt['subtitle']!,
                                    style: const TextStyle(
                                      fontSize: AppSizes.f12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              height: 20,
                              width: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected ? AppColors.primary : Colors.grey.shade300,
                                  width: 2,
                                ),
                              ),
                              child: isSelected
                                  ? Center(
                                      child: Container(
                                        height: 10,
                                        width: 10,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Continue Button
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSizes.p16),
                child: CustomButton(
                  text: 'Continue',
                  onPressed: () {
                    // Navigate to basic profile details screen
                    Navigator.pushNamed(context, RouteNames.onboardingBasic);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
