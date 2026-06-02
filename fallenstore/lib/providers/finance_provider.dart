import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/finance_model.dart';

class FinanceProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final List<FinanceModel> _records = [];
  List<FinanceModel> get records => _records;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  StreamSubscription? _subscription;

  double get totalIncome =>
      _records
          .where((r) => r.type == 'pemasukan')
          .fold<double>(0, (total, r) => total + r.amount);

  double get totalExpense =>
      _records
          .where((r) => r.type == 'pengeluaran')
          .fold<double>(0, (total, r) => total + r.amount);

  double get profit => totalIncome - totalExpense;

  Future<void> loadRecords() async {
    _isLoading = true;
    notifyListeners();
    _subscription?.cancel();
    _subscription = _firestore
        .collection('finances')
        .orderBy('date', descending: true)
        .snapshots()
        .listen((snapshot) {
      _records.clear();
      for (var doc in snapshot.docs) {
        _records.add(FinanceModel.fromMap(doc.data()));
      }
      _isLoading = false;
      notifyListeners();
    }, onError: (e) {
      debugPrint('Error loading finance records: $e');
      _isLoading = false;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<String?> addRecord(FinanceModel record) async {
    try {
      final id = _firestore.collection('finances').doc().id;
      final newRecord = FinanceModel(
        id: id,
        type: record.type,
        amount: record.amount,
        description: record.description,
        category: record.category,
      );
      await _firestore.collection('finances').doc(id).set(newRecord.toMap());
      _records.insert(0, newRecord);
      notifyListeners();
      return null;
    } catch (e) {
      return 'Gagal menambah catatan: $e';
    }
  }

  List<FinanceModel> getRecordsByMonth(DateTime date) {
    final monthStr = DateFormat('yyyy-MM').format(date);
    return _records
        .where((r) => DateFormat('yyyy-MM').format(r.date) == monthStr)
        .toList();
  }

  double getMonthlyIncome(DateTime date) {
    return getRecordsByMonth(date)
        .where((r) => r.type == 'pemasukan')
        .fold<double>(0, (sum, r) => sum + r.amount);
  }

  double getMonthlyExpense(DateTime date) {
    return getRecordsByMonth(date)
        .where((r) => r.type == 'pengeluaran')
        .fold<double>(0, (sum, r) => sum + r.amount);
  }

  double getMonthlyProfit(DateTime date) {
    return getMonthlyIncome(date) - getMonthlyExpense(date);
  }
}
