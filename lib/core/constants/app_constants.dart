class AppConstants {
  AppConstants._();

  static const double defaultDailysugarLimitGram = 50.0;
  static const double sugarCautionThreshold = 0.8;

  static const String anthropicBaseUrl = 'https://api.anthropic.com';
  static const String anthropicDefaultModel = 'claude-haiku-4-5-20251001';
  static const String anthropicVersion = '2023-06-01';

  static const String openAiBaseUrl = 'https://api.openai.com';
  static const String openAiDefaultModel = 'gpt-4o-mini';

  static const String hiveBoxLlmConfig = 'llm_config';
  static const String hiveBoxUserProfile = 'user_profile';
  static const String hiveBoxFaceAnalysis = 'face_analysis';
  static const String hiveBoxFoodLog = 'food_log';
  static const String hiveBoxCache = 'llm_cache';

  static const String routeOnboarding = '/onboarding';
  static const String routeDashboard = '/';
  static const String routeFaceAnalysis = '/face-analysis';
  static const String routeFaceResult = '/face-result';
  static const String routeFoodTracker = '/food-tracker';
  static const String routeFoodResult = '/food-result';
  static const String routeHistory = '/history';
  static const String routeProfile = '/profile';
}
