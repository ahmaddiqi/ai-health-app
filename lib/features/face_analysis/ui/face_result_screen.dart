import 'package:flutter/material.dart';
import 'package:ai_health_app/core/theme/app_theme.dart';

class FaceResultScreen extends StatelessWidget {
  final String resultId;
  const FaceResultScreen({super.key, required this.resultId});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        child: Center(
          child: Text('Face Result', style: AppTextStyles.h1),
        ),
      ),
    );
  }
}
