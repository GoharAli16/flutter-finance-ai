enum InsightType {
  budgetAlert,
  spendingTrend,
  savingsOpportunity,
  unusualActivity,
  goalProgress,
  categoryAnalysis,
  fraudDetection,
  investmentSuggestion,
}

enum InsightPriority { low, medium, high, critical }

class AIInsight {
  final String id;
  final InsightType type;
  final String title;
  final String description;
  final String? actionText;
  final String? actionUrl;
  final InsightPriority priority;
  final bool actionRequired;
  final Map<String, dynamic> data;
  final DateTime createdAt;
  final DateTime? dismissedAt;
  final bool isRead;
  final String? category;
  final double? confidence;

  const AIInsight({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    this.actionText,
    this.actionUrl,
    required this.priority,
    required this.actionRequired,
    this.data = const {},
    required this.createdAt,
    this.dismissedAt,
    this.isRead = false,
    this.category,
    this.confidence,
  });

  AIInsight copyWith({
    String? id,
    InsightType? type,
    String? title,
    String? description,
    String? actionText,
    String? actionUrl,
    InsightPriority? priority,
    bool? actionRequired,
    Map<String, dynamic>? data,
    DateTime? createdAt,
    DateTime? dismissedAt,
    bool? isRead,
    String? category,
    double? confidence,
  }) {
    return AIInsight(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      actionText: actionText ?? this.actionText,
      actionUrl: actionUrl ?? this.actionUrl,
      priority: priority ?? this.priority,
      actionRequired: actionRequired ?? this.actionRequired,
      data: data ?? this.data,
      createdAt: createdAt ?? this.createdAt,
      dismissedAt: dismissedAt ?? this.dismissedAt,
      isRead: isRead ?? this.isRead,
      category: category ?? this.category,
      confidence: confidence ?? this.confidence,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'title': title,
      'description': description,
      'actionText': actionText,
      'actionUrl': actionUrl,
      'priority': priority.name,
      'actionRequired': actionRequired,
      'data': data,
      'createdAt': createdAt.toIso8601String(),
      'dismissedAt': dismissedAt?.toIso8601String(),
      'isRead': isRead,
      'category': category,
      'confidence': confidence,
    };
  }

  factory AIInsight.fromJson(Map<String, dynamic> json) {
    return AIInsight(
      id: json['id'] as String,
      type: InsightType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => InsightType.spendingTrend,
      ),
      title: json['title'] as String,
      description: json['description'] as String,
      actionText: json['actionText'] as String?,
      actionUrl: json['actionUrl'] as String?,
      priority: InsightPriority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => InsightPriority.medium,
      ),
      actionRequired: json['actionRequired'] as bool,
      data: Map<String, dynamic>.from(json['data'] as Map? ?? {}),
      createdAt: DateTime.parse(json['createdAt'] as String),
      dismissedAt: json['dismissedAt'] != null 
          ? DateTime.parse(json['dismissedAt'] as String)
          : null,
      isRead: json['isRead'] as bool? ?? false,
      category: json['category'] as String?,
      confidence: (json['confidence'] as num?)?.toDouble(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AIInsight && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'AIInsight(id: $id, type: $type, title: $title, priority: $priority)';
  }
}
