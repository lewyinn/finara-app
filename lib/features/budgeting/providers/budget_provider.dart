import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/budget.dart';
import '../data/budget_repository.dart';
import '../../tracking/providers/tracking_provider.dart';
import '../../../models/category.dart';

final budgetRepositoryProvider = Provider((ref) => BudgetRepository());

class CurrentBudgetMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => DateTime.now();

  void updateDate(DateTime newDate) {
    state = newDate;
  }
}
final currentBudgetMonthProvider = NotifierProvider<CurrentBudgetMonthNotifier, DateTime>(() {
  return CurrentBudgetMonthNotifier();
});

final budgetsProvider = FutureProvider<List<Budget>>((ref) async {
  final date = ref.watch(currentBudgetMonthProvider);
  return ref.watch(budgetRepositoryProvider).getBudgetsForMonth(date.month, date.year);
});

final budgetProgressProvider = FutureProvider<Map<int, double>>((ref) async {
  await ref.watch(budgetsProvider.future); // watch for invalidation
  final transactions = await ref.watch(transactionsProvider.future);
  final categories = await ref.watch(categoriesProvider.future);
  final date = ref.watch(currentBudgetMonthProvider);

  Map<int, double> expensesByCategory = {};
  
  for (var tx in transactions) {
    if (tx.date.month == date.month && tx.date.year == date.year) {
      final category = categories.firstWhere((c) => c.id == tx.categoryId, orElse: () => categories.first as AppCategory);
      if (category.type == 'expense') {
        expensesByCategory[tx.categoryId] = (expensesByCategory[tx.categoryId] ?? 0) + tx.amount;
      }
    }
  }

  return expensesByCategory;
});

class BudgetNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> saveBudget(Budget budget) async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(budgetRepositoryProvider);
      await repository.upsertBudget(budget);
      ref.invalidate(budgetsProvider);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

final budgetNotifierProvider = AsyncNotifierProvider<BudgetNotifier, void>(() {
  return BudgetNotifier();
});
