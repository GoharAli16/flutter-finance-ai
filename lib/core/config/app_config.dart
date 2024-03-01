class AppConfig {
  static const String appName = 'Finance AI Manager';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';
  
  // API Configuration
  static const String baseUrl = 'https://api.finance-ai.com/v1';
  static const String aiApiUrl = 'https://ai.finance-ai.com/v1';
  
  // AI Model Configuration
  static const String expenseClassificationModel = 'expense_classifier_v2.tflite';
  static const String budgetOptimizationModel = 'budget_optimizer_v1.tflite';
  static const String fraudDetectionModel = 'fraud_detector_v1.tflite';
  
  // Feature Flags
  static const bool enableAIFeatures = true;
  static const bool enableBiometricAuth = true;
  static const bool enableDarkMode = true;
  static const bool enableNotifications = true;
  static const bool enableOfflineMode = true;
  
  // Database Configuration
  static const String databaseName = 'finance_ai.db';
  static const int databaseVersion = 1;
  
  // Notification Configuration
  static const String notificationChannelId = 'finance_ai_notifications';
  static const String notificationChannelName = 'Finance AI Notifications';
  static const String notificationChannelDescription = 'Notifications for financial insights and alerts';
  
  // Security Configuration
  static const int maxLoginAttempts = 5;
  static const int sessionTimeoutMinutes = 30;
  static const int biometricTimeoutMinutes = 10;
  
  // AI Configuration
  static const int maxExpenseCategories = 20;
  static const int maxBudgetCategories = 15;
  static const double confidenceThreshold = 0.7;
  static const int maxHistoricalDataDays = 365;
  
  // UI Configuration
  static const double defaultPadding = 16.0;
  static const double defaultRadius = 12.0;
  static const double defaultElevation = 4.0;
  
  // Animation Configuration
  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);
  static const Duration fastAnimationDuration = Duration(milliseconds: 150);
  static const Duration slowAnimationDuration = Duration(milliseconds: 500);
}
