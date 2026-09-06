import 'package:flutter/material.dart';

void showCircularProfilePhotoPreview(BuildContext context, String imageUrl) {
  showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close profile photo',
    barrierColor: const Color(0xFF202325),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (dialogContext, _, __) {
      final screenWidth = MediaQuery.sizeOf(dialogContext).width;
      final diameter = (screenWidth * 0.52).clamp(180.0, 240.0);

      return Material(
        color: const Color(0xFF202325),
        child: InkWell(
          onTap: () => Navigator.of(dialogContext).pop(),
          child: SafeArea(
            child: Align(
              alignment: Alignment.center,
              child: Semantics(
                image: true,
                label: 'Profile photo',
                child: SizedBox.square(
                  dimension: diameter,
                  child: ClipOval(
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.white12,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.person,
                          color: Colors.white70,
                          size: 64,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (_, animation, __, child) => FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.94, end: 1).animate(animation),
        child: child,
      ),
    ),
  );
}
