import 'package:flutter/material.dart';
import 'package:ai_health_app/core/theme/app_theme.dart';

class FaceAnalysisScreen extends StatelessWidget {
  const FaceAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        child: Center(
          child: Text('Face Analysis', style: AppTextStyles.h1),
        ),
      ),
    );
  }
}
