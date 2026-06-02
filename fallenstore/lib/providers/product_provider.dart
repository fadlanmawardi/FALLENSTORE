import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/product_model.dart';

class ProductProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final List<ProductModel> _products = [];
  List<ProductModel> get products => _products;

  List<ProductModel> _topProducts = [];
  List<ProductModel> get bestSelling => _topProducts;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _selectedCategory = 'Semua';
  String get selectedCategory => _selectedCategory;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  List<String> get categories => [
        'Semua',
        'Kalung',
        'Gelang',
        'Cincin',
        'Anting',
        'Lainnya',
      ];

  List<ProductModel> get filteredProducts {
    List<ProductModel> result = _products;
    if (_selectedCategory != 'Semua') {
      result = result.where((p) => p.category == _selectedCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      result = result
          .where((p) =>
              p.name.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }
    return result;
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadProducts() async {
    _isLoading = true;
    notifyListeners();
    try {
      final snapshot = await _firestore
          .collection('products')
          .orderBy('createdAt', descending: true)
          .get();
      _products.clear();
      for (var doc in snapshot.docs) {
        _products.add(ProductModel.fromMap(doc.data()));
      }
      _computeTopProducts();
    } catch (e) {
      debugPrint('Error loading products: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<String?> addProduct(
      ProductModel product, File? imageFile) async {
    try {
      String? imageUrl = product.imageUrl;
      if (imageFile != null) {
        imageUrl = await _uploadImage(imageFile);
      }
      final newProduct = product.copyWith(imageUrl: imageUrl);
      final id = _firestore.collection('products').doc().id;
      final finalProduct = newProduct.copyWith(id: id);
      await _firestore
          .collection('products')
          .doc(id)
          .set(finalProduct.toMap());
      _products.insert(0, finalProduct);
      notifyListeners();
      return null;
    } catch (e) {
      return 'Gagal menambah produk: $e';
    }
  }

  Future<String?> updateProduct(
      ProductModel product, File? imageFile) async {
    try {
      String? imageUrl = product.imageUrl;
      if (imageFile != null) {
        imageUrl = await _uploadImage(imageFile);
      }
      final updatedProduct = product.copyWith(imageUrl: imageUrl);
      await _firestore
          .collection('products')
          .doc(product.id)
          .update(updatedProduct.toMap());
      final index = _products.indexWhere((p) => p.id == product.id);
      if (index != -1) {
        _products[index] = updatedProduct;
      }
      notifyListeners();
      return null;
    } catch (e) {
      return 'Gagal mengupdate produk: $e';
    }
  }

  Future<String?> deleteProduct(String id) async {
    try {
      await _firestore.collection('products').doc(id).delete();
      _products.removeWhere((p) => p.id == id);
      notifyListeners();
      return null;
    } catch (e) {
      return 'Gagal menghapus produk: $e';
    }
  }

  Future<String> _uploadImage(File imageFile) async {
    final ref = _storage
        .ref()
        .child('products/${DateTime.now().millisecondsSinceEpoch}.jpg');
    await ref.putFile(imageFile);
    return await ref.getDownloadURL();
  }

  void _computeTopProducts() {
    _topProducts = _products.take(5).toList();
  }
}
