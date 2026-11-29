import 'package:app/presentation/theme/app_typography.dart';
import 'package:flutter/material.dart';

class SectionLabel extends StatelessWidget {
  final String text;

  const SectionLabel({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(text, style: AppTypography.labelStrong);
  }
}
