import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/custom_toast.dart';
import '../../settings/providers/profile_provider.dart';
import '../../budgeting/providers/budget_provider.dart';
import '../../../models/budget.dart';
import '../providers/tracking_provider.dart';
import '../../../models/transaction.dart';
import '../../../models/category.dart';
import '../../../models/account.dart';

// ───────────────────────────────────────────────
// Dashboard Screen (Merged with Budgeting)
// ───────────────────────────────────────────────
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _isMonthFilter = true;
  DateTime _filterDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final balanceAsync = ref.watch(totalBalanceProvider);
    final transactionsAsync = ref.watch(transactionsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final accountsAsync = ref.watch(accountsProvider);
    
    // Budget providers
    final budgetsAsync = ref.watch(budgetsProvider);
    final progressAsync = ref.watch(budgetProgressProvider);

    final username = ref.watch(usernameProvider) ?? 'User';

    final txs = transactionsAsync.value ?? [];
    final cats = categoriesAsync.value ?? [];

    final filteredTransactions = txs.where((t) {
      if (_isMonthFilter) {
        return t.date.month == _filterDate.month &&
               t.date.year == _filterDate.year;
      } else {
        return t.date.day == _filterDate.day &&
               t.date.month == _filterDate.month &&
               t.date.year == _filterDate.year;
      }
    }).toList();

    double totalIncome = 0;
    double totalExpense = 0;
    for (final tx in filteredTransactions) {
      final cat = cats.firstWhere(
        (c) => c.id == tx.categoryId,
        orElse: () => cats.isNotEmpty ? cats.first : AppCategory(name: 'Kategori', type: 'expense', icon: 'category'),
      );
      if (cat.type == 'income') {
        totalIncome += tx.amount;
      } else {
        totalExpense += tx.amount;
      }
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top Header Bar ──────────────────────────────
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        // Stylized User Avatar
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white24, width: 1.5),
                            gradient: const LinearGradient(
                              colors: [AppTheme.colorDeepBlue, AppTheme.colorIndigo],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              username.isNotEmpty ? username[0].toUpperCase() : 'U',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              username,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Welcome back!',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.colorIceBlue,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    // Notification Icon
                    GestureDetector(
                      onTap: () {
                        _showNotificationsSheet(
                          context,
                          ref,
                          budgetsAsync.value ?? [],
                          progressAsync.value ?? {},
                          categoriesAsync.value ?? [],
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.cardBg,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(0.06)),
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            const Icon(
                              Icons.notifications_none_outlined,
                              color: Colors.white,
                              size: 22,
                            ),
                            if (budgetsAsync.value != null &&
                                progressAsync.value != null &&
                                budgetsAsync.value!.any((b) =>
                                    (progressAsync.value![b.categoryId] ?? 0.0) > b.amount))
                              Positioned(
                                top: 1,
                                right: 1,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.accentRed,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Hello Greeting ──────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Text(
                'Hello, $username!',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
            ),

            // ── Total Balance Card ──────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.colorDeepBlue, AppTheme.colorIndigo],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.colorDeepBlue.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Balance',
                          style: TextStyle(
                            color: AppTheme.colorIceBlue,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        balanceAsync.when(
                          data: (bal) => Text(
                            CurrencyFormatter.formatRupiah(bal),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.5,
                            ),
                          ),
                          loading: () => const SizedBox(
                            height: 30,
                            width: 100,
                            child: Center(child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                          ),
                          error: (_, __) => const Text('Error', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                    // Clickable Add Transaction Button
                    GestureDetector(
                      onTap: () => _showAddTransaction(context),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: const BoxDecoration(
                          color: AppTheme.colorVibrantBlue,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Recent Accounts Section ──────────────────────
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 28, 24, 16),
              child: Text(
                'Recent accounts',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),

            accountsAsync.when(
              data: (accs) => SizedBox(
                height: 85,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: accs.length + 1,
                  itemBuilder: (ctx, i) {
                    if (i == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: GestureDetector(
                          onTap: () => _showAddTransaction(context),
                          child: Container(
                            width: 85,
                            decoration: BoxDecoration(
                              color: AppTheme.cardBg,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withOpacity(0.06)),
                            ),
                            child: const Center(
                              child: Icon(Icons.add, color: Colors.white, size: 24),
                            ),
                          ),
                        ),
                      );
                    }
                    final acc = accs[i - 1];
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Container(
                        width: 140,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.colorDeepBlue.withOpacity(0.4),
                              AppTheme.cardBg,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.colorIceBlue.withOpacity(0.12)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  acc.icon == 'cash' ? Icons.payments_outlined
                                  : acc.icon == 'card' ? Icons.credit_card_outlined
                                  : acc.icon == 'digital' ? Icons.phone_android_outlined
                                  : acc.icon == 'savings' ? Icons.savings_outlined
                                  : Icons.account_balance_wallet_outlined,
                                  color: AppTheme.colorIceBlue,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    acc.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Saldo',
                                  style: TextStyle(
                                    color: Colors.white38,
                                    fontSize: 9,
                                  ),
                                ),
                                Text(
                                  CurrencyFormatter.formatRupiah(acc.balance),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              loading: () => const SizedBox(height: 85),
              error: (_, __) => const SizedBox(height: 85),
            ),

            // ── Budgets Section (Merged from Budget tab) ──────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Budget Bulanan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _showAddBudgetSheet(context, ref, categoriesAsync.value ?? []),
                    child: Row(
                      children: const [
                        Icon(Icons.edit_calendar_outlined, color: AppTheme.colorVibrantBlue, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'Set Budget',
                          style: TextStyle(color: AppTheme.colorVibrantBlue, fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            budgetsAsync.when(
              data: (budgets) {
                if (budgets.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.cardBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.06)),
                      ),
                      child: const Center(
                        child: Text(
                          'Belum ada anggaran bulanan yang dibuat.',
                          style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 13),
                        ),
                      ),
                    ),
                  );
                }
                return progressAsync.when(
                  data: (progressMap) => categoriesAsync.when(
                    data: (cats) => _buildBudgetsList(budgets, progressMap, cats),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, __) => const SizedBox.shrink(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const SizedBox.shrink(),
            ),

            // ── Ringkasan Keuangan Header ───────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Ringkasan Keuangan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  GestureDetector(
                    onTap: () async {
                      if (_isMonthFilter) {
                        final picked = await _showMonthYearPicker(context, _filterDate);
                        if (picked != null) {
                          setState(() {
                            _filterDate = picked;
                          });
                        }
                      } else {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _filterDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                          builder: (ctx, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: const ColorScheme.dark(
                                  primary: AppTheme.colorVibrantBlue,
                                  onPrimary: Colors.white,
                                  surface: AppTheme.cardBg,
                                  onSurface: Colors.white,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (picked != null) {
                          setState(() {
                            _filterDate = picked;
                          });
                        }
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withOpacity(0.1)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _isMonthFilter ? Icons.calendar_month : Icons.today,
                            color: AppTheme.colorIceBlue,
                            size: 14,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _isMonthFilter ? formatIndonesianMonth(_filterDate) : formatIndonesianDate(_filterDate),
                            style: const TextStyle(
                              color: AppTheme.colorIceBlue,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.keyboard_arrow_down,
                            color: AppTheme.colorIceBlue,
                            size: 14,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Ringkasan Keuangan Card ─────────────────────
            _buildSummaryCard(totalIncome, totalExpense),

            // ── Transaksi Terakhir ─────────────────────────
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 28, 24, 16),
              child: Text(
                'Transaksi Terakhir',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),

            transactionsAsync.when(
              data: (txs) {
                if (filteredTransactions.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                    child: Center(
                      child: Text(
                        'Belum ada transaksi di rentang waktu ini.',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ),
                  );
                }
                final recent = filteredTransactions.take(5).toList();
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: recent.length,
                  itemBuilder: (ctx, i) => _TransactionTile(
                    transaction: recent[i],
                    categoriesAsync: categoriesAsync,
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const SizedBox.shrink(),
            ),

            const SizedBox(height: 32),
            const Center(
              child: Text(
                '© 2026 lewyinn. Hak Cipta Dilindungi.',
                style: TextStyle(
                  color: Colors.white24,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 110),
          ],
        ),
      ),
    );
  }

  void _showAddTransaction(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddTransactionSheet(),
    );
  }

  void _showNotificationsSheet(
    BuildContext context,
    WidgetRef ref,
    List<Budget> budgets,
    Map<int, double> progressMap,
    List<AppCategory> categories,
  ) {
    final alerts = budgets.where((b) {
      final spent = progressMap[b.categoryId] ?? 0.0;
      return spent > b.amount;
    }).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Row(
              children: [
                Icon(Icons.notifications_active_outlined, color: AppTheme.colorVibrantBlue, size: 20),
                SizedBox(width: 8),
                Text(
                  'Notifikasi Keuangan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (alerts.isEmpty) ...[
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 30),
                  child: Column(
                    children: [
                      Icon(Icons.check_circle_outline, color: AppTheme.accentGreen, size: 48),
                      SizedBox(height: 12),
                      Text(
                        'Semua Anggaran Aman!',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Belum ada kategori pengeluaran yang melebihi batas anggaran Anda bulan ini.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 13, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              const Text(
                'Anggaran Melebihi Batas:',
                style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 10),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: alerts.length,
                  itemBuilder: (context, i) {
                    final b = alerts[i];
                    final spent = progressMap[b.categoryId] ?? 0.0;
                    final over = spent - b.amount;
                    final catName = categories.firstWhere(
                      (c) => c.id == b.categoryId,
                      orElse: () => AppCategory(name: 'Kategori', type: 'expense', icon: 'category'),
                    ).name;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.accentRed.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.accentRed.withOpacity(0.2)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.accentRed.withOpacity(0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.warning_amber_rounded, color: AppTheme.accentRed, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Over-budget $catName',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Batas: ${CurrencyFormatter.formatRupiah(b.amount)}  ·  Terpakai: ${CurrencyFormatter.formatRupiah(spent)}',
                                  style: const TextStyle(color: AppTheme.colorIceBlue, fontSize: 11),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Melebihi batas sebesar ${CurrencyFormatter.formatRupiah(over)}!',
                                  style: const TextStyle(color: AppTheme.accentRed, fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.colorVibrantBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddBudgetSheet(BuildContext context, WidgetRef ref, List<AppCategory> categories) {
    final expCats = categories.where((c) => c.type == 'expense').toList();
    if (expCats.isEmpty) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddBudgetSheet(expCats: expCats, ref: ref),
    );
  }

  Widget _buildBudgetsList(List<Budget> budgets, Map<int, double> progressMap, List<AppCategory> cats) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: budgets.map((budget) {
          final spent = progressMap[budget.categoryId] ?? 0.0;
          final cat = cats.firstWhere(
            (c) => c.id == budget.categoryId,
            orElse: () => cats.first as AppCategory,
          );
          final pct = (spent / budget.amount).clamp(0.0, 1.0);
          final isDanger = pct >= 0.9;
          final color = isDanger ? AppTheme.accentRed : AppTheme.colorIceBlue;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.06)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      cat.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '${CurrencyFormatter.formatRupiah(spent)} / ${CurrencyFormatter.formatRupiah(budget.amount)}',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct,
                    minHeight: 6,
                    backgroundColor: Colors.white.withOpacity(0.08),
                    color: isDanger ? AppTheme.accentRed : AppTheme.colorVibrantBlue,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSummaryCard(double totalIncome, double totalExpense) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Rentang Waktu',
                  style: TextStyle(
                    color: AppTheme.colorIceBlue,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.all(2),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => setState(() {
                          _isMonthFilter = true;
                          _filterDate = DateTime(DateTime.now().year, DateTime.now().month);
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: _isMonthFilter ? AppTheme.colorDeepBlue : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Bulan',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() {
                          _isMonthFilter = false;
                          _filterDate = DateTime.now();
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: !_isMonthFilter ? AppTheme.colorDeepBlue : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Tanggal',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(color: Colors.white10, height: 1),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: AppTheme.accentGreen,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Pemasukan',
                            style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 10, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '+${CurrencyFormatter.formatRupiah(totalIncome)}',
                        style: const TextStyle(
                          color: AppTheme.accentGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 32,
                  width: 1,
                  color: Colors.white10,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: AppTheme.accentRed,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Pengeluaran',
                            style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 10, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '-${CurrencyFormatter.formatRupiah(totalExpense)}',
                        style: const TextStyle(
                          color: AppTheme.accentRed,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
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
}

// ── Transaction Tile ─────────────────────────────
class _TransactionTile extends ConsumerWidget {
  final TransactionModel transaction;
  final AsyncValue<List<AppCategory>> categoriesAsync;

  const _TransactionTile({
    required this.transaction,
    required this.categoriesAsync,
  });

  static const _iconMap = {
    'restaurant': Icons.restaurant,
    'directions_car': Icons.directions_car,
    'movie': Icons.movie,
    'attach_money': Icons.attach_money,
    'shopping_bag': Icons.shopping_bag,
    'health_and_safety': Icons.health_and_safety,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsProvider);

    return categoriesAsync.when(
      data: (cats) {
        final cat = cats.firstWhere(
          (c) => c.id == transaction.categoryId,
          orElse: () => cats.first as AppCategory,
        );
        final isIncome = cat.type == 'income';
        final icon = _iconMap[cat.icon] ?? Icons.category;
        final color = isIncome ? AppTheme.accentGreen : AppTheme.accentRed;
        final bgColor = color.withOpacity(0.12);

        final accountName = accountsAsync.when(
          data: (accs) {
            final acc = accs.firstWhere(
              (a) => a.id == transaction.accountId,
              orElse: () => accs.first,
            );
            return acc.name;
          },
          loading: () => '',
          error: (_, __) => '',
        );

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      cat.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                    if (transaction.note?.isNotEmpty == true) ...[
                      const SizedBox(height: 3),
                      Text(
                        transaction.note!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.colorIceBlue,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.colorVibrantBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppTheme.colorVibrantBlue.withOpacity(0.2)),
                          ),
                          child: Text(
                            accountName.isNotEmpty ? accountName : 'Akun',
                            style: const TextStyle(
                              color: AppTheme.colorIceBlue,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatIndonesianDate(transaction.date),
                          style: const TextStyle(
                            color: Colors.white38,
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${isIncome ? '+' : '-'}${CurrencyFormatter.formatRupiah(transaction.amount)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isIncome ? 'Pemasukan' : 'Pengeluaran',
                      style: TextStyle(
                        color: color,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox(height: 80),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

// ── Add Transaction Bottom Sheet ─────────────────
class AddTransactionSheet extends ConsumerStatefulWidget {
  final TransactionModel? transactionToEdit;
  const AddTransactionSheet({super.key, this.transactionToEdit});

  @override
  ConsumerState<AddTransactionSheet> createState() =>
      _AddTransactionSheetState();
}

class _AddTransactionSheetState extends ConsumerState<AddTransactionSheet> {
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  AppCategory? _selectedCategory;
  Account? _selectedAccount;
  DateTime _selectedDate = DateTime.now();
  String _type = 'expense'; // 'expense' or 'income'

  @override
  void initState() {
    super.initState();
    if (widget.transactionToEdit != null) {
      final tx = widget.transactionToEdit!;
      _amountCtrl.text = tx.amount.toStringAsFixed(0);
      _noteCtrl.text = tx.note ?? '';
      _selectedDate = tx.date;
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _save(List<AppCategory> cats, List<Account> accs) {
    if (_amountCtrl.text.isEmpty ||
        _selectedCategory == null ||
        _selectedAccount == null) {
      CustomToast.show(context, 'Isi semua field yang diperlukan', isSuccess: false);
      return;
    }
    final amount = double.tryParse(_amountCtrl.text.replaceAll('.', '')) ?? 0.0;
    if (amount <= 0) {
      CustomToast.show(context, 'Jumlah harus lebih dari 0', isSuccess: false);
      return;
    }
    HapticFeedback.mediumImpact();

    final tx = TransactionModel(
      id: widget.transactionToEdit?.id,
      amount: amount,
      date: _selectedDate,
      categoryId: _selectedCategory!.id!,
      accountId: _selectedAccount!.id!,
      note: _noteCtrl.text.isNotEmpty ? _noteCtrl.text : null,
    );

    if (widget.transactionToEdit != null) {
      ref.read(trackingNotifierProvider.notifier).updateTransaction(tx);
    } else {
      ref.read(trackingNotifierProvider.notifier).addTransaction(tx);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final catsAsync = ref.watch(categoriesProvider);
    final accsAsync = ref.watch(accountsProvider);

    // Initialize selected category & account for edit mode
    catsAsync.whenData((cats) {
      if (_selectedCategory == null && widget.transactionToEdit != null && cats.isNotEmpty) {
        final tx = widget.transactionToEdit!;
        final found = cats.firstWhere((c) => c.id == tx.categoryId, orElse: () => cats.first);
        _selectedCategory = found;
        _type = found.type;
      }
    });

    accsAsync.whenData((accs) {
      if (_selectedAccount == null && widget.transactionToEdit != null && accs.isNotEmpty) {
        final tx = widget.transactionToEdit!;
        _selectedAccount = accs.firstWhere((a) => a.id == tx.accountId, orElse: () => accs.first);
      }
    });

    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.transactionToEdit != null ? 'Edit Transaksi' : 'Tambah Transaksi',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            // Tipe Transaksi Segmented ChoiceChips
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(
                      child: Text(
                        'Pengeluaran',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                    selected: _type == 'expense',
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _type = 'expense';
                          _selectedCategory = null;
                        });
                      }
                    },
                    selectedColor: AppTheme.accentRed.withOpacity(0.3),
                    labelStyle: TextStyle(
                      color: _type == 'expense' ? AppTheme.accentRed : AppTheme.colorIceBlue,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(
                      child: Text(
                        'Pemasukan',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                    selected: _type == 'income',
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _type = 'income';
                          _selectedCategory = null;
                        });
                      }
                    },
                    selectedColor: AppTheme.accentGreen.withOpacity(0.3),
                    labelStyle: TextStyle(
                      color: _type == 'income' ? AppTheme.accentGreen : AppTheme.colorIceBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Judul Transaksi
            _ModernTextField(
              controller: _noteCtrl,
              label: 'Judul Transaksi / Catatan',
              icon: Icons.edit_note_outlined,
            ),
            const SizedBox(height: 14),

            // Amount
            _ModernTextField(
              controller: _amountCtrl,
              label: 'Jumlah',
              prefix: 'Rp ',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              icon: Icons.payments_outlined,
              inputFormatters: [ThousandsSeparatorInputFormatter()],
            ),
            const SizedBox(height: 14),

            // Category Dropdown (Filtered by Type)
            catsAsync.when(
              data: (cats) {
                final filteredCats = cats.where((c) => c.type == _type).toList();
                return _ModernDropdown<AppCategory>(
                  label: 'Kategori',
                  icon: Icons.category_outlined,
                  value: _selectedCategory,
                  items: filteredCats
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Row(
                              children: [
                                Icon(
                                  c.type == 'income' ? Icons.trending_up : Icons.trending_down,
                                  color: c.type == 'income' ? AppTheme.accentGreen : AppTheme.accentRed,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(c.name, style: const TextStyle(color: Colors.white)),
                              ],
                            ),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedCategory = v),
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),
            const SizedBox(height: 14),

            // Account Dropdown
            accsAsync.when(
              data: (accs) => _ModernDropdown<Account>(
                label: 'Akun',
                icon: Icons.account_balance_wallet_outlined,
                value: _selectedAccount,
                items: accs
                    .map((a) => DropdownMenuItem(
                          value: a,
                          child: Text(a.name, style: const TextStyle(color: Colors.white)),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _selectedAccount = v),
              ),
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),
            const SizedBox(height: 14),

            // Date Picker Row
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Tanggal Transaksi:', style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 13)),
                  TextButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                        builder: (ctx, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: const ColorScheme.dark(
                                primary: AppTheme.colorVibrantBlue,
                                onPrimary: Colors.white,
                                surface: AppTheme.cardBg,
                                onSurface: Colors.white,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        setState(() => _selectedDate = picked);
                      }
                    },
                    icon: const Icon(Icons.calendar_month, color: AppTheme.colorVibrantBlue, size: 18),
                    label: Text(
                      DateFormat('d MMM yyyy').format(_selectedDate),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Save Button
            ElevatedButton(
              onPressed: () {
                final cats = catsAsync.value;
                final accs = accsAsync.value;
                if (cats != null && accs != null) _save(cats, accs);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.colorVibrantBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Simpan Transaksi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Set Budget Bottom Sheet ─────────────────────
class _AddBudgetSheet extends StatefulWidget {
  final List<AppCategory> expCats;
  final WidgetRef ref;

  const _AddBudgetSheet({required this.expCats, required this.ref});

  @override
  State<_AddBudgetSheet> createState() => _AddBudgetSheetState();
}

class _AddBudgetSheetState extends State<_AddBudgetSheet> {
  late AppCategory _selected;
  final _amountCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selected = widget.expCats.first;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Set Budget Kategori',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<AppCategory>(
            value: _selected,
            dropdownColor: AppTheme.cardBg,
            items: widget.expCats
                .map((c) => DropdownMenuItem(value: c, child: Text(c.name, style: const TextStyle(color: Colors.white))))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _selected = v);
            },
            decoration: InputDecoration(
              labelText: 'Kategori',
              labelStyle: const TextStyle(color: AppTheme.colorIceBlue),
              prefixIcon: const Icon(Icons.category_outlined,
                  size: 20, color: AppTheme.colorVibrantBlue),
              filled: true,
              fillColor: AppTheme.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [ThousandsSeparatorInputFormatter()],
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Batas Anggaran',
              labelStyle: const TextStyle(color: AppTheme.colorIceBlue),
              prefixText: 'Rp ',
              prefixStyle: const TextStyle(color: Colors.white),
              prefixIcon: const Icon(Icons.payments_outlined,
                  size: 20, color: AppTheme.colorVibrantBlue),
              filled: true,
              fillColor: AppTheme.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(_amountCtrl.text.replaceAll('.', '')) ?? 0;
                if (amount > 0) {
                  final date = widget.ref.read(currentBudgetMonthProvider);
                  widget.ref.read(budgetNotifierProvider.notifier).saveBudget(
                        Budget(
                          categoryId: _selected.id!,
                          amount: amount,
                          month: date.month,
                          year: date.year,
                        ),
                      );
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.colorVibrantBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Simpan Budget',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ── Reusable Widgets ──────────────────────────────
class _ModernTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? prefix;
  final IconData icon;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  const _ModernTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.prefix,
    this.keyboardType,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20, color: AppTheme.colorVibrantBlue),
        prefixText: prefix,
        prefixStyle: const TextStyle(color: Colors.white),
        filled: true,
        fillColor: AppTheme.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppTheme.colorVibrantBlue, width: 1.5),
        ),
        labelStyle: const TextStyle(color: AppTheme.colorIceBlue),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

class _ModernDropdown<T> extends StatelessWidget {
  final String label;
  final IconData icon;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  const _ModernDropdown({
    required this.label,
    required this.icon,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      value: value,
      items: items,
      onChanged: onChanged,
      dropdownColor: AppTheme.cardBg,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20, color: AppTheme.colorVibrantBlue),
        filled: true,
        fillColor: AppTheme.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppTheme.colorVibrantBlue, width: 1.5),
        ),
        labelStyle: const TextStyle(color: AppTheme.colorIceBlue),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
