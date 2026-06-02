import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme.dart';
import '../../widgets/bottom_nav.dart';
import '../../providers/transaction_provider.dart';
import '../../models/transaction_model.dart';

class TransactionHistoryPage extends StatefulWidget {
  const TransactionHistoryPage({super.key});

  @override
  State<TransactionHistoryPage> createState() =>
      _TransactionHistoryPageState();
}

class _TransactionHistoryPageState extends State<TransactionHistoryPage> {
  String _filter = 'Semua';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionProvider>().loadTransactions();
    });
  }

  List<TransactionModel> _filtered(List<TransactionModel> all) {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final thisWeek = DateFormat('yyyy-W').format(DateTime.now());
    final thisMonth = DateFormat('yyyy-MM').format(DateTime.now());
    switch (_filter) {
      case 'Hari Ini':
        return all.where((t) =>
            DateFormat('yyyy-MM-dd').format(t.date) == today).toList();
      case 'Minggu Ini':
        return all.where((t) =>
            DateFormat('yyyy-W').format(t.date) == thisWeek).toList();
      case 'Bulan Ini':
        return all.where((t) =>
            DateFormat('yyyy-MM').format(t.date) == thisMonth).toList();
      default:
        return all;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
        locale: 'id', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        actions: [
          Consumer<TransactionProvider>(
            builder: (context, tx, _) => IconButton(
              icon: const Icon(Icons.file_download_outlined),
              onPressed: tx.transactions.isEmpty
                  ? null
                  : () async {
                      final start = DateTime.now()
                          .subtract(const Duration(days: 30));
                      await tx.exportTransactionsPdf(start, DateTime.now());
                    },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildFilterChip('Semua', _filter == 'Semua'),
                const SizedBox(width: 8),
                _buildFilterChip('Hari Ini', _filter == 'Hari Ini'),
                const SizedBox(width: 8),
                _buildFilterChip('Minggu Ini', _filter == 'Minggu Ini'),
                const SizedBox(width: 8),
                _buildFilterChip('Bulan Ini', _filter == 'Bulan Ini'),
              ],
            ),
          ),
          Expanded(
            child: Consumer<TransactionProvider>(
              builder: (context, tx, _) {
                if (tx.isLoading) {
                  return const Center(
                      child: CircularProgressIndicator());
                }
                final filtered = _filtered(tx.transactions);
                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.receipt_long_outlined,
                            size: 64,
                            color: AppTheme.textSecondary
                                .withValues(alpha: 0.3)),
                        const SizedBox(height: 16),
                        const Text('Belum ada transaksi',
                            style: TextStyle(
                                color: AppTheme.textSecondary)),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () => tx.loadTransactions(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final t = filtered[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppTheme.success
                                          .withValues(alpha: 0.15),
                                      borderRadius:
                                          BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.check_circle_outline,
                                      color: AppTheme.success,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          t.transactionName,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${t.items.length} item',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color:
                                                AppTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    currency.format(t.total),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.success,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppTheme.cardLight,
                                      borderRadius:
                                          BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      t.paymentMethod,
                                      style: const TextStyle(
                                          fontSize: 11,
                                          color:
                                              AppTheme.textSecondary),
                                    ),
                                  ),
                                  if (t.customerName != null) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppTheme.cardLight,
                                        borderRadius:
                                            BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        t.customerName!,
                                        style: const TextStyle(
                                            fontSize: 11,
                                            color: AppTheme
                                                .textSecondary),
                                      ),
                                    ),
                                  ],
                                  const Spacer(),
                                  TextButton.icon(
                                    onPressed: () =>
                                        tx.printStruk(t),
                                    icon: const Icon(Icons.print_outlined,
                                        size: 16),
                                    label: const Text('Struk'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppTheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
    );
  }

  Widget _buildFilterChip(String label, bool selected) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _filter = label),
      selectedColor: AppTheme.primary.withValues(alpha: 0.2),
      checkmarkColor: AppTheme.primary,
      backgroundColor: AppTheme.card,
      labelStyle: TextStyle(
        color: selected ? AppTheme.primary : AppTheme.textSecondary,
        fontSize: 12,
      ),
    );
  }
}
