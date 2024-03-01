import 'dart:io';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:mlkit/mlkit.dart';

import '../config/app_config.dart';
import '../../features/transactions/domain/entities/transaction_entity.dart';
import '../../features/ai_insights/domain/entities/ai_insight_entity.dart';

class AIService {
  static Interpreter? _expenseClassifier;
  static Interpreter? _budgetOptimizer;
  static Interpreter? _fraudDetector;
  
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // Load expense classification model
      _expenseClassifier = await Interpreter.fromAsset(
        AppConfig.expenseClassificationModel,
        options: InterpreterOptions()..threads = 4,
      );
      
      // Load budget optimization model
      _budgetOptimizer = await Interpreter.fromAsset(
        AppConfig.budgetOptimizationModel,
        options: InterpreterOptions()..threads = 4,
      );
      
      // Load fraud detection model
      _fraudDetector = await Interpreter.fromAsset(
        AppConfig.fraudDetectionModel,
        options: InterpreterOptions()..threads = 4,
      );
      
      _isInitialized = true;
    } catch (e) {
      print('Error initializing AI models: $e');
      _isInitialized = false;
    }
  }

  static Future<String> classifyExpense({
    required String description,
    required double amount,
    required String merchant,
  }) async {
    if (!_isInitialized || _expenseClassifier == null) {
      return 'Other';
    }

    try {
      // Preprocess input data
      final input = _preprocessExpenseInput(description, amount, merchant);
      
      // Run inference
      final output = List.filled(1, List.filled(AppConfig.maxExpenseCategories, 0.0));
      _expenseClassifier!.run(input, output);
      
      // Get category with highest confidence
      final predictions = output[0] as List<double>;
      final maxIndex = predictions.indexOf(predictions.reduce((a, b) => a > b ? a : b));
      
      // Check confidence threshold
      if (predictions[maxIndex] < AppConfig.confidenceThreshold) {
        return 'Other';
      }
      
      return _getCategoryName(maxIndex);
    } catch (e) {
      print('Error classifying expense: $e');
      return 'Other';
    }
  }

  static Future<List<AIInsight>> generateBudgetInsights({
    required List<TransactionEntity> transactions,
    required Map<String, double> budgetLimits,
  }) async {
    if (!_isInitialized || _budgetOptimizer == null) {
      return [];
    }

    try {
      // Preprocess transaction data
      final input = _preprocessBudgetInput(transactions, budgetLimits);
      
      // Run inference
      final output = List.filled(1, List.filled(5, 0.0)); // 5 insights
      _budgetOptimizer!.run(input, output);
      
      // Generate insights based on model output
      return _generateInsightsFromOutput(output[0] as List<double>);
    } catch (e) {
      print('Error generating budget insights: $e');
      return [];
    }
  }

  static Future<double> detectFraud({
    required TransactionEntity transaction,
    required List<TransactionEntity> recentTransactions,
  }) async {
    if (!_isInitialized || _fraudDetector == null) {
      return 0.0;
    }

    try {
      // Preprocess transaction data for fraud detection
      final input = _preprocessFraudInput(transaction, recentTransactions);
      
      // Run inference
      final output = List.filled(1, List.filled(1, 0.0));
      _fraudDetector!.run(input, output);
      
      return (output[0] as List<double>)[0];
    } catch (e) {
      print('Error detecting fraud: $e');
      return 0.0;
    }
  }

  static Future<List<String>> extractMerchantFromReceipt(String imagePath) async {
    try {
      // Use ML Kit for text recognition
      final visionImage = FirebaseVisionImage.fromFilePath(File(imagePath));
      final textRecognizer = TextRecognizer();
      final recognizedText = await textRecognizer.processImage(visionImage);
      
      // Extract merchant name and amount from text
      final lines = recognizedText.text.split('\n');
      final merchant = _extractMerchantName(lines);
      final amount = _extractAmount(lines);
      
      return [merchant, amount];
    } catch (e) {
      print('Error extracting text from receipt: $e');
      return ['', ''];
    }
  }

  static Future<Map<String, dynamic>> analyzeSpendingPatterns({
    required List<TransactionEntity> transactions,
    required int days,
  }) async {
    final now = DateTime.now();
    final startDate = now.subtract(Duration(days: days));
    
    final recentTransactions = transactions
        .where((t) => t.date.isAfter(startDate))
        .toList();
    
    if (recentTransactions.isEmpty) {
      return {};
    }
    
    // Calculate spending patterns
    final totalSpent = recentTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
    
    final averageDaily = totalSpent / days;
    final categorySpending = <String, double>{};
    
    for (final transaction in recentTransactions) {
      if (transaction.type == TransactionType.expense) {
        categorySpending[transaction.category] = 
            (categorySpending[transaction.category] ?? 0) + transaction.amount;
      }
    }
    
    // Find top spending category
    final topCategory = categorySpending.entries
        .reduce((a, b) => a.value > b.value ? a : b);
    
    return {
      'totalSpent': totalSpent,
      'averageDaily': averageDaily,
      'topCategory': topCategory.key,
      'topCategoryAmount': topCategory.value,
      'categoryBreakdown': categorySpending,
      'transactionCount': recentTransactions.length,
    };
  }

  static void dispose() {
    _expenseClassifier?.close();
    _budgetOptimizer?.close();
    _fraudDetector?.close();
    _isInitialized = false;
  }

  // Helper methods
  static List<List<double>> _preprocessExpenseInput(
    String description,
    double amount,
    String merchant,
  ) {
    // Convert text to numerical features
    final descriptionFeatures = _textToFeatures(description);
    final merchantFeatures = _textToFeatures(merchant);
    
    return [
      [
        amount,
        ...descriptionFeatures,
        ...merchantFeatures,
      ]
    ];
  }

  static List<List<double>> _preprocessBudgetInput(
    List<TransactionEntity> transactions,
    Map<String, double> budgetLimits,
  ) {
    // Calculate spending ratios and other features
    final features = <double>[];
    
    for (final category in budgetLimits.keys) {
      final categorySpending = transactions
          .where((t) => t.category == category && t.type == TransactionType.expense)
          .fold(0.0, (sum, t) => sum + t.amount);
      
      final ratio = categorySpending / budgetLimits[category]!;
      features.add(ratio);
    }
    
    return [features];
  }

  static List<List<double>> _preprocessFraudInput(
    TransactionEntity transaction,
    List<TransactionEntity> recentTransactions,
  ) {
    // Calculate fraud indicators
    final features = <double>[];
    
    // Amount anomaly
    final avgAmount = recentTransactions
        .where((t) => t.category == transaction.category)
        .fold(0.0, (sum, t) => sum + t.amount) / recentTransactions.length;
    features.add(transaction.amount / avgAmount);
    
    // Time anomaly (unusual hour)
    features.add(transaction.date.hour.toDouble());
    
    // Location anomaly (if available)
    features.add(0.0); // Placeholder for location features
    
    // Merchant frequency
    final merchantCount = recentTransactions
        .where((t) => t.merchant == transaction.merchant)
        .length;
    features.add(merchantCount.toDouble());
    
    return [features];
  }

  static List<double> _textToFeatures(String text) {
    // Simple text feature extraction
    final words = text.toLowerCase().split(' ');
    final features = List.filled(10, 0.0);
    
    for (int i = 0; i < words.length && i < 10; i++) {
      features[i] = words[i].hashCode.toDouble() / 1000000;
    }
    
    return features;
  }

  static String _getCategoryName(int index) {
    const categories = [
      'Food & Dining',
      'Transportation',
      'Shopping',
      'Entertainment',
      'Bills & Utilities',
      'Healthcare',
      'Travel',
      'Education',
      'Groceries',
      'Gas',
      'Other',
    ];
    
    return index < categories.length ? categories[index] : 'Other';
  }

  static List<AIInsight> _generateInsightsFromOutput(List<double> output) {
    final insights = <AIInsight>[];
    
    if (output[0] > 0.7) {
      insights.add(AIInsight(
        type: InsightType.budgetAlert,
        title: 'Budget Alert',
        description: 'You\'re approaching your budget limit in one or more categories.',
        priority: InsightPriority.high,
        actionRequired: true,
      ));
    }
    
    if (output[1] > 0.6) {
      insights.add(AIInsight(
        type: InsightType.spendingTrend,
        title: 'Spending Trend',
        description: 'Your spending has increased significantly this month.',
        priority: InsightPriority.medium,
        actionRequired: false,
      ));
    }
    
    if (output[2] > 0.8) {
      insights.add(AIInsight(
        type: InsightType.savingsOpportunity,
        title: 'Savings Opportunity',
        description: 'You could save money by reducing spending in certain categories.',
        priority: InsightPriority.low,
        actionRequired: false,
      ));
    }
    
    return insights;
  }

  static String _extractMerchantName(List<String> lines) {
    // Simple merchant name extraction
    for (final line in lines) {
      if (line.length > 3 && line.length < 50) {
        return line.trim();
      }
    }
    return '';
  }

  static String _extractAmount(List<String> lines) {
    // Simple amount extraction
    for (final line in lines) {
      final amountRegex = RegExp(r'\$?(\d+\.?\d*)');
      final match = amountRegex.firstMatch(line);
      if (match != null) {
        return match.group(1) ?? '';
      }
    }
    return '';
  }
}
