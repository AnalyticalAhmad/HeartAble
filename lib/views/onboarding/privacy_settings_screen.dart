import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/helpers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/custom_button.dart';

class PrivacySettingsScreen extends ConsumerStatefulWidget {
  const PrivacySettingsScreen({super.key});

  @override
  ConsumerState<PrivacySettingsScreen> createState() =>
      _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends ConsumerState<PrivacySettingsScreen> {
  bool _showEmail = false;
  bool _showPhone = false;
  bool _hideContact = true;

  void _handleComplete() async {
    final success =
        await ref.read(currentProfileProvider.notifier).setupPrivacy(
              showEmail: _showEmail,
              showPhone: _showPhone,
              hideContactDetails: _hideContact,
            );

    if (success && mounted) {
      await ref
          .read(authProvider.notifier)
          .updateOnboardingProgress('complete');
      // Refresh Auth State so it marks onboarding as completed
      await ref.read(authProvider.notifier).checkAuthSession();
      if (!mounted) return;
      // Navigate to the dedicated Profile Complete screen
      Navigator.pushNamedAndRemoveUntil(
          context, RouteNames.onboardingComplete, (route) => false);
    } else if (mounted) {
      final error = ref.read(currentProfileProvider).error ??
          'Failed to save privacy settings';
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
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.p24, vertical: AppSizes.p16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildOnboardingHeader(
                context,
                5,
                'Privacy Settings',
                'Control exactly who can access your contact details.',
              ),
              const SizedBox(height: AppSizes.p32),

              // Privacy Toggles
              SwitchListTile(
                title: const Text('Show Email Address',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle:
                    const Text('Visible directly to your verified matches.'),
                value: _showEmail,
                activeThumbColor: AppColors.primary,
                onChanged: _hideContact
                    ? null
                    : (val) {
                        setState(() {
                          _showEmail = val;
                        });
                      },
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Show Mobile Number',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text(
                    'Allow verified users to call or text you directly.'),
                value: _showPhone,
                activeThumbColor: AppColors.primary,
                onChanged: _hideContact
                    ? null
                    : (val) {
                        setState(() {
                          _showPhone = val;
                        });
                      },
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Hide Contact Details',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text(
                    'Require users to send requests instead of direct contact.'),
                value: _hideContact,
                activeThumbColor: AppColors.primary,
                onChanged: (val) {
                  setState(() {
                    _hideContact = val;
                    if (val) {
                      _showEmail = false;
                      _showPhone = false;
                    }
                  });
                },
              ),
              const Divider(),

              // Fallback Alert
              if (_hideContact) ...[
                const SizedBox(height: AppSizes.p16),
                Container(
                  padding: const EdgeInsets.all(AppSizes.p12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(AppSizes.r12),
                    border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.15)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.mail_outline_rounded,
                          color: AppColors.primary),
                      SizedBox(width: AppSizes.p12),
                      Expanded(
                        child: Text(
                          '👉 Users will see a "Send Request" button instead of direct contact fields.',
                          style: TextStyle(
                            fontSize: AppSizes.f14,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ],

              const Spacer(),

              // Complete Button
              CustomButton(
                text: 'Complete Setup & Connect',
                isLoading: profileState.isLoading,
                onPressed: _handleComplete,
              ),
              const SizedBox(height: AppSizes.p16),
            ],
          ),
        ),
      ),
    );
  }
}
