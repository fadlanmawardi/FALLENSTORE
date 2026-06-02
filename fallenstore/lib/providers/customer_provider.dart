import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer_model.dart';

class CustomerProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final List<CustomerModel> _customers = [];
  List<CustomerModel> get customers => _customers;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  List<CustomerModel> get filteredCustomers {
    if (_searchQuery.isEmpty) return _customers;
    return _customers
        .where((c) =>
            c.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadCustomers() async {
    _isLoading = true;
    notifyListeners();
    try {
      final snapshot = await _firestore
          .collection('customers')
          .orderBy('createdAt', descending: true)
          .get();
      _customers.clear();
      for (var doc in snapshot.docs) {
        _customers.add(CustomerModel.fromMap(doc.data()));
      }
    } catch (e) {
      debugPrint('Error loading customers: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<String?> addCustomer(CustomerModel customer) async {
    try {
      final id = _firestore.collection('customers').doc().id;
      final newCustomer = customer.copyWith(id: id);
      await _firestore
          .collection('customers')
          .doc(id)
          .set(newCustomer.toMap());
      _customers.insert(0, newCustomer);
      notifyListeners();
      return null;
    } catch (e) {
      return 'Gagal menambah pelanggan: $e';
    }
  }

  Future<String?> updateCustomerSpent(
      String customerName, double amount) async {
    try {
      final index =
          _customers.indexWhere((c) =>
              c.name.toLowerCase() == customerName.toLowerCase());
      if (index != -1) {
        final updated = _customers[index].copyWith(
          totalSpent: _customers[index].totalSpent + amount,
        );
        await _firestore
            .collection('customers')
            .doc(_customers[index].id)
            .update(updated.toMap());
        _customers[index] = updated;
        notifyListeners();
      } else {
        final customer = CustomerModel(
          id: '',
          name: customerName,
          totalSpent: amount,
        );
        await addCustomer(customer);
      }
      return null;
    } catch (e) {
      return 'Gagal mengupdate pelanggan: $e';
    }
  }
}
