import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/transaction_model.dart';

class TransactionProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final List<TransactionModel> _transactions = [];
  List<TransactionModel> get transactions => _transactions;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  StreamSubscription? _subscription;

  int get todayTransactionCount {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    return _transactions
        .where((t) => DateFormat('yyyy-MM-dd').format(t.date) == today)
        .length;
  }

  double get todayIncome {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    return _transactions
        .where((t) => DateFormat('yyyy-MM-dd').format(t.date) == today)
        .fold<double>(0, (sum, t) => sum + t.total);
  }

  double get totalIncome =>
      _transactions.fold<double>(0, (sum, t) => sum + t.total);

  int get totalItemsSold => _transactions.fold<int>(
      0, (sum, t) => sum + t.items.fold<int>(0, (s, i) => s + i.quantity));

  Future<void> loadTransactions() async {
    _isLoading = true;
    notifyListeners();
    _subscription?.cancel();
    _subscription = _firestore
        .collection('transactions')
        .orderBy('date', descending: true)
        .snapshots()
        .listen((snapshot) {
      _transactions.clear();
      for (var doc in snapshot.docs) {
        _transactions.add(TransactionModel.fromMap(doc.data()));
      }
      _isLoading = false;
      notifyListeners();
    }, onError: (e) {
      debugPrint('Error loading transactions: $e');
      _isLoading = false;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<String?> addTransaction(TransactionModel transaction) async {
    try {
      final id = _firestore.collection('transactions').doc().id;
      final newTransaction = TransactionModel(
        id: id,
        items: transaction.items,
        total: transaction.total,
        paymentMethod: transaction.paymentMethod,
        customerName: transaction.customerName,
        status: transaction.status,
      );
      await _firestore
          .collection('transactions')
          .doc(id)
          .set(newTransaction.toMap());

      for (var item in transaction.items) {
        await _firestore
            .collection('products')
            .doc(item.productId)
            .update({'stock': FieldValue.increment(-item.quantity)});
      }

      _transactions.insert(0, newTransaction);
      notifyListeners();
      return null;
    } catch (e) {
      return 'Gagal menyimpan transaksi: $e';
    }
  }

  List<TransactionModel> getTransactionsByCustomer(String customerName) {
    return _transactions
        .where((t) =>
            t.customerName?.toLowerCase() == customerName.toLowerCase())
        .toList();
  }

  Future<void> printStruk(TransactionModel transaction) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Center(
                child: pw.Text('FALLENSTORE',
                    style: pw.TextStyle(
                        fontSize: 18, fontWeight: pw.FontWeight.bold))),
            pw.Center(child: pw.Text('Kasir Modern Anak Muda')),
            pw.Divider(),
            pw.Text('No: ${transaction.transactionName}'),
            pw.Text(
                'Tanggal: ${DateFormat('dd/MM/yyyy HH:mm').format(transaction.date)}'),
            pw.Divider(),
            ...transaction.items.map((item) => pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('${item.productName} x${item.quantity}'),
                    pw.Text(
                        NumberFormat.currency(
                                locale: 'id', symbol: 'Rp ', decimalDigits: 0)
                            .format(item.subtotal)),
                  ],
                )),
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Total',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text(
                    NumberFormat.currency(
                            locale: 'id', symbol: 'Rp ', decimalDigits: 0)
                        .format(transaction.total),
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              ],
            ),
            pw.SizedBox(height: 8),
            pw.Text('Metode: ${transaction.paymentMethod}'),
            pw.SizedBox(height: 16),
            pw.Center(child: pw.Text('Terima kasih!')),
          ],
        ),
      ),
    );
    await Printing.layoutPdf(
      onLayout: (_) => pdf.save(),
    );
  }

  Future<String?> exportTransactionsPdf(DateTime start, DateTime end) async {
    final filtered = _transactions
        .where((t) =>
            t.date.isAfter(start.subtract(const Duration(days: 1))) &&
            t.date.isBefore(end.add(const Duration(days: 1))))
        .toList();
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Center(
                child: pw.Text('LAPORAN TRANSAKSI',
                    style: pw.TextStyle(
                        fontSize: 18, fontWeight: pw.FontWeight.bold))),
            pw.Center(
                child: pw.Text(
                    '${DateFormat('dd/MM/yyyy').format(start)} - ${DateFormat('dd/MM/yyyy').format(end)}')),
            pw.Divider(),
            pw.Table(
              children: [
                pw.TableRow(children: [
                  pw.Text('No',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text('Tanggal',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text('Item',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text('Total',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ]),
                ...filtered.asMap().entries.map((entry) => pw.TableRow(
                    children: [
                      pw.Text('${entry.key + 1}'),
                      pw.Text(DateFormat('dd/MM/yyyy')
                          .format(entry.value.date)),
                      pw.Text('${entry.value.items.length}'),
                      pw.Text(
                          NumberFormat.currency(
                                  locale: 'id',
                                  symbol: 'Rp ',
                                  decimalDigits: 0)
                              .format(entry.value.total)),
                    ])),
              ],
            ),
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Total Transaksi: ${filtered.length}'),
                pw.Text(
                    'Total: ${NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(filtered.fold<double>(0, (s, t) => s + t.total))}'),
              ],
            ),
          ],
        ),
      ),
    );
    await Printing.layoutPdf(
      onLayout: (_) => pdf.save(),
    );
    return null;
  }
}
