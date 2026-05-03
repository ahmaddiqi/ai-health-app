import 'package:flutter/material.dart';
import 'package:ai_health_app/core/theme/app_theme.dart';

class FoodResultScreen extends StatelessWidget {
  final String entryId;
  const FoodResultScreen({super.key, required this.entryId});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        child: Center(
          child: Text('Food Result', style: AppTextStyles.h1),
        ),
      ),
    );
  }
}
