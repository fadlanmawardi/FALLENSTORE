import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/bottom_nav.dart';
import '../../providers/finance_provider.dart';
import '../../models/finance_model.dart';

class FinancePage extends StatefulWidget {
  const FinancePage({super.key});

  @override
  State<FinancePage> createState() => _FinancePageState();
}

class _FinancePageState extends State<FinancePage> {
  bool _showIncome = true;
  final _descController = TextEditingController();
  final _amountController = TextEditingController();
  String _selectedType = 'pemasukan';
  String _selectedCategory = 'Penjualan';

  final _categories = {
    'pemasukan': ['Penjualan', 'Modal', 'Lainnya'],
    'pengeluaran': ['Beli Stok', 'Sewa', 'Gaji', 'Listrik', 'Lainnya'],
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FinanceProvider>().loadRecords();
    });
  }

  @override
  void dispose() {
    _descController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _showAddDialog() async {
    _descController.clear();
    _amountController.clear();
    _selectedType = 'pemasukan';
    _selectedCategory = 'Penjualan';

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.surface,
          title: const Text('Tambah Catatan',
              style: TextStyle(color: AppTheme.textPrimary)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                        value: 'pemasukan',
                        label: Text('Pemasukan')),
                    ButtonSegment(
                        value: 'pengeluaran',
                        label: Text('Pengeluaran')),
                  ],
                  selected: {_selectedType},
                  onSelectionChanged: (val) {
                    setDialogState(() {
                      _selectedType = val.first;
                      _selectedCategory =
                          _categories[_selectedType]!.first;
                    });
                  },
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.resolveWith(
                        (states) {
                      if (states.contains(WidgetState.selected)) {
                        return AppTheme.primary.withValues(alpha: 0.2);
                      }
                      return AppTheme.card;
                    }),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                  ),
                  items: _categories[_selectedType]!
                      .map((c) => DropdownMenuItem(
                          value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) => setDialogState(
                      () => _selectedCategory = val!),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descController,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Jumlah (Rp)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (result != true || !mounted) return;
    if (_descController.text.isEmpty || _amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi data')),
      );
      return;
    }

    final finance = FinanceModel(
      id: '',
      type: _selectedType,
      amount: double.parse(_amountController.text),
      description: _descController.text,
      category: _selectedCategory,
    );

    final error =
        await context.read<FinanceProvider>().addRecord(finance);
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppTheme.error),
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
        title: const Text('Keuangan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: Consumer<FinanceProvider>(
        builder: (context, finance, _) {
          final records = _showIncome
              ? finance.records
                  .where((r) => r.type == 'pemasukan')
                  .toList()
              : finance.records
                  .where((r) => r.type == 'pengeluaran')
                  .toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text('Total Saldo',
                          style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.textSecondary)),
                      const SizedBox(height: 8),
                      Text(
                        currency.format(finance.profit),
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppTheme.success
                                        .withValues(alpha: 0.15),
                                    borderRadius:
                                        BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                      Icons.trending_up_rounded,
                                      color: AppTheme.success,
                                      size: 20),
                                ),
                                const SizedBox(height: 8),
                                const Text('Pemasukan',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color:
                                            AppTheme.textSecondary)),
                                const SizedBox(height: 4),
                                Text(
                                  currency.format(finance.totalIncome),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.success,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 60,
                            color: AppTheme.textSecondary
                                .withValues(alpha: 0.2),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppTheme.error
                                        .withValues(alpha: 0.15),
                                    borderRadius:
                                        BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                      Icons.trending_down_rounded,
                                      color: AppTheme.error,
                                      size: 20),
                                ),
                                const SizedBox(height: 8),
                                const Text('Pengeluaran',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color:
                                            AppTheme.textSecondary)),
                                const SizedBox(height: 4),
                                Text(
                                  currency.format(finance.totalExpense),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.error,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: 'Keuntungan',
                      value: 'Rp 0',
                      icon: Icons.savings_rounded,
                      iconColor: AppTheme.warning,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      title: 'Transaksi',
                      value: '0',
                      icon: Icons.receipt_rounded,
                      iconColor: AppTheme.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Text('Riwayat Keuangan',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary)),
                  const Spacer(),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                          value: true, label: Text('Pemasukan')),
                      ButtonSegment(
                          value: false, label: Text('Pengeluaran')),
                    ],
                    selected: {_showIncome},
                    onSelectionChanged: (val) =>
                        setState(() => _showIncome = val.first),
                    style: ButtonStyle(
                      backgroundColor:
                          WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return AppTheme.primary.withValues(alpha: 0.2);
                        }
                        return AppTheme.card;
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (finance.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (records.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.account_balance_wallet_outlined,
                              size: 48,
                              color: AppTheme.textSecondary
                                  .withValues(alpha: 0.3)),
                          const SizedBox(height: 8),
                          Text('Belum ada catatan keuangan',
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
                ...records.map((r) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: (r.type == 'pemasukan'
                                    ? AppTheme.success
                                    : AppTheme.error)
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            r.type == 'pemasukan'
                                ? Icons.arrow_upward_rounded
                                : Icons.arrow_downward_rounded,
                            color: r.type == 'pemasukan'
                                ? AppTheme.success
                                : AppTheme.error,
                            size: 18,
                          ),
                        ),
                        title: Text(r.description,
                            style: const TextStyle(
                                color: AppTheme.textPrimary)),
                        subtitle: Text(
                          '${r.category} | ${DateFormat('dd/MM/yy').format(r.date)}',
                          style: const TextStyle(
                              color: AppTheme.textSecondary),
                        ),
                        trailing: Text(
                          '${r.type == 'pemasukan' ? '+' : '-'} ${currency.format(r.amount)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: r.type == 'pemasukan'
                                ? AppTheme.success
                                : AppTheme.error,
                          ),
                        ),
                      ),
                    )),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
    );
  }
}
