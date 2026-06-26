import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../routes/route_names.dart';
import '../../widgets/custom_button.dart';
import '../../providers/auth_provider.dart';
import '../../core/utils/helpers.dart';

class ProfileCompleteScreen extends ConsumerWidget {
  const ProfileCompleteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.p32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              
              // Waiting Icon
              Container(
                height: 120,
                width: 120,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary,
                      blurRadius: 15,
                      spreadRadius: 1,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.hourglass_empty_rounded,
                  color: Colors.white,
                  size: 64,
                ),
              ),
              const SizedBox(height: AppSizes.p40),
              
              // Completion Text
              const Text(
                'Waiting for Approval',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: AppSizes.p16),
              
              const Text(
                'Your profile setup is complete! Please wait for our admin team to review and approve your profile. This usually takes 24-48 hours.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppSizes.f16,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              
              const Spacer(),
              
              // Refresh Button
              CustomButton(
                text: 'Refresh Status',
                isLoading: authState.isLoading,
                onPressed: () async {
                  await ref.read(authProvider.notifier).checkAuthSession();
                  final updatedState = ref.read(authProvider);
                  
                  if (updatedState.user?.verificationStatus == 'Verified') {
                    if (context.mounted) {
                      Navigator.pushNamedAndRemoveUntil(context, RouteNames.home, (route) => false);
                    }
                  } else {
                    if (context.mounted) {
                      Helpers.showSnackBar(context, 'Your profile is still pending approval. Please check back later.');
                    }
                  }
                },
              ),
              const SizedBox(height: AppSizes.p16),
              TextButton(
                onPressed: () async {
                  await ref.read(authProvider.notifier).logout();
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(context, RouteNames.splash, (route) => false);
                  }
                },
                child: const Text(
                  'Log out',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.p24),
            ],
          ),
        ),
      ),
    );
  }
}
