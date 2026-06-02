import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme.dart';
import '../../providers/customer_provider.dart';
import '../../providers/transaction_provider.dart';

class CustomerDetailPage extends StatefulWidget {
  final String customerId;

  const CustomerDetailPage({super.key, required this.customerId});

  @override
  State<CustomerDetailPage> createState() => _CustomerDetailPageState();
}

class _CustomerDetailPageState extends State<CustomerDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionProvider>().loadTransactions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
        locale: 'id', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Detail Pelanggan'),
      ),
      body: Consumer2<CustomerProvider, TransactionProvider>(
        builder: (context, cust, tx, _) {
          final customer = cust.customers
              .where((c) => c.id == widget.customerId)
              .firstOrNull;
          if (customer == null) {
            return const Center(
                child: Text('Pelanggan tidak ditemukan'));
          }

          final customerTx = tx.transactions
              .where((t) =>
                  t.customerName?.toLowerCase() ==
                  customer.name.toLowerCase())
              .toList();

          final initial =
              customer.name.isNotEmpty ? customer.name[0].toUpperCase() : '?';

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.primary,
                              AppTheme.secondary
                            ],
                          ),
                        ),
                        child: Text(
                          initial,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        customer.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      if (customer.phone != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          customer.phone!,
                          style: const TextStyle(
                              fontSize: 14,
                              color: AppTheme.textSecondary),
                        ),
                      ],
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),
                      _buildInfoRow(Icons.shopping_bag_rounded,
                          'Total Belanja',
                          currency.format(customer.totalSpent)),
                      const SizedBox(height: 12),
                      _buildInfoRow(Icons.receipt_rounded,
                          'Total Transaksi', '${customerTx.length}'),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                          Icons.calendar_today,
                          'Bergabung',
                          DateFormat('dd/MM/yyyy')
                              .format(customer.createdAt)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text('Riwayat Pembelian',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary)),
              const SizedBox(height: 12),
              if (customerTx.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.receipt_long_outlined,
                              size: 48,
                              color: AppTheme.textSecondary
                                  .withValues(alpha: 0.3)),
                          const SizedBox(height: 8),
                          Text('Belum ada riwayat pembelian',
                              style: TextStyle(
                                  color: AppTheme.textSecondary
                                      .withValues(alpha: 0.6),
                                  fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                )
              else
                ...customerTx.map((t) => Card(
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
                                  Text(t.transactionName,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color:
                                              AppTheme.textPrimary)),
                                  Text(
                                    '${t.items.length} item',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color:
                                            AppTheme.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            Text(currency.format(t.total),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.success)),
                          ],
                        ),
                      ),
                    )),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(
      IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.textSecondary),
        const SizedBox(width: 12),
        Text(label,
            style: const TextStyle(
                fontSize: 14, color: AppTheme.textSecondary)),
        const Spacer(),
        Text(value,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary)),
      ],
    );
  }
}
