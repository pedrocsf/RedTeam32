import 'package:app/presentation/theme/app_colors.dart';
import 'package:app/presentation/theme/app_spacing.dart';
import 'package:app/presentation/theme/app_typography.dart';
import 'package:flutter/material.dart';

class AppOutlinedButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const AppOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.buttonHeight),
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.text,
            side: const BorderSide(color: AppColors.outline),
            textStyle: AppTypography.label,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.mediumGap,
              vertical: AppSpacing.smallGap,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radius),
            ),
          ),
          child: Text(label, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
