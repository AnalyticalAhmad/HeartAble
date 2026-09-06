import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/helpers.dart';
import '../../providers/auth_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/custom_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _loginKeyController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _loginKeyController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final success = await ref.read(authProvider.notifier).login(
            loginKey: _loginKeyController.text.trim(),
            password: _passwordController.text,
          );

      if (success && mounted) {
        final authState = ref.read(authProvider);
        if (authState.isOnboardingCompleted) {
          if (authState.user?.verificationStatus == 'Verified') {
            Navigator.pushNamedAndRemoveUntil(
                context, RouteNames.home, (route) => false);
          } else {
            Navigator.pushNamedAndRemoveUntil(
                context, RouteNames.onboardingComplete, (route) => false);
          }
        } else {
          Navigator.pushNamedAndRemoveUntil(
              context,
              RouteNames.routeForOnboardingStep(
                  authState.user?.onboardingStep ?? 'basic'),
              (route) => false);
        }
      } else if (mounted) {
        final error = ref.read(authProvider).errorMessage ?? 'Login failed';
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
      final authState = ref.read(authProvider);
      if (authState.isOnboardingCompleted) {
        if (authState.user?.verificationStatus == 'Verified') {
          Navigator.pushNamedAndRemoveUntil(
              context, RouteNames.home, (route) => false);
        } else {
          Navigator.pushNamedAndRemoveUntil(
              context, RouteNames.onboardingComplete, (route) => false);
        }
      } else {
        Navigator.pushNamedAndRemoveUntil(
            context,
            RouteNames.routeForOnboardingStep(
                authState.user?.onboardingStep ?? 'basic'),
            (route) => false);
      }
    } else if (mounted) {
      final error =
          ref.read(authProvider).errorMessage ?? 'Social sign in failed';
      Helpers.showSnackBar(context, error, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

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
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.p24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: AppSizes.p16),

                // Small Logo Icon inside rounded square (matches Image 4)
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.favorite,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(height: AppSizes.p20),

                // Welcome Header
                const Text(
                  'Welcome to HeartAble',
                  style: TextStyle(
                    fontSize: AppSizes.f24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSizes.p8),
                const Text(
                  'Create an account or sign in to begin',
                  style: TextStyle(
                    fontSize: AppSizes.f14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSizes.p32),

                // Email or Phone number title
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Email or Mobile Number',
                    style: TextStyle(
                      fontSize: AppSizes.f14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.p8),

                // Email / Phone field
                TextFormField(
                  controller: _loginKeyController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: 'e.g. john@email.com or +92312000000',
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    fillColor: AppColors.inputBackground,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.r12),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.r12),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.r12),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email or mobile number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSizes.p16),

                // Password title
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Password',
                    style: TextStyle(
                      fontSize: AppSizes.f14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.p8),

                // Password field
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    hintText: 'Enter your password',
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    fillColor: AppColors.inputBackground,
                    filled: true,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.r12),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.r12),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.r12),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSizes.p24),

                // Login button
                CustomButton(
                  text: 'Login',
                  isLoading: authState.isLoading,
                  icon: Icons.login_rounded,
                  onPressed: _handleLogin,
                ),
                const SizedBox(height: AppSizes.p24),

                // Separator "OR"
                Row(
                  children: [
                    Expanded(child: Divider(color: Colors.grey.shade200)),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSizes.p16),
                      child: Text('OR',
                          style: TextStyle(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500)),
                    ),
                    Expanded(child: Divider(color: Colors.grey.shade200)),
                  ],
                ),
                const SizedBox(height: AppSizes.p24),

                // Continue with Google (outlined white button, matches Image 4)
                OutlinedButton(
                  onPressed: () => _handleSocialLogin('google'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.r12),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.g_mobiledata_rounded,
                          size: 24, color: AppColors.textPrimary),
                      SizedBox(width: 8),
                      Text(
                        'Continue with Google',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: AppSizes.f14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.p16),

                // Continue with Apple (outlined white button, matches Image 4)
                OutlinedButton(
                  onPressed: () => _handleSocialLogin('apple'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.r12),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.apple_rounded,
                          size: 20, color: AppColors.textPrimary),
                      SizedBox(width: 8),
                      Text(
                        'Continue with Apple',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: AppSizes.f14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.p24),

                // Create a new account link (matches Image 4)
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, RouteNames.signup);
                  },
                  child: const Text(
                    'Create a new account',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: AppSizes.f14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.p24),

                // Footer security banner (matches Image 4)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.p16, vertical: AppSizes.p12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2F1), // Light green-teal banner
                    borderRadius: BorderRadius.circular(AppSizes.r12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.lock_outline_rounded,
                          color: Colors.teal, size: 20),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Your information is protected and never shared without your permission.',
                          style: TextStyle(
                            color: Color(0xFF004D40), // Dark green-teal text
                            fontSize: AppSizes.f12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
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
