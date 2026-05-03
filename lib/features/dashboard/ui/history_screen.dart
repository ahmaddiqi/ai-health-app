import 'package:flutter/material.dart';
import 'package:ai_health_app/core/theme/app_theme.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        child: Center(
          child: Text('History', style: AppTextStyles.h1),
        ),
      ),
    );
  }
}
