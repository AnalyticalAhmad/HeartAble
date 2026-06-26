import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_sizes.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isGradient;
  final IconData? icon;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isGradient = true,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final ButtonStyle baseStyle = ElevatedButton.styleFrom(
      backgroundColor: isGradient ? Colors.transparent : Colors.white,
      foregroundColor: isGradient ? Colors.white : AppColors.primary,
      elevation: 0,
      shadowColor: Colors.transparent,
      minimumSize: const Size(double.infinity, AppSizes.buttonHeight),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.rFull),
        side: isGradient ? BorderSide.none : const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );

    Widget content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null && !isLoading) ...[
          Icon(icon, size: AppSizes.iconMedium),
          const SizedBox(width: AppSizes.p8),
        ],
        isLoading
            ? SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: isGradient ? Colors.white : AppColors.primary,
                ),
              )
            : Text(text),
      ],
    );

    if (isGradient && onPressed != null) {
      return Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(AppSizes.rFull),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: ElevatedButton(
          style: baseStyle,
          onPressed: isLoading ? null : onPressed,
          child: content,
        ),
      );
    }

    return ElevatedButton(
      style: baseStyle,
      onPressed: (isLoading || onPressed == null) ? null : onPressed,
      child: content,
    );
  }
}
