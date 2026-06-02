import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme.dart';
import '../../widgets/bottom_nav.dart';
import '../../providers/product_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/customer_provider.dart';
import '../../models/transaction_model.dart';
import '../../models/product_model.dart';

class CashierPage extends StatefulWidget {
  const CashierPage({super.key});

  @override
  State<CashierPage> createState() => _CashierPageState();
}

class _CashierPageState extends State<CashierPage> {
  final _searchController = TextEditingController();
  final List<CartItem> _cart = [];
  final _customerController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _customerController.dispose();
    super.dispose();
  }

  double get _total =>
      _cart.fold<double>(0, (sum, item) => sum + item.subtotal);

  void _addToCart(ProductModel product) {
    final index = _cart.indexWhere((c) => c.productId == product.id);
    setState(() {
      if (index != -1) {
        if (_cart[index].quantity < product.stock) {
          _cart[index] = CartItem(
            productId: product.id,
            productName: product.name,
            price: product.price,
            quantity: _cart[index].quantity + 1,
          );
        }
      } else {
        if (product.stock > 0) {
          _cart.add(CartItem(
            productId: product.id,
            productName: product.name,
            price: product.price,
            quantity: 1,
          ));
        }
      }
    });
  }

  void _removeFromCart(int index) {
    setState(() => _cart.removeAt(index));
  }

  void _updateQuantity(int index, int delta) {
    setState(() {
      final newQty = _cart[index].quantity + delta;
      if (newQty <= 0) {
        _cart.removeAt(index);
      } else {
        _cart[index] = CartItem(
          productId: _cart[index].productId,
          productName: _cart[index].productName,
          price: _cart[index].price,
          quantity: newQty,
        );
      }
    });
  }

  Future<void> _checkout() async {
    if (_cart.isEmpty) return;

    _customerController.clear();
    String? customerName;
    String? selectedMethod;

    await showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: 16, right: 16, top: 16,
        ),
        child: StatefulBuilder(
          builder: (ctx, setSheetState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Pembayaran',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary)),
              const SizedBox(height: 16),
              TextField(
                controller: _customerController,
                decoration: const InputDecoration(
                  labelText: 'Nama Pelanggan (opsional)',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Metode Pembayaran',
                  style: TextStyle(
                      fontSize: 14, color: AppTheme.textSecondary)),
              const SizedBox(height: 8),
              ...['Tunai', 'QRIS', 'Transfer'].map((m) => RadioListTile<String>(
                    value: m,
                    groupValue: selectedMethod,
                    title: Text(m,
                        style:
                            const TextStyle(color: AppTheme.textPrimary)),
                    toggleable: true,
                    activeColor: AppTheme.primary,
                    onChanged: (val) =>
                        setSheetState(() => selectedMethod = val),
                  )),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    customerName = _customerController.text.trim();
                    Navigator.pop(ctx);
                  },
                  child: const Text('Lanjutkan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (selectedMethod == null || !mounted) return;

    final txProvider = context.read<TransactionProvider>();
    final items = _cart
        .map((c) => TransactionItem(
              productId: c.productId,
              productName: c.productName,
              price: c.price,
              quantity: c.quantity,
              subtotal: c.subtotal,
            ))
        .toList();

    final transaction = TransactionModel(
      id: '',
      items: items,
      total: _total,
      paymentMethod: selectedMethod!,
      customerName: customerName,
      status: 'selesai',
    );

    final cName = customerName;
    if (cName != null && cName.trim().isNotEmpty) {
      await context.read<CustomerProvider>().updateCustomerSpent(
            cName,
            _total,
          );
      if (!mounted) return;
      await context.read<CustomerProvider>().loadCustomers();
    }

    if (!mounted) return;
    final error = await txProvider.addTransaction(transaction);
    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppTheme.error),
      );
    } else {
      setState(() => _cart.clear());
      await context.read<ProductProvider>().loadProducts();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transaksi berhasil!'),
          backgroundColor: AppTheme.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
        locale: 'id', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Kasir'),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () => _showCart(currency),
              ),
              if (_cart.isNotEmpty)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppTheme.accent,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${_cart.length}',
                      style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari produk...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: IconButton(
                  icon: Icon(Icons.qr_code_scanner_rounded,
                      color: AppTheme.primary.withValues(alpha: 0.7)),
                  onPressed: () {},
                ),
              ),
              onChanged: (value) {
                context.read<ProductProvider>().setSearchQuery(value);
              },
            ),
          ),
          Expanded(
            child: Consumer<ProductProvider>(
              builder: (context, prod, _) {
                if (prod.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                final products = prod.filteredProducts;
                if (products.isEmpty) {
                  return Center(
                    child: Text('Produk tidak ditemukan',
                        style: TextStyle(
                            color: AppTheme.textSecondary
                                .withValues(alpha: 0.6))),
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) =>
                      _buildProductCard(products[index], currency),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppTheme.surface,
              border: Border(top: BorderSide(color: Color(0xFF2A2A3E))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Total',
                          style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary)),
                      const SizedBox(height: 4),
                      Text(
                        currency.format(_total),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _cart.isEmpty ? null : _checkout,
                    icon: const Icon(
                        Icons.shopping_cart_checkout_rounded),
                    label: const Text('Bayar'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
    );
  }

  Widget _buildProductCard(
      ProductModel product, NumberFormat currency) {
    final inCart =
        _cart.where((c) => c.productId == product.id).firstOrNull;
    return GestureDetector(
      onTap: () => _addToCart(product),
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppTheme.cardLight,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: product.imageUrl != null
                    ? ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16)),
                        child: Image.network(product.imageUrl!,
                            fit: BoxFit.cover),
                      )
                    : Center(
                        child: Icon(Icons.image_outlined,
                            size: 48,
                            color: AppTheme.textSecondary
                                .withValues(alpha: 0.3)),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(currency.format(product.price),
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary.withValues(alpha: 0.9))),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text('Stok: ${product.stock - (inCart?.quantity ?? 0)}',
                          style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary
                                  .withValues(alpha: 0.6))),
                      if (inCart != null) ...[
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('${inCart.quantity}',
                              style: const TextStyle(
                                  fontSize: 11, color: AppTheme.primary)),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCart(NumberFormat currency) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        expand: false,
        builder: (_, scrollController) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('Keranjang Belanja',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary)),
                  const Spacer(),
                  Text('${_cart.length} item',
                      style: const TextStyle(
                          fontSize: 14, color: AppTheme.textSecondary)),
                ],
              ),
              const Divider(),
              Expanded(
                child: _cart.isEmpty
                    ? Center(
                        child: Text('Keranjang kosong',
                            style: TextStyle(
                                color: AppTheme.textSecondary
                                    .withValues(alpha: 0.6))))
                    : ListView.builder(
                        controller: scrollController,
                        itemCount: _cart.length,
                        itemBuilder: (_, i) {
                          final item = _cart[i];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(item.productName,
                                            style: const TextStyle(
                                                color: AppTheme
                                                    .textPrimary)),
                                        Text(
                                            currency.format(item.price),
                                            style: const TextStyle(
                                                fontSize: 12,
                                                color: AppTheme
                                                    .textSecondary)),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.remove_circle_outline,
                                            size: 20,
                                            color: AppTheme.accent),
                                        onPressed: () =>
                                            _updateQuantity(i, -1),
                                      ),
                                      Text('${item.quantity}',
                                          style: const TextStyle(
                                              color: AppTheme
                                                  .textPrimary)),
                                      IconButton(
                                        icon: const Icon(
                                            Icons.add_circle_outline,
                                            size: 20,
                                            color: AppTheme.primary),
                                        onPressed: () =>
                                            _updateQuantity(i, 1),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 8),
                                  SizedBox(
                                    width: 80,
                                    child: Text(
                                      currency.format(item.subtotal),
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.textPrimary),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        size: 18, color: AppTheme.error),
                                    onPressed: () => _removeFromCart(i),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary)),
                  Text(currency.format(_total),
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary)),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _cart.isEmpty
                      ? null
                      : () {
                          Navigator.pop(ctx);
                          _checkout();
                        },
                  icon: const Icon(Icons.payments_outlined),
                  label: const Text('Bayar Sekarang'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CartItem {
  final String productId;
  final String productName;
  final double price;
  final int quantity;

  CartItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
  });

  double get subtotal => price * quantity;
}
