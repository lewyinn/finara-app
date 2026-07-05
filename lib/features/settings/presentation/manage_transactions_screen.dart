import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/custom_toast.dart';
import '../../tracking/providers/tracking_provider.dart';
import '../../tracking/presentation/dashboard_screen.dart';
import '../../../models/transaction.dart';
import '../../../models/category.dart';
import '../../../models/account.dart';

class ManageTransactionsScreen extends ConsumerStatefulWidget {
  const ManageTransactionsScreen({super.key});

  @override
  ConsumerState<ManageTransactionsScreen> createState() =>
      _ManageTransactionsScreenState();
}

class _ManageTransactionsScreenState extends ConsumerState<ManageTransactionsScreen> {
  DateTime _selectedMonth = DateTime.now();

  static const _iconMap = {
    'restaurant': Icons.restaurant,
    'directions_car': Icons.directions_car,
    'movie': Icons.movie,
    'attach_money': Icons.attach_money,
    'shopping_bag': Icons.shopping_bag,
    'health_and_safety': Icons.health_and_safety,
  };

  void _editTransaction(TransactionModel tx) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTransactionSheet(transactionToEdit: tx),
    );
  }

  void _deleteTransaction(TransactionModel tx) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        title: const Text('Hapus Transaksi?', style: TextStyle(color: Colors.white)),
        content: Text(
          'Apakah Anda yakin ingin menghapus transaksi senilai ${CurrencyFormatter.formatRupiah(tx.amount)}?',
          style: const TextStyle(color: AppTheme.colorIceBlue, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: AppTheme.colorIceBlue)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentRed),
            onPressed: () {
              Navigator.pop(ctx);
              HapticFeedback.mediumImpact();
              ref.read(trackingNotifierProvider.notifier).deleteTransaction(tx.id!);
              CustomToast.show(context, 'Transaksi berhasil dihapus', isSuccess: true);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<DateTime?> _showMonthYearPicker(BuildContext context, DateTime initialDate) async {
    int selectedYear = initialDate.year;
    int selectedMonth = initialDate.month;

    return showDialog<DateTime>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.cardBg,
          title: const Text('Pilih Bulan & Tahun', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: AppTheme.colorIceBlue, size: 16),
                    onPressed: () {
                      setDialogState(() => selectedYear--);
                    },
                  ),
                  Text(
                    '$selectedYear',
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios, color: AppTheme.colorIceBlue, size: 16),
                    onPressed: selectedYear >= DateTime.now().year
                        ? null
                        : () {
                            setDialogState(() => selectedYear++);
                          },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 300,
                height: 200,
                child: GridView.builder(
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 1.5,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: 12,
                  itemBuilder: (context, index) {
                    final monthIndex = index + 1;
                    const monthsShort = [
                      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
                      'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'
                    ];
                    final isSelected = selectedMonth == monthIndex;
                    final isFuture = selectedYear == DateTime.now().year && monthIndex > DateTime.now().month;

                    return GestureDetector(
                      onTap: isFuture
                          ? null
                          : () {
                              setDialogState(() => selectedMonth = monthIndex);
                            },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.colorVibrantBlue
                              : (isFuture ? Colors.transparent : Colors.white.withOpacity(0.05)),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.colorVibrantBlue
                                : Colors.white.withOpacity(0.08),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            monthsShort[index],
                            style: TextStyle(
                              color: isFuture
                                  ? Colors.white24
                                  : (isSelected ? Colors.white : AppTheme.colorIceBlue),
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal', style: TextStyle(color: AppTheme.colorIceBlue)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx, DateTime(selectedYear, selectedMonth));
              },
              child: const Text('Pilih'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final accountsAsync = ref.watch(accountsProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Riwayat Transaksi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Month Selector Header Card
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: GestureDetector(
              onTap: () async {
                final picked = await _showMonthYearPicker(context, _selectedMonth);
                if (picked != null) {
                  setState(() {
                    _selectedMonth = picked;
                  });
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.colorDeepBlue, AppTheme.cardBg],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.colorIceBlue.withOpacity(0.12)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Filter Bulan',
                          style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 11),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatIndonesianMonth(_selectedMonth),
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const Icon(Icons.calendar_month_outlined, color: AppTheme.colorVibrantBlue),
                  ],
                ),
              ),
            ),
          ),

          // Transactions List
          Expanded(
            child: transactionsAsync.when(
              data: (txs) {
                // Filter by selected month & year
                final filtered = txs.where((t) =>
                    t.date.month == _selectedMonth.month &&
                    t.date.year == _selectedMonth.year).toList();

                if (filtered.isEmpty) {
                  return const Center(
                    child: Text(
                      'Tidak ada transaksi di bulan ini',
                      style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 14),
                    ),
                  );
                }

                return categoriesAsync.when(
                  data: (cats) {
                    return accountsAsync.when(
                      data: (accs) {
                        return ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 110), // bottom padding for glass nav
                          itemCount: filtered.length,
                          itemBuilder: (ctx, i) {
                            final tx = filtered[i];
                            final cat = cats.firstWhere(
                              (c) => c.id == tx.categoryId,
                              orElse: () => cats.first,
                            );
                            final acc = accs.firstWhere(
                              (a) => a.id == tx.accountId,
                              orElse: () => accs.first,
                            );
                            final isIncome = cat.type == 'income';
                            final color = isIncome ? AppTheme.accentGreen : AppTheme.accentRed;
                            final icon = _iconMap[cat.icon] ?? Icons.category;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppTheme.cardBg,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.white.withOpacity(0.06)),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        // Icon
                                        Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: color.withOpacity(0.12),
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                          child: Icon(icon, color: color, size: 20),
                                        ),
                                        const SizedBox(width: 14),
                                        // Details
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                cat.name,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              if (tx.note?.isNotEmpty == true) ...[
                                                const SizedBox(height: 2),
                                                Text(
                                                  tx.note!,
                                                  style: const TextStyle(
                                                    color: AppTheme.colorIceBlue,
                                                    fontSize: 12,
                                                  ),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ],
                                              const SizedBox(height: 6),
                                              Row(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: AppTheme.colorVibrantBlue.withOpacity(0.1),
                                                      borderRadius: BorderRadius.circular(4),
                                                    ),
                                                    child: Text(
                                                      acc.name,
                                                      style: const TextStyle(
                                                        color: AppTheme.colorIceBlue,
                                                        fontSize: 9,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    formatIndonesianDate(tx.date),
                                                    style: const TextStyle(
                                                      color: Colors.white38,
                                                      fontSize: 10,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Amount and Action buttons
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${isIncome ? '+' : '-'}${CurrencyFormatter.formatRupiah(tx.amount)}',
                                        style: TextStyle(
                                          color: color,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.edit_outlined, color: AppTheme.colorVibrantBlue, size: 18),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                            onPressed: () => _editTransaction(tx),
                                          ),
                                          const SizedBox(width: 8),
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline, color: AppTheme.accentRed, size: 18),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                            onPressed: () => _deleteTransaction(tx),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: Colors.white))),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: Colors.white))),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: Colors.white))),
            ),
          ),
        ],
      ),
    );
  }
}

String formatIndonesianMonth(DateTime date) {
  const months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];
  return '${months[date.month - 1]} ${date.year}';
}

String formatIndonesianDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}
