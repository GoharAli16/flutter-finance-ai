enum TransactionType { income, expense, transfer }

enum TransactionStatus { pending, completed, cancelled, failed }

class TransactionEntity {
  final String id;
  final String userId;
  final TransactionType type;
  final double amount;
  final String currency;
  final String description;
  final String category;
  final String? merchant;
  final String? location;
  final DateTime date;
  final TransactionStatus status;
  final String? notes;
  final String? receiptImageUrl;
  final List<String> tags;
  final Map<String, dynamic> metadata;
  final bool isRecurring;
  final String? recurringId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TransactionEntity({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    this.currency = 'USD',
    required this.description,
    required this.category,
    this.merchant,
    this.location,
    required this.date,
    this.status = TransactionStatus.completed,
    this.notes,
    this.receiptImageUrl,
    this.tags = const [],
    this.metadata = const {},
    this.isRecurring = false,
    this.recurringId,
    required this.createdAt,
    required this.updatedAt,
  });

  TransactionEntity copyWith({
    String? id,
    String? userId,
    TransactionType? type,
    double? amount,
    String? currency,
    String? description,
    String? category,
    String? merchant,
    String? location,
    DateTime? date,
    TransactionStatus? status,
    String? notes,
    String? receiptImageUrl,
    List<String>? tags,
    Map<String, dynamic>? metadata,
    bool? isRecurring,
    String? recurringId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TransactionEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      description: description ?? this.description,
      category: category ?? this.category,
      merchant: merchant ?? this.merchant,
      location: location ?? this.location,
      date: date ?? this.date,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      receiptImageUrl: receiptImageUrl ?? this.receiptImageUrl,
      tags: tags ?? this.tags,
      metadata: metadata ?? this.metadata,
      isRecurring: isRecurring ?? this.isRecurring,
      recurringId: recurringId ?? this.recurringId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'type': type.name,
      'amount': amount,
      'currency': currency,
      'description': description,
      'category': category,
      'merchant': merchant,
      'location': location,
      'date': date.toIso8601String(),
      'status': status.name,
      'notes': notes,
      'receiptImageUrl': receiptImageUrl,
      'tags': tags,
      'metadata': metadata,
      'isRecurring': isRecurring,
      'recurringId': recurringId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory TransactionEntity.fromJson(Map<String, dynamic> json) {
    return TransactionEntity(
      id: json['id'] as String,
      userId: json['userId'] as String,
      type: TransactionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TransactionType.expense,
      ),
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'USD',
      description: json['description'] as String,
      category: json['category'] as String,
      merchant: json['merchant'] as String?,
      location: json['location'] as String?,
      date: DateTime.parse(json['date'] as String),
      status: TransactionStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TransactionStatus.completed,
      ),
      notes: json['notes'] as String?,
      receiptImageUrl: json['receiptImageUrl'] as String?,
      tags: List<String>.from(json['tags'] as List? ?? []),
      metadata: Map<String, dynamic>.from(json['metadata'] as Map? ?? {}),
      isRecurring: json['isRecurring'] as bool? ?? false,
      recurringId: json['recurringId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TransactionEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'TransactionEntity(id: $id, type: $type, amount: $amount, description: $description)';
  }
}
