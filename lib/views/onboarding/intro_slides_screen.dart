import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../routes/route_names.dart';

class IntroSlidesScreen extends StatefulWidget {
  const IntroSlidesScreen({super.key});

  @override
  State<IntroSlidesScreen> createState() => _IntroSlidesScreenState();
}

class _IntroSlidesScreenState extends State<IntroSlidesScreen> {
  final PageController _pageController = PageController();
  int _currentPageIndex = 0;

  final List<Map<String, String>> _slidesData = [
    {
      'tag': 'WELCOME',
      'title': 'Find a Match Who Understands You',
      'body':
          'A safe and respectful space for serious marriage connections — built around who you are.',
      'type': 'welcome',
    },
    {
      'tag': 'PRIVACY',
      'title': 'Your Privacy Comes First',
      'body':
          'You control exactly what you share, who can see your photos, and who can contact you.',
      'type': 'privacy',
    },
  ];

  void _onPageChanged(int index) {
    setState(() {
      _currentPageIndex = index;
    });
  }

  void _handleNext() {
    if (_currentPageIndex < _slidesData.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _navigateToAuth();
    }
  }

  void _navigateToAuth() {
    Navigator.pushNamedAndRemoveUntil(
        context, RouteNames.signup, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top action bar
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.p24, vertical: AppSizes.p8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _navigateToAuth,
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: AppSizes.f14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Page Slider
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slidesData.length,
                onPageChanged: _onPageChanged,
                itemBuilder: (context, index) {
                  final slide = _slidesData[index];
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final isCompactHeight = constraints.maxHeight < 520;
                      final illustrationHeight = isCompactHeight
                          ? (constraints.maxHeight * 0.5).clamp(180.0, 260.0)
                          : 260.0;
                      final illustrationGap =
                          isCompactHeight ? AppSizes.p24 : AppSizes.p40;

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.p24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Illustration Area
                            Center(
                              child: Container(
                                height: illustrationHeight,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: slide['type'] == 'welcome'
                                        ? [
                                            const Color(0xFFFFCC80),
                                            AppColors.primary
                                          ]
                                        : [
                                            const Color(0xFF80CBC4),
                                            Colors.teal.shade700
                                          ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius:
                                      BorderRadius.circular(AppSizes.r24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.1),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Positioned(
                                      top: -50,
                                      left: -50,
                                      child: Container(
                                        height: 150,
                                        width: 150,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white
                                              .withValues(alpha: 0.1),
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      slide['type'] == 'welcome'
                                          ? Icons.favorite_rounded
                                          : Icons.verified_user_rounded,
                                      color: Colors.white,
                                      size: 100,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: illustrationGap),

                            // Tag
                            Text(
                              slide['tag']!,
                              style: TextStyle(
                                color: slide['type'] == 'welcome'
                                    ? AppColors.primary
                                    : Colors.teal.shade700,
                                fontSize: AppSizes.f12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: AppSizes.p8),

                            // Title
                            Text(
                              slide['title']!,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: AppSizes.p16),

                            // Description
                            Text(
                              slide['body']!,
                              style: const TextStyle(
                                fontSize: AppSizes.f16,
                                color: AppColors.textSecondary,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // Bottom Navigation Indicators & Next Button
            Padding(
              padding: const EdgeInsets.all(AppSizes.p24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Indicators
                  Row(
                    children: List.generate(_slidesData.length, (index) {
                      final isActive = index == _currentPageIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 6),
                        height: 6,
                        width: isActive ? 20 : 6,
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColors.primary
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),

                  // Next Button
                  ElevatedButton(
                    onPressed: _handleNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: Size.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.r24),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Next',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: AppSizes.f14),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_forward_rounded, size: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
