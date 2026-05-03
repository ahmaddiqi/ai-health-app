import 'package:flutter/material.dart';
import 'package:ai_health_app/core/theme/app_theme.dart';

class FoodTrackerScreen extends StatelessWidget {
  const FoodTrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        child: Center(
          child: Text('Food Tracker', style: AppTextStyles.h1),
        ),
      ),
    );
  }
}
