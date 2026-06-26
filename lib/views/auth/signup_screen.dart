import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/helpers.dart';
import '../../providers/auth_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String _completePhoneNumber = '';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleSignup() async {
    if (_formKey.currentState!.validate()) {
      final success = await ref.read(authProvider.notifier).register(
            fullName: _nameController.text.trim(),
            email: _emailController.text.trim(),
            mobileNumber: _completePhoneNumber.isNotEmpty ? _completePhoneNumber : _phoneController.text.trim(),
            password: _passwordController.text,
          );

      if (success && mounted) {
        Navigator.pushNamedAndRemoveUntil(context, RouteNames.onboardingBasic, (route) => false);
      } else if (mounted) {
        final error = ref.read(authProvider).errorMessage ?? 'Registration failed';
        Helpers.showSnackBar(context, error, isError: true);
      }
    }
  }

  void _handleSocialLogin(String provider) async {
    final success = await ref.read(authProvider.notifier).socialLogin(
          provider,
          idToken: 'mock_social_token_123',
          email: '${provider}_user@heartable.com',
          fullName: '${provider.toUpperCase()} User',
        );

    if (success && mounted) {
      Navigator.pushNamedAndRemoveUntil(context, RouteNames.onboardingBasic, (route) => false);
    } else if (mounted) {
      final error = ref.read(authProvider).errorMessage ?? 'Social sign in failed';
      Helpers.showSnackBar(context, error, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.p24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Join HeartAble ❤️',
                  style: TextStyle(
                    fontSize: AppSizes.f24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSizes.p8),
                const Text(
                  'Create an account to start your journey.',
                  style: TextStyle(
                    fontSize: AppSizes.f14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSizes.p24),
                
                // Name
                CustomTextField(
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  controller: _nameController,
                  prefixIcon: Icons.badge_outlined,
                  validator: (value) => Validators.validateRequired(value, 'Full name'),
                ),
                const SizedBox(height: AppSizes.p16),
                
                // Email
                CustomTextField(
                  label: 'Email Address',
                  hint: 'Enter your email address',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  validator: Validators.validateEmail,
                ),
                const SizedBox(height: AppSizes.p16),
                
                // Mobile
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Mobile Number',
                      style: TextStyle(
                        fontSize: AppSizes.f14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSizes.p8),
                    IntlPhoneField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        hintText: 'Enter your mobile number',
                        prefixIcon: Icon(Icons.phone_android_outlined, color: AppColors.textSecondary),
                      ),
                      initialCountryCode: 'US',
                      onChanged: (phone) {
                        _completePhoneNumber = phone.completeNumber;
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.p16),
                
                // Password
                CustomTextField(
                  label: 'Password',
                  hint: 'Create a password',
                  controller: _passwordController,
                  isPassword: true,
                  prefixIcon: Icons.lock_outline,
                  validator: Validators.validatePassword,
                ),
                const SizedBox(height: AppSizes.p16),
                
                // Confirm Password
                CustomTextField(
                  label: 'Confirm Password',
                  hint: 'Re-enter password',
                  controller: _confirmPasswordController,
                  isPassword: true,
                  prefixIcon: Icons.lock_clock_outlined,
                  validator: (value) => Validators.validateConfirmPassword(value, _passwordController.text),
                ),
                const SizedBox(height: AppSizes.p24),
                
                // Create Account Button
                CustomButton(
                  text: 'Create Account',
                  isLoading: authState.isLoading,
                  onPressed: _handleSignup,
                ),
                const SizedBox(height: AppSizes.p24),
                
                // Social Options
                Row(
                  children: [
                    Expanded(child: Divider(color: Colors.grey.shade300)),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSizes.p16),
                      child: Text('OR', style: TextStyle(color: AppColors.textSecondary)),
                    ),
                    Expanded(child: Divider(color: Colors.grey.shade300)),
                  ],
                ),
                const SizedBox(height: AppSizes.p24),
                
                CustomButton(
                  text: 'Continue with Google',
                  isGradient: false,
                  icon: Icons.g_mobiledata_rounded,
                  onPressed: () => _handleSocialLogin('google'),
                ),
                const SizedBox(height: AppSizes.p16),
                
                CustomButton(
                  text: 'Continue with Apple',
                  isGradient: false,
                  icon: Icons.apple_rounded,
                  onPressed: () => _handleSocialLogin('apple'),
                ),
                const SizedBox(height: AppSizes.p32),
                
                // Redirect Login
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Already have an account? ', style: TextStyle(color: AppColors.textSecondary)),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacementNamed(context, RouteNames.login);
                      },
                      child: const Text(
                        'Sign In',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.p24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
