import 'package:flutter/material.dart';
import 'package:ai_health_app/core/theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        child: Center(
          child: Text('Profile', style: AppTextStyles.h1),
        ),
      ),
    );
  }
}
