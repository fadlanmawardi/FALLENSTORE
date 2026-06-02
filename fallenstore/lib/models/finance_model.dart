class FinanceModel {
  final String id;
  final String type;
  final double amount;
  final String description;
  final String category;
  final DateTime date;

  FinanceModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.category,
    DateTime? date,
  }) : date = date ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type,
        'amount': amount,
        'description': description,
        'category': category,
        'date': date.toIso8601String(),
      };

  factory FinanceModel.fromMap(Map<String, dynamic> map) => FinanceModel(
        id: map['id'] ?? '',
        type: map['type'] ?? 'pemasukan',
        amount: (map['amount'] ?? 0).toDouble(),
        description: map['description'] ?? '',
        category: map['category'] ?? '',
        date: map['date'] != null
            ? DateTime.parse(map['date'])
            : DateTime.now(),
      );
}
