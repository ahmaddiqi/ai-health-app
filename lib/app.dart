import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:ai_health_app/core/constants/app_constants.dart';
import 'package:ai_health_app/core/theme/app_theme.dart';

// Placeholder screens — will be replaced by feature agents
import 'package:ai_health_app/features/onboarding/ui/onboarding_screen.dart';
import 'package:ai_health_app/features/dashboard/ui/dashboard_screen.dart';
import 'package:ai_health_app/features/face_analysis/ui/face_analysis_screen.dart';
import 'package:ai_health_app/features/face_analysis/ui/face_result_screen.dart';
import 'package:ai_health_app/features/food_tracker/ui/food_tracker_screen.dart';
import 'package:ai_health_app/features/food_tracker/ui/food_result_screen.dart';
import 'package:ai_health_app/features/dashboard/ui/history_screen.dart';
import 'package:ai_health_app/features/dashboard/ui/profile_screen.dart';

final _router = GoRouter(
  initialLocation: AppConstants.routeDashboard,
  redirect: (context, state) async {
    const storage = FlutterSecureStorage();
    final hasConfig = await storage.containsKey(key: 'llm_config_v1');
    if (!hasConfig && state.matchedLocation != AppConstants.routeOnboarding) {
      return AppConstants.routeOnboarding;
    }
    return null;
  },
  routes: [
    GoRoute(
      path: AppConstants.routeOnboarding,
      builder: (_, __) => const OnboardingScreen(),
    ),
    GoRoute(
      path: AppConstants.routeDashboard,
      builder: (_, __) => const DashboardScreen(),
    ),
    GoRoute(
      path: AppConstants.routeFaceAnalysis,
      builder: (_, __) => const FaceAnalysisScreen(),
    ),
    GoRoute(
      path: AppConstants.routeFaceResult,
      builder: (_, state) => FaceResultScreen(
        resultId: state.extra as String? ?? '',
      ),
    ),
    GoRoute(
      path: AppConstants.routeFoodTracker,
      builder: (_, __) => const FoodTrackerScreen(),
    ),
    GoRoute(
      path: AppConstants.routeFoodResult,
      builder: (_, state) => FoodResultScreen(
        entryId: state.extra as String? ?? '',
      ),
    ),
    GoRoute(
      path: AppConstants.routeHistory,
      builder: (_, __) => const HistoryScreen(),
    ),
    GoRoute(
      path: AppConstants.routeProfile,
      builder: (_, __) => const ProfileScreen(),
    ),
  ],
);

class GulaSmart extends ConsumerWidget {
  const GulaSmart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'GulaSmart',
      theme: AppTheme.light,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
