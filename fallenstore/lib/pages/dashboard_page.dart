import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../theme.dart';
import '../widgets/stat_card.dart';
import '../widgets/bottom_nav.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/customer_provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts();
      context.read<TransactionProvider>().loadTransactions();
      context.read<CustomerProvider>().loadCustomers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
        locale: 'id', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          Consumer<AuthProvider>(
            builder: (context, auth, _) => PopupMenuButton(
              icon: const Icon(Icons.person_outline),
              itemBuilder: (_) => [
                PopupMenuItem(
                  child: ListTile(
                    leading: const Icon(Icons.logout, color: AppTheme.error),
                    title: const Text('Logout',
                        style: TextStyle(color: AppTheme.error)),
                    contentPadding: EdgeInsets.zero,
                    onTap: () async {
                      await auth.logout();
                      if (context.mounted) context.go('/login');
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            context.read<ProductProvider>().loadProducts(),
            context.read<TransactionProvider>().loadTransactions(),
            context.read<CustomerProvider>().loadCustomers(),
          ]);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo, Admin',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Selamat Datang!',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: AppTheme.primary.withValues(alpha: 0.3)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_today,
                          size: 14, color: AppTheme.primary),
                      SizedBox(width: 8),
                      Text('Hari ini',
                          style: TextStyle(
                              fontSize: 12, color: AppTheme.textPrimary)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Consumer<TransactionProvider>(
              builder: (context, tx, _) => Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: 'Pemasukan',
                      value: currency.format(tx.todayIncome),
                      icon: Icons.trending_up_rounded,
                      iconColor: AppTheme.success,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      title: 'Transaksi',
                      value: '${tx.todayTransactionCount}',
                      icon: Icons.receipt_rounded,
                      iconColor: AppTheme.secondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Consumer2<TransactionProvider, CustomerProvider>(
              builder: (context, tx, cust, _) => Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: 'Produk Terjual',
                      value: '${tx.totalItemsSold}',
                      icon: Icons.shopping_bag_rounded,
                      iconColor: AppTheme.accent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      title: 'Pelanggan',
                      value: '${cust.customers.length}',
                      icon: Icons.people_rounded,
                      iconColor: AppTheme.warning,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Grafik Penjualan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Consumer<TransactionProvider>(
                      builder: (context, tx, _) {
                        if (tx.transactions.isEmpty) {
                          return SizedBox(
                            height: 200,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.bar_chart_rounded,
                                      size: 48,
                                      color: AppTheme.textSecondary
                                          .withValues(alpha: 0.3)),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Data grafik akan tersedia setelah ada transaksi',
                                    style: TextStyle(
                                      color: AppTheme.textSecondary
                                          .withValues(alpha: 0.6),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                        return SizedBox(
                          height: 200,
                          child: _buildSalesChart(tx.transactions),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Produk Paling Laris',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Consumer<ProductProvider>(
              builder: (context, prod, _) {
                if (prod.bestSelling.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.inventory_2_outlined,
                                size: 48,
                                color: AppTheme.textSecondary
                                    .withValues(alpha: 0.3)),
                            const SizedBox(height: 8),
                            Text(
                              'Belum ada data penjualan',
                              style: TextStyle(
                                color: AppTheme.textSecondary
                                    .withValues(alpha: 0.6),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                return Column(
                  children: prod.products.take(5).toList().map((p) => Card(
                        child: ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppTheme.cardLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: p.imageUrl != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.network(p.imageUrl!,
                                        fit: BoxFit.cover))
                                : const Icon(Icons.inventory_outlined,
                                    color: AppTheme.textSecondary),
                          ),
                          title: Text(p.name,
                              style: const TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.textPrimary)),
                          subtitle: Text('Stok: ${p.stock}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary)),
                          trailing: Text(
                            currency.format(p.price),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primary),
                          ),
                        ),
                      )).toList(),
                );
              },
            ),
            const SizedBox(height: 24),
            const Text(
              'Menu Cepat',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildQuickMenu(
                    context, 'Kasir', Icons.point_of_sale_rounded,
                    AppTheme.primary, '/cashier'),
                const SizedBox(width: 12),
                _buildQuickMenu(
                    context, 'Produk', Icons.inventory_2_rounded,
                    AppTheme.success, '/products'),
                const SizedBox(width: 12),
                _buildQuickMenu(
                    context, 'Transaksi', Icons.receipt_long_rounded,
                    AppTheme.accent, '/transactions'),
                const SizedBox(width: 12),
                _buildQuickMenu(
                    context, 'Keuangan', Icons.account_balance_wallet_rounded,
                    AppTheme.warning, '/finance'),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
    );
  }

  Widget _buildSalesChart(List transactions) {
    return Column(
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (i) {
              final day = DateTime.now().subtract(Duration(days: 6 - i));
              final dayStr =
                  DateFormat('yyyy-MM-dd').format(day);
              final dayTotal = transactions
                  .where((t) =>
                      DateFormat('yyyy-MM-dd').format(t.date) == dayStr)
                  .fold<double>(0, (s, t) => s + t.total);
              final maxTotal = transactions.fold<double>(
                  0, (s, t) => s + t.total);
              final height = maxTotal > 0
                  ? (dayTotal / maxTotal) * 150
                  : 0.0;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        NumberFormat.compact(locale: 'id')
                            .format(dayTotal),
                        style: const TextStyle(
                            fontSize: 9,
                            color: AppTheme.textSecondary),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: height.clamp(0, 150),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.7),
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('E').format(day).substring(0, 3),
                        style: const TextStyle(
                            fontSize: 9,
                            color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickMenu(
      BuildContext context, String label, IconData icon, Color color,
      String route) {
    return Expanded(
      child: GestureDetector(
        onTap: () => context.go(route),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
