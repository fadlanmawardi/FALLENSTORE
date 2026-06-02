import 'package:intl/intl.dart';

class TransactionItem {
  final String productId;
  final String productName;
  final double price;
  final int quantity;
  final double subtotal;

  TransactionItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.subtotal,
  });

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'productName': productName,
        'price': price,
        'quantity': quantity,
        'subtotal': subtotal,
      };

  factory TransactionItem.fromMap(Map<String, dynamic> map) => TransactionItem(
        productId: map['productId'] ?? '',
        productName: map['productName'] ?? '',
        price: (map['price'] ?? 0).toDouble(),
        quantity: (map['quantity'] ?? 0).toInt(),
        subtotal: (map['subtotal'] ?? 0).toDouble(),
      );
}

class TransactionModel {
  final String id;
  final String transactionName;
  final List<TransactionItem> items;
  final double total;
  final String paymentMethod;
  final String? customerName;
  final DateTime date;
  final String status;

  TransactionModel({
    required this.id,
    String? transactionName,
    required this.items,
    required this.total,
    required this.paymentMethod,
    this.customerName,
    DateTime? date,
    this.status = 'selesai',
  })  : transactionName = transactionName ??
            '${customerName ?? 'Walk-in'} - ${DateFormat('dd/MM/yy HH:mm').format(date ?? DateTime.now())}',
        date = date ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'transactionName': transactionName,
        'items': items.map((e) => e.toMap()).toList(),
        'total': total,
        'paymentMethod': paymentMethod,
        'customerName': customerName,
        'date': date.toIso8601String(),
        'status': status,
      };

  factory TransactionModel.fromMap(Map<String, dynamic> map) =>
      TransactionModel(
        id: map['id'] ?? '',
        transactionName: map['transactionName'],
        items: (map['items'] as List? ?? [])
            .map((e) => TransactionItem.fromMap(e))
            .toList(),
        total: (map['total'] ?? 0).toDouble(),
        paymentMethod: map['paymentMethod'] ?? 'tunai',
        customerName: map['customerName'],
        date: map['date'] != null
            ? DateTime.parse(map['date'])
            : DateTime.now(),
        status: map['status'] ?? 'selesai',
      );
}
