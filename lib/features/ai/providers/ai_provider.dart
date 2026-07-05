import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/ai_repository.dart';
import '../../tracking/providers/tracking_provider.dart';
import '../../../models/category.dart';

final aiRepositoryProvider = Provider((ref) => AiRepository());

final monthlyInsightProvider = FutureProvider.family<String, DateTime>((ref, date) async {
  ref.keepAlive(); // Keep this provider alive to preserve loading/data across screen switches
  final repo = ref.read(aiRepositoryProvider);
  
  // Try to get cached first
  final cached = await repo.getCachedInsight(date.month, date.year);
  if (cached != null) {
    return cached;
  }

  // Generate new insight if not cached
  final transactions = await ref.read(transactionsProvider.future);
  final categories = await ref.read(categoriesProvider.future);

  double totalIncome = 0;
  double totalExpense = 0;
  Map<int, double> expensesByCategory = {};

  for (var tx in transactions) {
    if (tx.date.month == date.month && tx.date.year == date.year) {
      final category = categories.firstWhere((c) => c.id == tx.categoryId, orElse: () => categories.first as AppCategory);
      if (category.type == 'income') {
        totalIncome += tx.amount;
      } else {
        totalExpense += tx.amount;
        expensesByCategory[tx.categoryId] = (expensesByCategory[tx.categoryId] ?? 0) + tx.amount;
      }
    }
  }

  String topExpenseCategory = 'Belum ada';
  if (expensesByCategory.isNotEmpty) {
    final topCatId = expensesByCategory.entries.reduce((a, b) => a.value > b.value ? a : b).key;
    topExpenseCategory = categories.firstWhere((c) => c.id == topCatId, orElse: () => categories.first as AppCategory).name;
  }

  return await repo.generateMonthlyInsight(date.month, date.year, totalIncome, totalExpense, topExpenseCategory);
});
