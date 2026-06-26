import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../routes/route_names.dart';
import '../../widgets/custom_button.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.p24, vertical: AppSizes.p32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                
                // Pulsing Logo
                ScaleTransition(
                  scale: _pulseAnimation,
                  child: Container(
                    padding: const EdgeInsets.all(AppSizes.p24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(AppSizes.r24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 15,
                          spreadRadius: 2,
                          offset: const Offset(0, 8),
                        )
                      ],
                    ),
                    child: const Icon(
                      Icons.favorite_rounded,
                      color: AppColors.primary,
                      size: 64,
                    ),
                  ),
                ),
                
                const SizedBox(height: AppSizes.p24),
                
                // App Title
                const Text(
                  'HeartAble ❤️',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
                
                const SizedBox(height: AppSizes.p8),
                
                // Slogan
                const Text(
                  'Where ability meets love',
                  style: TextStyle(
                    fontSize: AppSizes.f16,
                    fontStyle: FontStyle.italic,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                
                const SizedBox(height: AppSizes.p32),
                
                // Emotion Tagline
                const Text(
                  'Meaningful matches, with dignity and care.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppSizes.f18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xE6FFFFFF),
                    height: 1.4,
                  ),
                ),
                
                const Spacer(),
                
                // Action Buttons
                CustomButton(
                  text: "Let's get started",
                  isGradient: false,
                  onPressed: () {
                    Navigator.pushNamed(context, RouteNames.onboardingIntro);
                  },
                ),
                
                const SizedBox(height: AppSizes.p16),
                
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, RouteNames.login);
                  },
                  child: const Text(
                    'I already have an account',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: AppSizes.f14,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.p16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
